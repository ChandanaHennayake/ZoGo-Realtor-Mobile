import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zogo_realtor/core/constants/api_constants.dart';
import 'package:zogo_realtor/core/storage/secure_storage_service.dart';
import 'package:zogo_realtor/features/seller/data/services/seller_service.dart';
import 'package:zogo_realtor/features/seller/presentation/screens/create_property/property_amenities_screen.dart';
import 'package:zogo_realtor/features/seller/presentation/screens/create_property/property_basic_screen.dart';
import 'package:zogo_realtor/features/seller/presentation/screens/create_property/property_features_screen.dart';
import 'package:zogo_realtor/features/seller/presentation/screens/create_property/property_financials_screen.dart';
import 'package:zogo_realtor/features/seller/presentation/screens/create_property/property_legal_details_screen.dart';
import 'package:zogo_realtor/features/seller/presentation/screens/create_property/property_documents_screen.dart';
import 'package:zogo_realtor/features/seller/presentation/screens/create_property/property_media_screen.dart';
import 'package:zogo_realtor/features/seller/presentation/screens/seller_property_details_screen.dart';
import 'package:zogo_realtor/features/chat/presentation/screens/chat_screen.dart';


/// Seller "My Properties" screen.
///
/// Backed by: GET /api/v1/properties/my
///
/// That endpoint sits behind [Authorize(Roles = "SEL")], so it returns 403
/// until the access token itself carries the SEL role claim.
class SellerMyPropertiesScreen extends StatefulWidget {
  const SellerMyPropertiesScreen({
    super.key,
    this.onListProperty,
    this.isEmbedded = false,
  });

  /// Optional override. When null, this screen pushes
  /// CreatePropertyScreen using its own (live) context.
  final VoidCallback? onListProperty;

  /// Whether this screen is displayed embedded within the main tabs
  final bool isEmbedded;

  @override
  State<SellerMyPropertiesScreen> createState() =>
      _SellerMyPropertiesScreenState();
}

class _SellerMyPropertiesScreenState extends State<SellerMyPropertiesScreen> {
  static const Color primaryCyan = Color(0xFF00C6D4);

  late final Dio _dio;
  final SecureStorageService _secureStorage = SecureStorageService();
  final SellerService _sellerService = SellerService();

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int _selectedStatusFilter = 0; // 0: All, or specific status ID from PropertyStatuses
  int? _selectedPropertyTypeId; // null: All, 1: House, 2: Apartment, 3: Land, 4: Commercial, 5: Villa
  String _sortBy = 'newest'; // 'newest', 'price_asc', 'price_desc', 'name_asc'

  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _properties = const [];

  @override
  void initState() {
    super.initState();

    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        validateStatus: (status) => status != null && status < 500,
      ),
    );

    _loadProperties();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _dio.close();
    super.dispose();
  }

  // ============================================================
  // LOAD
  // ============================================================

  Future<void> _loadProperties() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final accessToken = await _secureStorage.getAccessToken();

      if (accessToken == null || accessToken.isEmpty) {
        throw Exception('Authentication token not found.');
      }

      // Fetch seller properties
      final response = await _dio.get(
        '/api/v1/properties/my',
        options: Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 403) {
        throw Exception(
          'Your session does not carry the seller role yet. '
          'Please sign in again.',
        );
      }

      if (response.statusCode != 200) {
        throw Exception(
          'Could not load your properties (${response.statusCode}).',
        );
      }

      final data = response.data;

      final rawList = data is List
          ? data
          : (data is Map && data['items'] is List)
              ? data['items'] as List
              : (data is Map && data['data'] is List)
                  ? data['data'] as List
                  : const [];

      final parsed = rawList
          .whereType<Map>()
          .map((item) => item.map(
                (key, value) => MapEntry(key.toString(), value),
              ))
          .toList();

      if (!mounted) {
        return;
      }

      setState(() {
        _properties = parsed;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  // ============================================================
  // CREATE
  // ============================================================

 Future<void> _openCreateProperty() async {
  final override = widget.onListProperty;

  if (override != null) {
    override();
    return;
  }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PropertyBasicScreen(),
      ),
    );

    if (!mounted) {
      return;
    }

    _loadProperties();
  }

  /// Reads a value from a property map, ignoring key casing.
  String _read(
    Map<String, dynamic> item,
    List<String> keys, {
    String fallback = '',
  }) {
    for (final key in keys) {
      for (final entry in item.entries) {
        if (entry.key.toLowerCase() == key.toLowerCase() &&
            entry.value != null) {
          final text = entry.value.toString().trim();
          if (text.isNotEmpty) {
            return text;
          }
        }
      }
    }
    return fallback;
  }

  bool _isPropertyDraft(Map<String, dynamic> property) {
    final rawStatus = (property['status'] as num?)?.toInt() ?? 1;
    final rawName = (property['statusName'] ?? '').toString().toLowerCase();
    return rawStatus == 1 || rawName == 'draft';
  }

  bool _isChangesRequested(Map<String, dynamic> property) {
    final rawStatus = (property['status'] as num?)?.toInt() ?? 1;
    final rawName = (property['statusName'] ?? '').toString().toLowerCase();
    return rawStatus == 9 || rawName.contains('changes');
  }

  static const int _filterAll = 0;
  static const int _filterPending = -1;
  static const int _filterDocumentRequested = -2;

  List<Map<String, dynamic>> _getDocumentRequests(Map<String, dynamic> property) {
    final raw = property['documentRequests'] ?? property['DocumentRequests'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((m) => m.map((k, v) => MapEntry(k.toString(), v)))
        .toList();
  }

  List<Map<String, dynamic>> _getFinalOffers(Map<String, dynamic> property) {
    final raw = property['finalOffers'] ?? property['FinalOffers'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((m) => m.map((k, v) => MapEntry(k.toString(), v)))
        .toList();
  }

  String _formatLkr(dynamic amount) {
    final val = (amount is num) ? amount.toDouble() : double.tryParse(amount?.toString() ?? '') ?? 0;
    final whole = val.toStringAsFixed(0);
    return whole.replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
  }

  Future<void> _callBuyerPhone(String phone) async {
    final cleaned = phone.replaceAll(RegExp(r'[^\d+]'), '');
    if (cleaned.isEmpty) return;
    final uri = Uri.parse('tel:$cleaned');
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  int _getStatusCount(int statusId) {
    if (statusId == _filterPending) {
      return _properties.where((p) {
        final s = (p['status'] as num?)?.toInt() ?? 1;
        return s == 1 || s == 3 || s == 4;
      }).length;
    }
    if (statusId == _filterDocumentRequested) {
      return _properties.where((p) => _getDocumentRequests(p).isNotEmpty).length;
    }
    return _properties.where((p) {
      final s = (p['status'] as num?)?.toInt() ?? 1;
      return s == statusId;
    }).length;
  }

  String _getPropertyStatusName(Map<String, dynamic> property) {
    final rawStatus = (property['status'] as num?)?.toInt() ?? 1;
    if (rawStatus == 1 || rawStatus == 3 || rawStatus == 4) {
      return 'Pending';
    }
    if (rawStatus == 2) return 'Published';
    if (rawStatus == 5) return 'Sold';
    if (rawStatus == 9) return 'Request Changes';
    final rawName = property['statusName']?.toString();
    if (rawName != null && rawName.trim().isNotEmpty) {
      return rawName.trim();
    }
    return 'Status #$rawStatus';
  }

  ({Color bg, Color border, Color text, IconData icon}) _getStatusVisuals(int statusId, String statusName) {
    final lower = statusName.toLowerCase();
    if (statusId == 1 || lower.contains('draft')) {
      return (
        bg: Colors.amber.shade50,
        border: Colors.amber.shade400,
        text: Colors.amber.shade900,
        icon: Icons.edit_note_rounded,
      );
    } else if (statusId == 2 || lower.contains('published') || lower.contains('live')) {
      return (
        bg: Colors.green.shade50,
        border: Colors.green.shade400,
        text: Colors.green.shade800,
        icon: Icons.check_circle_rounded,
      );
    } else if (statusId == 3 || lower.contains('review')) {
      return (
        bg: Colors.blue.shade50,
        border: Colors.blue.shade400,
        text: Colors.blue.shade800,
        icon: Icons.hourglass_top_rounded,
      );
    } else if (statusId == 4 || lower.contains('pending')) {
      return (
        bg: Colors.deepPurple.shade50,
        border: Colors.deepPurple.shade400,
        text: Colors.deepPurple.shade800,
        icon: Icons.pending_actions_rounded,
      );
    } else if (statusId == 5 || lower.contains('sold')) {
      return (
        bg: Colors.red.shade50,
        border: Colors.red.shade400,
        text: Colors.red.shade800,
        icon: Icons.sell_rounded,
      );
    } else if (statusId == 6 || lower.contains('rented')) {
      return (
        bg: Colors.teal.shade50,
        border: Colors.teal.shade400,
        text: Colors.teal.shade800,
        icon: Icons.vpn_key_rounded,
      );
    } else if (statusId == 7 || lower.contains('suspended')) {
      return (
        bg: Colors.orange.shade50,
        border: Colors.orange.shade400,
        text: Colors.orange.shade800,
        icon: Icons.pause_circle_outline_rounded,
      );
    } else if (statusId == 9 || lower.contains('changes')) {
      return (
        bg: Colors.pink.shade50,
        border: Colors.pink.shade400,
        text: Colors.pink.shade800,
        icon: Icons.assignment_late_rounded,
      );
    } else if (statusId == 10 || lower.contains('rejected')) {
      return (
        bg: Colors.red.shade50,
        border: Colors.red.shade400,
        text: Colors.red.shade800,
        icon: Icons.cancel_rounded,
      );
    } else {
      return (
        bg: const Color(0xFFF3F4F6),
        border: Colors.grey.shade400,
        text: const Color(0xFF374151),
        icon: Icons.info_outline_rounded,
      );
    }
  }

  List<Map<String, dynamic>> get _filteredProperties {
    return _properties.where((item) {
      // 1. Workflow Status filter
      if (_selectedStatusFilter == _filterPending) {
        final itemStatus = (item['status'] as num?)?.toInt() ?? 1;
        if (itemStatus != 1 && itemStatus != 3 && itemStatus != 4) return false;
      } else if (_selectedStatusFilter == _filterDocumentRequested) {
        if (_getDocumentRequests(item).isEmpty) return false;
      } else if (_selectedStatusFilter != _filterAll) {
        final itemStatus = (item['status'] as num?)?.toInt() ?? 1;
        if (itemStatus != _selectedStatusFilter) return false;
      }

      // 2. Property Type filter
      if (_selectedPropertyTypeId != null) {
        final rawTypeId = (item['propertyTypeId'] as num?)?.toInt() ??
            (item['typeId'] as num?)?.toInt();
        if (rawTypeId != _selectedPropertyTypeId) return false;
      }

      // 3. Search query
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        final title = _read(item, ['title', 'propertyTitle', 'name']).toLowerCase();
        final refNo = _read(item, ['referenceNo', 'referenceNumber', 'refNo']).toLowerCase();
        final city = _read(item, ['city', 'cityName', 'location', 'address']).toLowerCase();
        final id = _read(item, ['propertyId', 'id']).toLowerCase();

        final matches = title.contains(q) ||
            refNo.contains(q) ||
            city.contains(q) ||
            id.contains(q);

        if (!matches) return false;
      }

      return true;
    }).toList()
      ..sort((a, b) {
        if (_sortBy == 'price_asc') {
          final pA = double.tryParse(_read(a, ['price', 'askingPrice']).replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
          final pB = double.tryParse(_read(b, ['price', 'askingPrice']).replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
          return pA.compareTo(pB);
        } else if (_sortBy == 'price_desc') {
          final pA = double.tryParse(_read(a, ['price', 'askingPrice']).replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
          final pB = double.tryParse(_read(b, ['price', 'askingPrice']).replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
          return pB.compareTo(pA);
        } else if (_sortBy == 'name_asc') {
          final tA = _read(a, ['title', 'propertyTitle', 'name']).toLowerCase();
          final tB = _read(b, ['title', 'propertyTitle', 'name']).toLowerCase();
          return tA.compareTo(tB);
        }
        return 0;
      });
  }

  Future<void> _openPropertyDetails(Map<String, dynamic> property) async {
    final propertyId = _read(property, ['propertyId', 'id']);
    if (propertyId.isEmpty) return;

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SellerPropertyDetailsScreen(
          propertyId: propertyId,
          initialData: property,
        ),
      ),
    );

    if (result == true || mounted) {
      _loadProperties();
    }
  }

  Future<void> _submitPropertyForApproval(String propertyId) async {
    try {
      final success = await _sellerService.submitProperty(propertyId);
      if (!mounted) return;
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Property submitted for admin review successfully!'),
            backgroundColor: Colors.deepPurple,
          ),
        );
        _loadProperties();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit property: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  String _getStepName(int step) {
    switch (step) {
      case 1:
        return 'Basic Details';
      case 2:
        return 'Property Features';
      case 3:
        return 'Property Amenities';
      case 4:
        return 'Financials & Charges';
      case 5:
        return 'Legal Details';
      case 6:
        return 'Official Documents';
      case 7:
        return 'Photos & Media';
      default:
        return 'Basic Details';
    }
  }

  Future<void> _resumeDraft(Map<String, dynamic> property, {int? explicitStep}) async {
    final propertyId = _read(property, ['propertyId', 'id']);
    final typeId = (property['propertyTypeId'] as num?)?.toInt() ?? 1;
    const propertyTypes = {
      1: 'House',
      2: 'Apartment',
      3: 'Land',
      4: 'Commercial',
      5: 'Villa',
    };
    final typeName = propertyTypes[typeId] ?? 'Property';

    final step = explicitStep ?? await _sellerService.getDraftStep(propertyId);
    Widget targetScreen;
    switch (step) {
      case 2:
        targetScreen = PropertyFeaturesScreen(propertyId: propertyId, propertyType: typeName);
        break;
      case 3:
        targetScreen = PropertyAmenitiesScreen(propertyId: propertyId, propertyType: typeName);
        break;
      case 4:
        targetScreen = PropertyFinancialsScreen(propertyId: propertyId, propertyType: typeName);
        break;
      case 5:
        targetScreen = PropertyLegalDetailsScreen(propertyId: propertyId, propertyType: typeName);
        break;
      case 6:
        targetScreen = PropertyDocumentsScreen(propertyId: propertyId, propertyType: typeName);
        break;
      case 7:
        targetScreen = PropertyMediaScreen(propertyId: propertyId, propertyType: typeName);
        break;
      case 1:
      default:
        targetScreen = PropertyBasicScreen(propertyId: propertyId, initialData: property);
        break;
    }

    if (!mounted) return;

    final res = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => targetScreen),
    );
    if (res == true || mounted) _loadProperties();
  }

  Future<void> _showDraftActionsSheet(Map<String, dynamic> property) async {
    final propertyId = _read(property, ['propertyId', 'id']);
    final title = _read(property, ['title', 'propertyTitle', 'name'], fallback: 'Draft Property');
    final typeId = (property['propertyTypeId'] as num?)?.toInt() ?? 1;
    const propertyTypes = {
      1: 'House',
      2: 'Apartment',
      3: 'Land',
      4: 'Commercial',
    };
    final typeName = propertyTypes[typeId] ?? 'Property';
    final statusId = (property['status'] as num?)?.toInt() ?? 1;
    final statusName = _getPropertyStatusName(property);
    final statusVisuals = _getStatusVisuals(statusId, statusName);
    final lastStep = await _sellerService.getDraftStep(propertyId);

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusVisuals.bg,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: statusVisuals.border),
                  ),
                  child: Text(
                    statusName.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: statusVisuals.text,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A1A),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Prominent 1-click Resume Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _resumeDraft(property, explicitStep: lastStep);
                },
                icon: const Icon(Icons.play_circle_fill_rounded, size: 20),
                label: Text(
                  'Resume Where You Stopped (Step $lastStep: ${_getStepName(lastStep)})',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryCyan,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Or choose a specific section below to edit:',
              style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
            ),
            const SizedBox(height: 12),
            _buildSectionTile(
              stepNumber: 1,
              title: 'Basic Details',
              subtitle: 'Type, title, location, and asking price',
              icon: Icons.edit_note_outlined,
              onTap: () async {
                Navigator.pop(context);
                final res = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PropertyBasicScreen(
                      propertyId: propertyId,
                      initialData: property,
                    ),
                  ),
                );
                if (res == true || mounted) _loadProperties();
              },
            ),
            _buildSectionTile(
              stepNumber: 2,
              title: 'Property Features',
              subtitle: 'Pool, garden, balcony, parking, etc.',
              icon: Icons.star_outline_rounded,
              onTap: () async {
                Navigator.pop(context);
                final res = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PropertyFeaturesScreen(
                      propertyId: propertyId,
                      propertyType: typeName,
                    ),
                  ),
                );
                if (res == true || mounted) _loadProperties();
              },
            ),
            _buildSectionTile(
              stepNumber: 3,
              title: 'Property Amenities',
              subtitle: 'Security, clubhouse, elevator, generator, etc.',
              icon: Icons.pool_outlined,
              onTap: () async {
                Navigator.pop(context);
                final res = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PropertyAmenitiesScreen(
                      propertyId: propertyId,
                      propertyType: typeName,
                    ),
                  ),
                );
                if (res == true || mounted) _loadProperties();
              },
            ),
            _buildSectionTile(
              stepNumber: 4,
              title: 'Financials & Charges',
              subtitle: 'Maintenance, sinking fund, bills status',
              icon: Icons.payments_outlined,
              onTap: () async {
                Navigator.pop(context);
                final res = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PropertyFinancialsScreen(
                      propertyId: propertyId,
                      propertyType: typeName,
                    ),
                  ),
                );
                if (res == true || mounted) _loadProperties();
              },
            ),
            _buildSectionTile(
              stepNumber: 5,
              title: 'Legal Details',
              subtitle: 'Ownership type, mortgage, legal verification',
              icon: Icons.gavel_outlined,
              onTap: () async {
                Navigator.pop(context);
                final res = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PropertyLegalDetailsScreen(
                      propertyId: propertyId,
                      propertyType: typeName,
                    ),
                  ),
                );
                if (res == true || mounted) _loadProperties();
              },
            ),
            _buildSectionTile(
              stepNumber: 6,
              title: 'Legal & Official Documents',
              subtitle: 'Title Deed, Survey Plan, approvals, and certificates',
              icon: Icons.folder_shared_outlined,
              onTap: () async {
                Navigator.pop(context);
                final res = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PropertyDocumentsScreen(
                      propertyId: propertyId,
                      propertyType: typeName,
                    ),
                  ),
                );
                if (res == true || mounted) _loadProperties();
              },
            ),
            _buildSectionTile(
              stepNumber: 7,
              title: 'Photos & Media',
              subtitle: 'Images and videos (10MB limit per file)',
              icon: Icons.photo_library_outlined,
              onTap: () async {
                Navigator.pop(context);
                final res = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PropertyMediaScreen(
                      propertyId: propertyId,
                      propertyType: typeName,
                    ),
                  ),
                );
                if (res == true || mounted) _loadProperties();
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _openPropertyDetails(property);
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(color: primaryCyan),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'View Preview',
                      style: TextStyle(
                        color: primaryCyan,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _submitPropertyForApproval(propertyId);
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor: primaryCyan,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      statusId == 9 ? 'Resubmit for Review' : 'Submit for Review',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTile({
    required int stepNumber,
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: primaryCyan.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  '$stepNumber',
                  style: const TextStyle(
                    color: primaryCyan,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FA),
      appBar: widget.isEmbedded ? null : AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: !widget.isEmbedded,
        centerTitle: widget.isEmbedded,
        title: widget.isEmbedded
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'My Properties',
                    style: TextStyle(
                      color: Color(0xFF1A1A1A),
                      fontWeight: FontWeight.w700,
                      fontSize: 19,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: primaryCyan.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_properties.length}',
                      style: const TextStyle(
                        color: primaryCyan,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              )
            : const Text(
                'My Properties',
                style: TextStyle(
                  color: Color(0xFF1A1A1A),
                  fontWeight: FontWeight.w700,
                ),
              ),
        iconTheme: const IconThemeData(color: Color(0xFF1A1A1A)),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded, color: primaryCyan),
            onPressed: _loadProperties,
          ),
          IconButton(
            tooltip: 'Sort Properties',
            icon: const Icon(Icons.sort_rounded, color: Color(0xFF1A1A1A)),
            onPressed: _showSortBottomSheet,
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateProperty,
        backgroundColor: primaryCyan,
        foregroundColor: Colors.white,
        elevation: 3,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'List Property',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: primaryCyan,
          onRefresh: _loadProperties,
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: primaryCyan),
      );
    }

    if (_error != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 80, 24, 24),
        children: [
          const Icon(
            Icons.error_outline,
            size: 52,
            color: Color(0xFF9CA3AF),
          ),
          const SizedBox(height: 16),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              height: 1.5,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: ElevatedButton.icon(
              onPressed: _loadProperties,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryCyan,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Try Again'),
            ),
          ),
        ],
      );
    }

    final filtered = _filteredProperties;
    final hasActiveFilter = _searchQuery.isNotEmpty ||
        _selectedStatusFilter != 0 ||
        _selectedPropertyTypeId != null ||
        _sortBy != 'newest';

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        // 1. Search and Filters Header
        SliverToBoxAdapter(
          child: _buildSearchAndFilters(),
        ),

        // 2. Results Header / Counter
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Showing ${filtered.length} of ${_properties.length} properties',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6B7280),
                  ),
                ),
                if (hasActiveFilter)
                  GestureDetector(
                    onTap: _clearAllFilters,
                    child: const Text(
                      'Clear Filters',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: primaryCyan,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),

        // 3. Properties List or Empty States
        if (_properties.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _buildNoPropertiesEmptyState(),
          )
        else if (filtered.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _buildNoSearchResultsState(),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 95),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => _buildEnhancedPropertyCard(filtered[index]),
                childCount: filtered.length,
              ),
            ),
          ),
      ],
    );
  }

  // ============================================================
  // SEARCH & FILTERS
  // ============================================================

  Widget _buildSearchAndFilters() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Input
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                });
              },
              style: const TextStyle(fontSize: 14, color: Colors.black87),
              decoration: InputDecoration(
                hintText: 'Search by property name, ref no, city...',
                hintStyle: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade400,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: primaryCyan,
                  size: 22,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18, color: Colors.grey),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Streamlined Seller Status Filter Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildStatusTab(_filterAll, 'All', _properties.length),
                const SizedBox(width: 8),
                _buildStatusTab(_filterPending, 'Pending', _getStatusCount(_filterPending)),
                const SizedBox(width: 8),
                _buildStatusTab(2, 'Published', _getStatusCount(2)),
                const SizedBox(width: 8),
                _buildStatusTab(9, 'Request Changes', _getStatusCount(9)),
                const SizedBox(width: 8),
                _buildStatusTab(
                  _filterDocumentRequested,
                  'Document Requested',
                  _getStatusCount(_filterDocumentRequested),
                ),
                if (_getStatusCount(5) > 0) ...[
                  const SizedBox(width: 8),
                  _buildStatusTab(5, 'Sold', _getStatusCount(5)),
                ],
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Property Types Filter Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTypeChip(null, 'All Types'),
                _buildTypeChip(1, 'House'),
                _buildTypeChip(2, 'Apartment'),
                _buildTypeChip(3, 'Land'),
                _buildTypeChip(4, 'Commercial'),
                _buildTypeChip(5, 'Villa'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusTab(int statusIndex, String label, int count) {
    final isSelected = _selectedStatusFilter == statusIndex;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedStatusFilter = statusIndex;
        });
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? primaryCyan : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? primaryCyan : Colors.grey.shade300,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF4B5563),
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.25)
                    : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? Colors.white : Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeChip(int? typeId, String label) {
    final isSelected = _selectedPropertyTypeId == typeId;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (val) {
          setState(() {
            _selectedPropertyTypeId = isSelected ? null : typeId;
          });
        },
        selectedColor: primaryCyan.withValues(alpha: 0.15),
        checkmarkColor: primaryCyan,
        backgroundColor: const Color(0xFFF9FAFB),
        side: BorderSide(
          color: isSelected ? primaryCyan : Colors.grey.shade300,
        ),
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected ? primaryCyan : const Color(0xFF374151),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }

  void _clearAllFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedStatusFilter = 0;
      _selectedPropertyTypeId = null;
      _sortBy = 'newest';
    });
  }

  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Text(
                  'Sort Properties',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Divider(),
              _buildSortTile('newest', 'Newest First', Icons.access_time_rounded),
              _buildSortTile('name_asc', 'Property Name (A - Z)', Icons.sort_by_alpha_rounded),
              _buildSortTile('price_asc', 'Price: Low to High', Icons.arrow_upward_rounded),
              _buildSortTile('price_desc', 'Price: High to Low', Icons.arrow_downward_rounded),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSortTile(String sortValue, String title, IconData icon) {
    final isSelected = _sortBy == sortValue;
    return ListTile(
      leading: Icon(icon, color: isSelected ? primaryCyan : Colors.grey.shade600),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected ? primaryCyan : Colors.black87,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check_circle_rounded, color: primaryCyan)
          : null,
      onTap: () {
        setState(() {
          _sortBy = sortValue;
        });
        Navigator.pop(context);
      },
    );
  }

  // ============================================================
  // PROPERTY CARD DESIGN
  // ============================================================

  Widget _buildEnhancedPropertyCard(Map<String, dynamic> property) {
    final propertyId = _read(property, ['propertyId', 'id']);
    final title = _read(
      property,
      ['title', 'propertyTitle', 'name'],
      fallback: 'Untitled Property',
    );
    final refNo = _read(property, ['referenceNo', 'referenceNumber', 'refNo']);
    final location = _read(
      property,
      ['city', 'cityName', 'location', 'address'],
      fallback: 'Location pending',
    );
    final rawPrice = _read(property, ['price', 'askingPrice', 'amount']);
    final isDraft = _isPropertyDraft(property);
    final statusId = (property['status'] as num?)?.toInt() ?? 1;
    final statusName = _getPropertyStatusName(property);
    final statusVisuals = _getStatusVisuals(statusId, statusName);
    final typeId = (property['propertyTypeId'] as num?)?.toInt() ?? 1;
    final adminNotes = property['adminNotes']?.toString() ?? property['adminFeedback']?.toString();
    final rejectionReason = property['rejectionReason']?.toString();
    final isChangesRequested = _isChangesRequested(property);
    final isRejected = statusId == 10 || statusName.toLowerCase().contains('reject');
    final docRequests = _getDocumentRequests(property);
    final finalOffers = _getFinalOffers(property);

    const propertyTypes = {
      1: 'House',
      2: 'Apartment',
      3: 'Land',
      4: 'Commercial',
      5: 'Villa',
    };
    final typeName = propertyTypes[typeId] ?? 'Property';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            if (isDraft) {
              _showDraftActionsSheet(property);
            } else {
              _openPropertyDetails(property);
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Tag Bar: Status + Ref No + Type
                Row(
                  children: [
                    // Dynamic Status Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusVisuals.bg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: statusVisuals.border,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            statusVisuals.icon,
                            size: 12,
                            color: statusVisuals.text,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            statusName,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: statusVisuals.text,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 6),

                    if (docRequests.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFF59E0B)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.description_rounded, size: 11, color: Color(0xFFB45309)),
                            SizedBox(width: 3),
                            Text(
                              'Document Requested',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFB45309),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],

                    if (finalOffers.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF10B981)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.local_offer_rounded, size: 11, color: Color(0xFF047857)),
                            const SizedBox(width: 3),
                            Text(
                              'Final Offer (${finalOffers.length})',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF047857),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],

                    // Property Type Tag
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                        decoration: BoxDecoration(
                          color: primaryCyan.withValues(alpha: 0.09),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          typeName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: primaryCyan,
                          ),
                        ),
                      ),
                    ),

                    const Spacer(),

                    // Reference Number
                    if (refNo.isNotEmpty)
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Text(
                            '#',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 12),

                // Main Info Row: Icon & Details
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: primaryCyan.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.home_work_rounded,
                        color: primaryCyan,
                        size: 28,
                      ),
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 14,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 3),
                              Expanded(
                                child: Text(
                                  location,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (rawPrice.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              rawPrice.toLowerCase().contains('rs') || rawPrice.toLowerCase().contains('lkr')
                                  ? rawPrice
                                  : 'Rs. $rawPrice',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: primaryCyan,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),

                if (docRequests.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.7)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.description_rounded, size: 16, color: Color(0xFFB45309)),
                            const SizedBox(width: 6),
                            const Expanded(
                              child: Text(
                                'Document Requested — Buyer & Property Details',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF92400E),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Property: $title${refNo.isNotEmpty ? ' (#$refNo)' : ''} • $location${rawPrice.isNotEmpty ? ' • LKR $rawPrice' : ''}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF78350F),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...docRequests.map((req) {
                          final buyerName = (req['buyerName'] ?? 'Interested Buyer').toString();
                          final buyerPhone = (req['buyerPhone'] ?? '').toString();
                          final buyerEmail = (req['buyerEmail'] ?? '').toString();
                          final notes = (req['notes'] ?? '').toString();
                          return Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFFDE68A)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 13,
                                      backgroundColor: primaryCyan.withValues(alpha: 0.14),
                                      child: Text(
                                        buyerName.isNotEmpty ? buyerName[0].toUpperCase() : 'B',
                                        style: const TextStyle(
                                          color: primaryCyan,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        buyerName,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF1F2937),
                                        ),
                                      ),
                                    ),
                                    if (buyerPhone.isNotEmpty)
                                      InkWell(
                                        onTap: () => _callBuyerPhone(buyerPhone),
                                        borderRadius: BorderRadius.circular(8),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF10B981).withValues(alpha: 0.12),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.phone_rounded, size: 12, color: Color(0xFF047857)),
                                              const SizedBox(width: 4),
                                              Text(
                                                buyerPhone,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: Color(0xFF047857),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                if (buyerEmail.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Email: $buyerEmail',
                                    style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
                                  ),
                                ],
                                if (notes.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    notes,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFF92400E),
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PropertyDocumentsScreen(
                                    propertyId: propertyId,
                                  ),
                                ),
                              ).then((_) => _loadProperties());
                            },
                            icon: const Icon(Icons.upload_file_rounded, size: 15, color: Color(0xFFB45309)),
                            label: const Text(
                              'Manage / Upload Property Documents',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFB45309),
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFF59E0B)),
                              backgroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                if (finalOffers.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.6)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.local_offer_rounded, size: 16, color: Color(0xFF047857)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Final Offers Received (${finalOffers.length})',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF065F46),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...finalOffers.map((offer) {
                          final buyerName = (offer['buyerName'] ?? 'Interested Buyer').toString();
                          final buyerPhone = (offer['buyerPhone'] ?? '').toString();
                          final statusLabel = (offer['statusName'] ?? 'Submitted').toString();
                          final offerAmount = offer['offerAmount'];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFA7F3D0)),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'LKR ${_formatLkr(offerAmount)}',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFF065F46),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '$buyerName${buyerPhone.isNotEmpty ? ' • $buyerPhone' : ''}',
                                        style: const TextStyle(fontSize: 11.5, color: Color(0xFF374151)),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF10B981).withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    statusLabel,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF047857),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 4),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => _openPropertyDetails(property),
                            icon: const Icon(Icons.visibility_rounded, size: 15, color: Color(0xFF047857)),
                            label: const Text(
                              'Review Final Offers & Select Buyer',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF047857),
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFF10B981)),
                              backgroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                if (isChangesRequested && adminNotes != null && adminNotes.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.amber.shade400),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.assignment_late_rounded, size: 16, color: Colors.amber.shade900),
                            const SizedBox(width: 6),
                            Text(
                              'Changes Requested by Admin:',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Colors.amber.shade900,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          adminNotes.trim(),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.amber.shade900,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                if (isRejected && rejectionReason != null && rejectionReason.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.red.shade300),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.cancel_rounded, size: 16, color: Colors.red.shade800),
                            const SizedBox(width: 6),
                            Text(
                              'Listing Declined by Admin:',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Colors.red.shade800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          rejectionReason.trim(),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.red.shade900,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 10),

                // Bottom Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (isDraft) ...[
                      // Resume Editing Draft Button
                      OutlinedButton.icon(
                        onPressed: () => _resumeDraft(property),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          side: const BorderSide(color: primaryCyan),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: const Icon(Icons.play_circle_outline_rounded, size: 16, color: primaryCyan),
                        label: const Text(
                          'Resume Draft',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: primaryCyan,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // 1-Click Submit for Review Button
                      ElevatedButton.icon(
                        onPressed: () => _submitPropertyForApproval(propertyId),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryCyan,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: const Icon(Icons.send_rounded, size: 16),
                        label: const Text(
                          'Submit',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ] else if (isChangesRequested) ...[
                      // Changes Requested: Allow Edit & Direct Resubmit
                      OutlinedButton.icon(
                        onPressed: () => _showDraftActionsSheet(property),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          side: BorderSide(color: Colors.amber.shade700, width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: Icon(Icons.edit_note_rounded, size: 16, color: Colors.amber.shade900),
                        label: Text(
                          'Update Sections',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.amber.shade900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: () => _submitPropertyForApproval(propertyId),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: const Icon(Icons.send_rounded, size: 16),
                        label: const Text(
                          'Resubmit',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ] else ...[
                      IconButton(
                        tooltip: 'Chat with Assigned Realtor',
                        style: IconButton.styleFrom(
                          backgroundColor: primaryCyan.withValues(alpha: 0.1),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.all(8),
                        ),
                        icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18, color: primaryCyan),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatScreen(
                                propertyId: propertyId,
                                propertyTitle: title,
                                recipientId: 'agent_assigned',
                                recipientName: 'Assigned District Realtor',
                                recipientRole: 'agent',
                                currentUserRole: 'seller',
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () => _openPropertyDetails(property),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          side: const BorderSide(color: primaryCyan),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: const Icon(Icons.visibility_outlined, size: 16, color: primaryCyan),
                        label: const Text(
                          'View Details',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: primaryCyan,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // EMPTY STATES
  // ============================================================

  Widget _buildNoPropertiesEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: primaryCyan.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.home_work_outlined,
                size: 42,
                color: primaryCyan,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'No properties yet',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Create your first listing to reach thousands of buyers on ZoGo Realtor.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _openCreateProperty,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryCyan,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              icon: const Icon(Icons.add),
              label: const Text(
                'List Your First Property',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoSearchResultsState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            const Text(
              'No matching properties found',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'We could not find any properties matching "${_searchQuery.isNotEmpty ? _searchQuery : 'selected filters'}".',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                height: 1.5,
                color: Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: _clearAllFilters,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: primaryCyan),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.refresh, size: 16, color: primaryCyan),
              label: const Text(
                'Reset Search & Filters',
                style: TextStyle(color: primaryCyan, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
