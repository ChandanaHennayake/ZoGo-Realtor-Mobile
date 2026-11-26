import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zogo_realtor/core/constants/api_constants.dart';
import 'package:zogo_realtor/core/storage/secure_storage_service.dart';
import 'package:zogo_realtor/features/buyer/data/services/buyer_offer_service.dart';
import 'package:zogo_realtor/features/buyer/models/property_offer_model.dart';
import 'package:zogo_realtor/features/seller/data/services/seller_service.dart';
import 'package:zogo_realtor/features/seller/presentation/screens/create_property/property_amenities_screen.dart';
import 'package:zogo_realtor/features/seller/presentation/screens/create_property/property_basic_screen.dart';
import 'package:zogo_realtor/features/seller/presentation/screens/create_property/property_features_screen.dart';
import 'package:zogo_realtor/features/seller/presentation/screens/create_property/property_financials_screen.dart';
import 'package:zogo_realtor/features/seller/presentation/screens/create_property/property_legal_details_screen.dart';
import 'package:zogo_realtor/features/seller/presentation/screens/create_property/property_documents_screen.dart';
import 'package:zogo_realtor/features/seller/presentation/screens/create_property/property_media_screen.dart';
import 'package:zogo_realtor/features/chat/presentation/screens/chat_screen.dart';

class SellerPropertyDetailsScreen extends StatefulWidget {
  final String propertyId;
  final Map<String, dynamic>? initialData;

  const SellerPropertyDetailsScreen({
    super.key,
    required this.propertyId,
    this.initialData,
  });

  @override
  State<SellerPropertyDetailsScreen> createState() =>
      _SellerPropertyDetailsScreenState();
}

class _SellerPropertyDetailsScreenState
    extends State<SellerPropertyDetailsScreen> {
  static const Color primaryCyan = Color(0xFF00C6D4);
  static const Color darkText = Color(0xFF1A1A1A);
  static const Color secondaryGray = Color(0xFF6B7280);

  final SellerService _sellerService = SellerService();
  final SecureStorageService _secureStorage = SecureStorageService();
  final BuyerOfferService _offerService = BuyerOfferService();

  bool _isLoading = true;
  bool _isPublishing = false;
  String? _processingOfferId;
  String? _errorMessage;
  String? _accessToken;

  Map<String, dynamic> _property = {};
  List<Map<String, dynamic>> _propertyStatuses =
      List.from(SellerService.defaultPropertyStatuses);
  List<Map<String, dynamic>> _media = [];
  List<Map<String, dynamic>> _features = [];
  List<Map<String, dynamic>> _amenities = [];
  Map<String, dynamic>? _financials;
  Map<String, dynamic>? _legalDetails;
  List<Map<String, dynamic>> _documents = [];
  Map<String, dynamic>? _apartmentDetails;

  List<Map<String, dynamic>> _propertyTypesList = [];
  List<Map<String, dynamic>> _listingTypesList = [];
  List<Map<String, dynamic>> _apartmentTypesList = [];
  List<Map<String, dynamic>> _condominiumsList = [];
  List<Map<String, dynamic>> _viewTypesList = [];
  List<Map<String, dynamic>> _furnishingTypesList = [];
  List<Map<String, dynamic>> _ownershipTypesList = [];
  List<Map<String, dynamic>> _documentTypesList = [];

  int _currentImageIndex = 0;
  final PageController _pageController = PageController();

  String _getPropertyTypeName(int? id) {
    if (id == null) return 'Property';
    final match = _propertyTypesList.firstWhere(
      (t) => (t['id'] as num?)?.toInt() == id,
      orElse: () => <String, dynamic>{},
    );
    if (match.isNotEmpty && match['name'] != null) return match['name'].toString();
    return _property['propertyTypeName']?.toString() ?? 'Property';
  }

  String _getListingTypeName(int? id) {
    if (id == null) return 'For Sale';
    final match = _listingTypesList.firstWhere(
      (t) => (t['id'] as num?)?.toInt() == id,
      orElse: () => <String, dynamic>{},
    );
    if (match.isNotEmpty && match['name'] != null) return match['name'].toString();
    return id == 2 ? 'For Rent' : 'For Sale';
  }

  String _getApartmentTypeName(int? id) {
    if (id == null) return 'Standard Apartment';
    final match = _apartmentTypesList.firstWhere(
      (t) => (t['id'] as num?)?.toInt() == id,
      orElse: () => <String, dynamic>{},
    );
    return match['name']?.toString() ?? 'Standard Apartment';
  }

  String _getCondominiumName(String? id) {
    if (id == null || id.isEmpty) return 'Stand-alone / Independent Building';
    final match = _condominiumsList.firstWhere(
      (c) => c['id']?.toString() == id,
      orElse: () => <String, dynamic>{},
    );
    return match['name']?.toString() ?? 'Condominium';
  }

  String _getViewTypeName(int? id) {
    if (id == null) return 'Standard View';
    final match = _viewTypesList.firstWhere(
      (v) => (v['id'] as num?)?.toInt() == id,
      orElse: () => <String, dynamic>{},
    );
    return match['name']?.toString() ?? 'Standard View';
  }

  String _getFurnishingTypeName(int? id) {
    if (id == null) return 'Unfurnished';
    final match = _furnishingTypesList.firstWhere(
      (f) => (f['id'] as num?)?.toInt() == id,
      orElse: () => <String, dynamic>{},
    );
    return match['name']?.toString() ?? 'Unfurnished';
  }

  String _getOwnershipTypeName(int? id) {
    if (id == null) return 'Freehold';
    final match = _ownershipTypesList.firstWhere(
      (o) => (o['id'] as num?)?.toInt() == id,
      orElse: () => <String, dynamic>{},
    );
    return match['name']?.toString() ?? 'Freehold';
  }

  String _getDocumentTypeName(int id) {
    final match = _documentTypesList.firstWhere(
      (d) => (d['id'] as num?)?.toInt() == id,
      orElse: () => <String, dynamic>{},
    );
    return match['name']?.toString() ?? 'Document #$id';
  }

  IconData _getDocumentTypeIcon(String? code, String? name) {
    final c = '$code $name'.toUpperCase();
    if (c.contains('DEED') || c.contains('TITLE')) return Icons.description_outlined;
    if (c.contains('SURVEY') || c.contains('PLAN') || c.contains('MAP')) return Icons.map_outlined;
    if (c.contains('BUILD') || c.contains('ARCHITECT')) return Icons.architecture_outlined;
    if (c.contains('COC') || c.contains('CONFORM')) return Icons.verified_outlined;
    if (c.contains('STREET') || c.contains('VESTING') || c.contains('CLEAR')) return Icons.alt_route_outlined;
    if (c.contains('TAX') || c.contains('RECEIPT') || c.contains('RATES')) return Icons.receipt_long_outlined;
    if (c.contains('POA') || c.contains('ATTORNEY')) return Icons.assignment_ind_outlined;
    return Icons.folder_open_outlined;
  }

  // Known feature icon lookups
  static const Map<int, IconData> _featureIcons = {
    1: Icons.pool_outlined,
    2: Icons.yard_outlined,
    3: Icons.balcony_outlined,
    4: Icons.local_parking_outlined,
    5: Icons.security_outlined,
    6: Icons.videocam_outlined,
    7: Icons.ac_unit_outlined,
    8: Icons.elevator_outlined,
    9: Icons.electrical_services_outlined,
    10: Icons.fitness_center_outlined,
    11: Icons.meeting_room_outlined,
    12: Icons.park_outlined,
    13: Icons.flare_outlined,
    14: Icons.water_drop_outlined,
    15: Icons.roofing_outlined,
    16: Icons.fence_outlined,
    17: Icons.deck_outlined,
    18: Icons.grass_outlined,
    19: Icons.store_mall_directory_outlined,
    20: Icons.speed_outlined,
  };

  // Known amenity icon lookups
  static const Map<int, IconData> _amenityIcons = {
    1: Icons.pool_outlined,
    2: Icons.fitness_center_outlined,
    3: Icons.shield_outlined,
    4: Icons.diversity_3_outlined,
    5: Icons.garage_outlined,
    6: Icons.local_parking_outlined,
    7: Icons.park_outlined,
    8: Icons.bolt_outlined,
    9: Icons.elevator_outlined,
    10: Icons.videocam_outlined,
    11: Icons.deck_outlined,
    12: Icons.yard_outlined,
    13: Icons.cleaning_services_outlined,
    14: Icons.sports_tennis_outlined,
    15: Icons.sports_basketball_outlined,
    16: Icons.menu_book_outlined,
    17: Icons.business_outlined,
    18: Icons.local_laundry_service_outlined,
    19: Icons.pets_outlined,
    20: Icons.wifi_outlined,
  };

  static const Map<int, String> _periodNames = {
    1: 'Monthly',
    2: 'Quarterly',
    3: 'Bi-Annually',
    4: 'Annually',
  };

  @override
  void initState() {
    super.initState();
    if (widget.initialData != null) {
      _property = Map<String, dynamic>.from(widget.initialData!);
    }
    _loadAllPropertyData();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadAllPropertyData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      _accessToken = await _secureStorage.getAccessToken();

      // Load main details, statuses, media, features, amenities, financials, legal, documents, apartment details, and masters in parallel
      final results = await Future.wait([
        _sellerService.getPropertyById(widget.propertyId).catchError((_) => _property),
        _sellerService.getPropertyMedia(widget.propertyId).catchError((_) => <Map<String, dynamic>>[]),
        _sellerService.getPropertyFeatures(widget.propertyId).catchError((_) => <Map<String, dynamic>>[]),
        _sellerService.getPropertyAmenities(widget.propertyId).catchError((_) => <Map<String, dynamic>>[]),
        _sellerService.getPropertyFinancials(widget.propertyId).catchError((_) => null),
        _sellerService.getPropertyLegalDetails(widget.propertyId).catchError((_) => null),
        _sellerService.getPropertyDocuments(widget.propertyId).catchError((_) => <Map<String, dynamic>>[]),
        _sellerService.getPropertyStatuses().catchError((_) => <Map<String, dynamic>>[]),
        _sellerService.getApartmentDetails(widget.propertyId).catchError((_) => null),
        _sellerService.getPropertyTypes().catchError((_) => <Map<String, dynamic>>[]),
        _sellerService.getListingTypes().catchError((_) => <Map<String, dynamic>>[]),
        _sellerService.getApartmentTypes().catchError((_) => <Map<String, dynamic>>[]),
        _sellerService.getCondominiums().catchError((_) => <Map<String, dynamic>>[]),
        _sellerService.getViewTypes().catchError((_) => <Map<String, dynamic>>[]),
        _sellerService.getFurnishingTypes().catchError((_) => <Map<String, dynamic>>[]),
        _sellerService.getOwnershipTypes().catchError((_) => <Map<String, dynamic>>[]),
        _sellerService.getDocumentTypes().catchError((_) => <Map<String, dynamic>>[]),
      ]);

      if (!mounted) return;

      setState(() {
        if (results[0] is Map<String, dynamic> && (results[0] as Map).isNotEmpty) {
          _property = results[0] as Map<String, dynamic>;
        }
        _media = results[1] as List<Map<String, dynamic>>;
        _features = results[2] as List<Map<String, dynamic>>;
        _amenities = results[3] as List<Map<String, dynamic>>;
        _financials = results[4] as Map<String, dynamic>?;
        _legalDetails = results[5] as Map<String, dynamic>?;
        _documents = results[6] as List<Map<String, dynamic>>;
        final fetchedStatuses = results[7] as List<Map<String, dynamic>>;
        if (fetchedStatuses.isNotEmpty) {
          _propertyStatuses = fetchedStatuses;
        }
        _apartmentDetails = results[8] as Map<String, dynamic>?;
        _propertyTypesList = results[9] as List<Map<String, dynamic>>;
        _listingTypesList = results[10] as List<Map<String, dynamic>>;
        _apartmentTypesList = results[11] as List<Map<String, dynamic>>;
        _condominiumsList = results[12] as List<Map<String, dynamic>>;
        _viewTypesList = results[13] as List<Map<String, dynamic>>;
        _furnishingTypesList = results[14] as List<Map<String, dynamic>>;
        _ownershipTypesList = results[15] as List<Map<String, dynamic>>;
        _documentTypesList = results[16] as List<Map<String, dynamic>>;

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  bool get _isDraft {
    final status = (_property['status'] as num?)?.toInt() ?? 1;
    final statusName = (_property['statusName'] ?? '').toString().toLowerCase();
    return status == 1 || statusName == 'draft';
  }

  bool get _isChangesRequested {
    final status = (_property['status'] as num?)?.toInt() ?? 1;
    final statusName = (_property['statusName'] ?? '').toString().toLowerCase();
    return status == 9 || statusName.contains('changes');
  }

  String _getPropertyStatusName() {
    final rawName = _property['statusName']?.toString();
    if (rawName != null && rawName.trim().isNotEmpty) {
      return rawName.trim();
    }
    final rawStatus = (_property['status'] as num?)?.toInt() ?? 1;
    final match = _propertyStatuses.firstWhere(
      (s) => (s['id'] as num?)?.toInt() == rawStatus,
      orElse: () => <String, dynamic>{},
    );
    if (match.isNotEmpty && match['name'] != null) {
      return match['name'].toString();
    }
    return rawStatus == 1 ? 'Draft' : 'Status #$rawStatus';
  }

  ({Color bg, Color border, Color text, IconData icon}) _getStatusVisuals(
      int statusId, String statusName) {
    final lower = statusName.toLowerCase();
    if (statusId == 1 || lower.contains('draft')) {
      return (
        bg: Colors.amber.shade50,
        border: Colors.amber.shade400,
        text: Colors.amber.shade900,
        icon: Icons.edit_note_rounded,
      );
    } else if (statusId == 2 ||
        lower.contains('published') ||
        lower.contains('live')) {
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
    } else {
      return (
        bg: const Color(0xFFF3F4F6),
        border: Colors.grey.shade400,
        text: const Color(0xFF374151),
        icon: Icons.info_outline_rounded,
      );
    }
  }

  String _formatCurrency(dynamic value) {
    if (value == null) return '0';
    final numVal = num.tryParse(value.toString());
    if (numVal == null) return value.toString();
    final parts = numVal.toStringAsFixed(0).split('');
    final buffer = StringBuffer();
    for (int i = 0; i < parts.length; i++) {
      if (i > 0 && (parts.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(parts[i]);
    }
    return buffer.toString();
  }

  Future<void> _publishProperty() async {
    if (_isPublishing) return;

    final isChanges = _isChangesRequested;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.send_rounded, color: isChanges ? Colors.deepPurple : primaryCyan),
            const SizedBox(width: 8),
            Text(isChanges ? 'Resubmit for Approval' : 'Submit for Approval'),
          ],
        ),
        content: Text(
          isChanges
              ? 'Are you ready to resubmit this listing with the requested updates for admin review? Once approved, it will be published to buyers.'
              : 'Are you ready to submit this property listing for admin review and legal verification? Once approved, it will be published to all buyers.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: isChanges ? Colors.deepPurple : primaryCyan,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(isChanges ? 'Resubmit Now' : 'Submit Now'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isPublishing = true;
    });

    try {
      await _sellerService.submitProperty(widget.propertyId);

      if (!mounted) return;

      setState(() {
        _isPublishing = false;
        _property['status'] = 4; // Pending Approval
        _property['statusName'] = 'Pending Approval';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isChanges
                      ? 'Property resubmitted for admin review successfully!'
                      : 'Property submitted for admin review successfully!',
                ),
              ),
            ],
          ),
          backgroundColor: Colors.deepPurple,
          duration: const Duration(seconds: 3),
        ),
      );

      _loadAllPropertyData();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isPublishing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to publish: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  void _showSectionPicker() {
    final typeName = _getPropertyTypeName((_property['propertyTypeId'] as num?)?.toInt());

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
            const SizedBox(height: 18),
            const Text(
              'Select Section to Edit',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: darkText,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'You can start or modify any section of your listing:',
              style: TextStyle(fontSize: 13, color: secondaryGray),
            ),
            const SizedBox(height: 18),
            _buildSectionTile(
              stepNumber: 1,
              title: 'Basic Details',
              subtitle: 'Type, title, location, and price',
              icon: Icons.edit_note_outlined,
              onTap: () async {
                Navigator.pop(context);
                final res = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PropertyBasicScreen(
                      propertyId: widget.propertyId,
                      initialData: _property,
                    ),
                  ),
                );
                if (res == true || mounted) _loadAllPropertyData();
              },
            ),
            _buildSectionTile(
              stepNumber: 2,
              title: 'Unit & Property Details',
              subtitle: 'Condo, floor, area, rooms, layout & features',
              icon: Icons.apartment_rounded,
              onTap: () async {
                Navigator.pop(context);
                final res = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PropertyFeaturesScreen(
                      propertyId: widget.propertyId,
                      propertyType: typeName,
                    ),
                  ),
                );
                if (res == true || mounted) _loadAllPropertyData();
              },
            ),
            _buildSectionTile(
              stepNumber: 3,
              title: 'Property Amenities',
              subtitle: 'Gym, security, playground, clubhouse, etc.',
              icon: Icons.pool_outlined,
              onTap: () async {
                Navigator.pop(context);
                final res = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PropertyAmenitiesScreen(
                      propertyId: widget.propertyId,
                      propertyType: typeName,
                    ),
                  ),
                );
                if (res == true || mounted) _loadAllPropertyData();
              },
            ),
            _buildSectionTile(
              stepNumber: 4,
              title: 'Financials & Charges',
              subtitle: 'Maintenance, sinking fund, pending bills',
              icon: Icons.payments_outlined,
              onTap: () async {
                Navigator.pop(context);
                final res = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PropertyFinancialsScreen(
                      propertyId: widget.propertyId,
                      propertyType: typeName,
                    ),
                  ),
                );
                if (res == true || mounted) _loadAllPropertyData();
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
                      propertyId: widget.propertyId,
                      propertyType: typeName,
                    ),
                  ),
                );
                if (res == true || mounted) _loadAllPropertyData();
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
                      propertyId: widget.propertyId,
                      propertyType: typeName,
                    ),
                  ),
                );
                if (res == true || mounted) _loadAllPropertyData();
              },
            ),
            _buildSectionTile(
              stepNumber: 7,
              title: 'Photos & Media',
              subtitle: 'Upload property photos and videos (10MB max)',
              icon: Icons.photo_library_outlined,
              onTap: () async {
                Navigator.pop(context);
                final res = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PropertyMediaScreen(
                      propertyId: widget.propertyId,
                      propertyType: typeName,
                    ),
                  ),
                );
                if (res == true || mounted) _loadAllPropertyData();
              },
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
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: primaryCyan.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  '$stepNumber',
                  style: const TextStyle(
                    color: primaryCyan,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: darkText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: secondaryGray),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  void _openFullScreenImage(int index) {
    if (_media.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _FullScreenImageViewer(
          media: _media,
          initialIndex: index,
          propertyId: widget.propertyId,
          accessToken: _accessToken,
        ),
      ),
    );
  }

  void _openChatWithAgent() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          propertyId: widget.propertyId,
          propertyTitle: _property['title']?.toString() ?? 'My Property',
          recipientId: 'agent_assigned',
          recipientName: 'Assigned District Realtor',
          recipientRole: 'agent',
          currentUserRole: 'seller',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          _property['title']?.toString() ?? 'Property Details',
          style: const TextStyle(
            color: darkText,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        iconTheme: const IconThemeData(color: darkText),
        actions: [
          IconButton(
            tooltip: 'Chat with Assigned Realtor',
            icon: const Icon(Icons.chat_bubble_outline_rounded, color: primaryCyan),
            onPressed: _openChatWithAgent,
          ),
          IconButton(
            tooltip: 'Edit Sections',
            icon: const Icon(Icons.edit_note, color: primaryCyan),
            onPressed: _showSectionPicker,
          ),
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh, color: darkText),
            onPressed: _loadAllPropertyData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryCyan))
          : _errorMessage != null
              ? _buildErrorView()
              : RefreshIndicator(
                  color: primaryCyan,
                  onRefresh: _loadAllPropertyData,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildImageCarousel(),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildAdminFeedbackBanner(),
                              _buildDocumentRequestsSection(),
                              _buildFinalOffersSection(),
                              _buildStatusAndPriceCard(),
                              const SizedBox(height: 16),
                              _buildLocationCard(),
                              const SizedBox(height: 16),
                              _buildOverviewCard(),
                              const SizedBox(height: 16),
                              if (_apartmentDetails != null) ...[
                                _buildApartmentDetailsCard(),
                                const SizedBox(height: 16),
                              ],
                              _buildFeaturesCard(),
                              const SizedBox(height: 16),
                              _buildAmenitiesCard(),
                              const SizedBox(height: 16),
                              _buildFinancialsCard(),
                              const SizedBox(height: 16),
                              _buildLegalDetailsCard(),
                              const SizedBox(height: 16),
                              _buildDocumentsCard(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
      bottomSheet: _buildBottomBar(),
    );
  }

  List<Map<String, dynamic>> get _documentRequests {
    final raw = _property['documentRequests'] ?? _property['DocumentRequests'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((m) => m.map((k, v) => MapEntry(k.toString(), v)))
        .toList();
  }

  List<PropertyOfferModel> get _finalOffers {
    final raw = _property['finalOffers'] ?? _property['FinalOffers'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((m) => PropertyOfferModel.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  }

  String _formatLkrAmount(double amount) {
    final whole = amount.toStringAsFixed(0);
    return whole.replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
  }

  Future<void> _callPhone(String phone) async {
    final cleaned = phone.replaceAll(RegExp(r'[^\d+]'), '');
    if (cleaned.isEmpty) return;
    try {
      await launchUrl(Uri.parse('tel:$cleaned'), mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  Future<void> _acceptFinalOffer(PropertyOfferModel offer) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            Icon(Icons.verified_rounded, color: Color(0xFF10B981)),
            SizedBox(width: 8),
            Expanded(
              child: Text('Confirm Buyer Selection', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
        content: Text(
          'Accept final offer of LKR ${_formatLkrAmount(offer.offerAmount)} from ${offer.buyerName.isNotEmpty ? offer.buyerName : 'this buyer'}? This will complete the sale, mark the property as Sold, and decline other pending offers.',
          style: const TextStyle(fontSize: 13.5, height: 1.4),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.check_circle_rounded, size: 16),
            label: const Text('Confirm & Sell'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _processingOfferId = offer.offerId);
    try {
      await _offerService.acceptOffer(offer.offerId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Final offer accepted! Property marked as Sold.'),
          backgroundColor: Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
        ),
      );
      await _loadAllPropertyData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _processingOfferId = null);
    }
  }

  Future<void> _declineFinalOffer(PropertyOfferModel offer) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Decline Final Offer', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        content: Text(
          'Decline offer of LKR ${_formatLkrAmount(offer.offerAmount)} from ${offer.buyerName.isNotEmpty ? offer.buyerName : 'buyer'}?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444), foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Decline'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _processingOfferId = offer.offerId);
    try {
      await _offerService.rejectOffer(
        offer.offerId,
        reason: 'Offer declined by seller',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Offer declined.'),
          backgroundColor: Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
        ),
      );
      await _loadAllPropertyData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _processingOfferId = null);
    }
  }

  Widget _buildDocumentRequestsSection() {
    final requests = _documentRequests;
    if (requests.isEmpty) return const SizedBox.shrink();

    final typeName = _getPropertyTypeName((_property['propertyTypeId'] as num?)?.toInt());
    final title = (_property['title'] ?? 'Property').toString();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF59E0B), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.description_rounded, size: 18, color: Color(0xFFB45309)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Document Requested — Buyer Details',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF92400E),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Advisor requested verification documents for "$title" after the buyer-seller visit.',
            style: const TextStyle(fontSize: 12, color: Color(0xFF78350F), height: 1.35),
          ),
          const SizedBox(height: 10),
          ...requests.map((req) {
            final buyerName = (req['buyerName'] ?? 'Interested Buyer').toString();
            final buyerPhone = (req['buyerPhone'] ?? '').toString();
            final buyerEmail = (req['buyerEmail'] ?? '').toString();
            final notes = (req['notes'] ?? '').toString();
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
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
                        radius: 14,
                        backgroundColor: primaryCyan.withValues(alpha: 0.14),
                        child: Text(
                          buyerName.isNotEmpty ? buyerName[0].toUpperCase() : 'B',
                          style: const TextStyle(color: primaryCyan, fontWeight: FontWeight.w800, fontSize: 12),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          buyerName,
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: darkText),
                        ),
                      ),
                      if (buyerPhone.isNotEmpty)
                        InkWell(
                          onTap: () => _callPhone(buyerPhone),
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
                                const Icon(Icons.phone_rounded, size: 13, color: Color(0xFF047857)),
                                const SizedBox(width: 4),
                                Text(
                                  buyerPhone,
                                  style: const TextStyle(
                                    fontSize: 11.5,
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
                    Text('Email: $buyerEmail', style: const TextStyle(fontSize: 11.5, color: secondaryGray)),
                  ],
                  if (notes.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(notes, style: const TextStyle(fontSize: 12, color: Color(0xFF92400E), height: 1.35)),
                  ],
                ],
              ),
            );
          }),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                final res = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PropertyDocumentsScreen(
                      propertyId: widget.propertyId,
                      propertyType: typeName,
                    ),
                  ),
                );
                if (res == true || mounted) _loadAllPropertyData();
              },
              icon: const Icon(Icons.upload_file_rounded, size: 16),
              label: const Text('Upload / Manage Property Documents', style: TextStyle(fontWeight: FontWeight.w700)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD97706),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinalOffersSection() {
    final offers = _finalOffers;
    if (offers.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF10B981), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_offer_rounded, size: 18, color: Color(0xFF047857)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Final Offers Received (${offers.length})',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF065F46),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...offers.map((offer) {
            final isActionable = offer.status == PropertyOfferModel.statusSubmitted ||
                offer.status == PropertyOfferModel.statusCountered;
            final isBusy = _processingOfferId == offer.offerId;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFA7F3D0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'LKR ${_formatLkrAmount(offer.offerAmount)}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF065F46),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: offer.color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          offer.status == PropertyOfferModel.statusAccepted
                              ? 'Selected • Sold'
                              : offer.statusName,
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: offer.color),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              offer.buyerName.isNotEmpty ? offer.buyerName : 'Interested Buyer',
                              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: darkText),
                            ),
                            if (offer.buyerEmail.isNotEmpty)
                              Text(offer.buyerEmail, style: const TextStyle(fontSize: 11.5, color: secondaryGray)),
                          ],
                        ),
                      ),
                      if (offer.buyerPhone.isNotEmpty)
                        IconButton(
                          onPressed: () => _callPhone(offer.buyerPhone),
                          icon: const Icon(Icons.phone_in_talk_rounded, color: Color(0xFF10B981), size: 20),
                          tooltip: 'Call ${offer.buyerPhone}',
                        ),
                    ],
                  ),
                  if (offer.buyerNotes != null && offer.buyerNotes!.trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      offer.buyerNotes!.trim(),
                      style: const TextStyle(fontSize: 12, color: Color(0xFF374151), height: 1.35),
                    ),
                  ],
                  if (isActionable) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: isBusy ? null : () => _declineFinalOffer(offer),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFFCA5A5)),
                              foregroundColor: const Color(0xFFEF4444),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Decline', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            onPressed: isBusy ? null : () => _acceptFinalOffer(offer),
                            icon: isBusy
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : const Icon(Icons.verified_rounded, size: 15),
                            label: Text(
                              isBusy ? 'Processing...' : 'Select & Sell',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF10B981),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 54, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: secondaryGray, fontSize: 14),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadAllPropertyData,
              style: ElevatedButton.styleFrom(backgroundColor: primaryCyan),
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageCarousel() {
    if (_media.isEmpty) {
      return Container(
        height: 240,
        width: double.infinity,
        color: Colors.grey.shade200,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.photo_library_outlined, size: 54, color: Colors.grey.shade400),
            const SizedBox(height: 10),
            Text(
              'No photos uploaded yet',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final typeName = _getPropertyTypeName((_property['propertyTypeId'] as num?)?.toInt());
                final res = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PropertyMediaScreen(
                      propertyId: widget.propertyId,
                      propertyType: typeName,
                    ),
                  ),
                );
                if (res == true || mounted) _loadAllPropertyData();
              },
              icon: const Icon(Icons.add_photo_alternate, color: primaryCyan),
              label: const Text('Add Photos', style: TextStyle(color: primaryCyan)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: primaryCyan),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ),
      );
    }

    return Stack(
      children: [
        SizedBox(
          height: 270,
          width: double.infinity,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _media.length,
            onPageChanged: (index) {
              setState(() {
                _currentImageIndex = index;
              });
            },
            itemBuilder: (context, index) {
              final item = _media[index];
              final mediaId = item['id']?.toString() ?? item['mediaId']?.toString() ?? '';
              final isCover = item['isCover'] == true;
              final mediaType = (item['mediaType'] as num?)?.toInt() ?? 1;

              final imageUrl =
                  '${ApiConstants.baseUrl}/api/v1/properties/${widget.propertyId}/media/$mediaId/download';

              return GestureDetector(
                onTap: () => _openFullScreenImage(index),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      imageUrl,
                      headers: _accessToken != null
                          ? {'Authorization': 'Bearer $_accessToken'}
                          : null,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          color: Colors.grey.shade200,
                          child: const Center(
                            child: CircularProgressIndicator(color: primaryCyan),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey.shade300,
                          child: const Center(
                            child: Icon(Icons.broken_image, size: 48, color: Colors.grey),
                          ),
                        );
                      },
                    ),
                    if (isCover)
                      Positioned(
                        top: 14,
                        left: 14,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: primaryCyan,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.star, color: Colors.white, size: 14),
                              SizedBox(width: 4),
                              Text(
                                'Cover',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (mediaType == 2)
                      Positioned(
                        top: 14,
                        right: 14,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black87,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.videocam, color: Colors.white, size: 14),
                              SizedBox(width: 4),
                              Text(
                                'Video',
                                style: TextStyle(color: Colors.white, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        // Image counter pill
        Positioned(
          bottom: 12,
          right: 14,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${_currentImageIndex + 1} / ${_media.length}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusAndPriceCard() {
    final title = _property['title']?.toString() ?? 'Untitled Property';
    final askingPrice = _property['askingPrice'];
    final isNegotiable = _property['isNegotiable'] == true;
    final referenceNo = _property['referenceNo']?.toString();

    final statusId = (_property['status'] as num?)?.toInt() ?? 1;
    final statusName = _getPropertyStatusName();
    final statusVisuals = _getStatusVisuals(statusId, statusName);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Dynamic Status Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
                      size: 16,
                      color: statusVisuals.text,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      statusName.toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: statusVisuals.text,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              if (referenceNo != null && referenceNo.isNotEmpty)
                Text(
                  'Ref: $referenceNo',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: secondaryGray,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: darkText,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                'LKR ${_formatCurrency(askingPrice)}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: primaryCyan,
                ),
              ),
              if (isNegotiable) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: primaryCyan.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'Negotiable',
                    style: TextStyle(
                      fontSize: 11,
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
    );
  }

  Widget _buildLocationCard() {
    final addressLine1 = _property['addressLine1']?.toString() ?? '';
    final addressLine2 = _property['addressLine2']?.toString() ?? '';
    final city = _property['city']?.toString() ?? '';
    final postalCode = _property['postalCode']?.toString() ?? '';
    final province = _property['province']?.toString() ?? '';
    final district = _property['district']?.toString() ?? '';
    final dsDivision = _property['divisionalSecretariatName']?.toString() ??
        _property['divisionalSecretariat']?['name']?.toString() ??
        _property['dsDivision']?.toString() ?? '';
    final gnDivision = _property['gramaNiladhariName']?.toString() ??
        _property['gramaNiladhariDivision']?['name']?.toString() ??
        _property['gnDivision']?.toString() ?? '';
    final latitude = _property['latitude'];
    final longitude = _property['longitude'];

    final fullAddress = [
      if (addressLine1.isNotEmpty) addressLine1,
      if (addressLine2.isNotEmpty) addressLine2,
      if (city.isNotEmpty) city,
      if (postalCode.isNotEmpty) postalCode,
    ].join(', ');

    return _buildCard(
      title: 'Location Information',
      icon: Icons.location_on_outlined,
      trailing: IconButton(
        icon: const Icon(Icons.edit, size: 18, color: primaryCyan),
        onPressed: () async {
          final res = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PropertyBasicScreen(
                propertyId: widget.propertyId,
                initialData: _property,
              ),
            ),
          );
          if (res == true || mounted) _loadAllPropertyData();
        },
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.map_outlined, color: primaryCyan, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  fullAddress.isEmpty ? 'Address not specified' : fullAddress,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: darkText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Administrative Hierarchy
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Column(
              children: [
                _buildInfoRow(
                  label: 'Province / District',
                  value: '${province.isNotEmpty ? province : '-'} / ${district.isNotEmpty ? district : '-'}',
                ),
                if (dsDivision.isNotEmpty || gnDivision.isNotEmpty) ...[
                  const Divider(height: 16),
                  _buildInfoRow(
                    label: 'DS Division',
                    value: dsDivision.isNotEmpty ? dsDivision : 'Not specified',
                  ),
                  const Divider(height: 16),
                  _buildInfoRow(
                    label: 'GN Division',
                    value: gnDivision.isNotEmpty ? gnDivision : 'Not specified',
                  ),
                ],
                if (city.isNotEmpty || postalCode.isNotEmpty) ...[
                  const Divider(height: 16),
                  _buildInfoRow(
                    label: 'City / Postal Code',
                    value: '${city.isNotEmpty ? city : '-'} ${postalCode.isNotEmpty ? '($postalCode)' : ''}',
                  ),
                ],
              ],
            ),
          ),
          if (latitude != null && longitude != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.pin_drop_outlined, size: 15, color: secondaryGray),
                const SizedBox(width: 6),
                Text(
                  'GPS: $latitude, $longitude',
                  style: const TextStyle(fontSize: 12, color: secondaryGray),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOverviewCard() {
    final propertyTypeId = (_property['propertyTypeId'] as num?)?.toInt() ?? 1;
    final listingTypeId = (_property['listingTypeId'] as num?)?.toInt() ?? 1;
    final description = _property['description']?.toString() ?? '';

    return _buildCard(
      title: 'Overview & Description',
      icon: Icons.info_outline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildBadgeItem(
                label: 'Type',
                value: _getPropertyTypeName(propertyTypeId),
                icon: Icons.home_outlined,
              ),
              const SizedBox(width: 12),
              _buildBadgeItem(
                label: 'Listing',
                value: _getListingTypeName(listingTypeId),
                icon: Icons.sell_outlined,
              ),
            ],
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text(
              'Description',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: darkText,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Color(0xFF4B5563),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildApartmentDetailsCard() {
    final typeName = _getPropertyTypeName((_property['propertyTypeId'] as num?)?.toInt());
    final apt = _apartmentDetails ?? {};
    if (apt.isEmpty) return const SizedBox.shrink();

    final condoId = apt['condominiumId']?.toString();
    final condoName = _getCondominiumName(condoId);
    final aptTypeId = (apt['apartmentTypeId'] as num?)?.toInt();
    final aptTypeName = _getApartmentTypeName(aptTypeId);
    final floorNumber = apt['floorNumber']?.toString() ?? '-';
    final unitNumber = apt['unitNumber']?.toString() ?? '-';
    final isCornerUnit = apt['isCornerUnit'] == true;
    final floorArea = apt['floorAreaSqFt'];
    final areaText = floorArea != null ? '${_formatCurrency(floorArea)} Sq.Ft' : '-';

    final bedroomCount = (apt['bedroomCount'] as num?)?.toInt() ?? 0;
    final masterBedroomCount = (apt['masterBedroomCount'] as num?)?.toInt() ?? 0;
    final bathroomCount = (apt['bathroomCount'] as num?)?.toInt() ?? 0;
    final attachedBathroomCount = (apt['attachedBathroomCount'] as num?)?.toInt() ?? 0;
    final balconyCount = (apt['balconyCount'] as num?)?.toInt() ?? 0;

    final viewTypeId = (apt['viewTypeId'] as num?)?.toInt();
    final viewTypeName = _getViewTypeName(viewTypeId);
    final furnishingTypeId = (apt['furnishingTypeId'] as num?)?.toInt();
    final furnishingTypeName = _getFurnishingTypeName(furnishingTypeId);

    final List<String> utilitySpaces = [];
    if (apt['hasMaidRoom'] == true) utilitySpaces.add("Maid's Room");
    if (apt['hasMaidBathroom'] == true) utilitySpaces.add("Maid's Bathroom");
    if (apt['hasLaundryArea'] == true) utilitySpaces.add('Laundry Area');
    if (apt['hasStorageRoom'] == true) utilitySpaces.add('Storage Room');
    if (apt['hasWalkInCloset'] == true) utilitySpaces.add('Walk-in Closet');
    if (apt['hasDriversRoom'] == true) utilitySpaces.add("Driver's Quarters");

    return _buildCard(
      title: 'Apartment & Unit Details',
      icon: Icons.apartment_rounded,
      trailing: IconButton(
        icon: const Icon(Icons.edit, size: 18, color: primaryCyan),
        onPressed: () async {
          final res = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PropertyFeaturesScreen(
                propertyId: widget.propertyId,
                propertyType: typeName,
              ),
            ),
          );
          if (res == true || mounted) _loadAllPropertyData();
        },
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Condominium / Building info
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Row(
              children: [
                const Icon(Icons.location_city_rounded, color: primaryCyan, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Condominium / Complex',
                        style: TextStyle(fontSize: 11, color: secondaryGray),
                      ),
                      Text(
                        condoName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: darkText,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6366F1).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    aptTypeName,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF6366F1),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Unit Specs Row
          Row(
            children: [
              _buildBadgeItem(
                label: 'Floor / Unit',
                value: 'Fl. $floorNumber / #$unitNumber',
                icon: Icons.layers_outlined,
              ),
              const SizedBox(width: 10),
              _buildBadgeItem(
                label: 'Total Floor Area',
                value: areaText,
                icon: Icons.square_foot_outlined,
              ),
            ],
          ),
          const SizedBox(height: 10),

          // View and Furnishing Row
          Row(
            children: [
              _buildBadgeItem(
                label: 'View Type',
                value: viewTypeName,
                icon: Icons.landscape_outlined,
              ),
              const SizedBox(width: 10),
              _buildBadgeItem(
                label: 'Furnishing',
                value: furnishingTypeName,
                icon: Icons.chair_outlined,
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Room Counts Grid
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Column(
              children: [
                _buildInfoRow(
                  label: 'Bedrooms',
                  value: '$bedroomCount ($masterBedroomCount Master)',
                ),
                const Divider(height: 16),
                _buildInfoRow(
                  label: 'Bathrooms',
                  value: '$bathroomCount ($attachedBathroomCount Attached)',
                ),
                const Divider(height: 16),
                _buildInfoRow(
                  label: 'Balconies',
                  value: '$balconyCount',
                ),
                if (isCornerUnit) ...[
                  const Divider(height: 16),
                  _buildInfoRow(
                    label: 'Unit Position',
                    value: 'Corner Unit (Prime Exposure)',
                    valueColor: const Color(0xFF6366F1),
                  ),
                ],
              ],
            ),
          ),

          // Utility Spaces Tags
          if (utilitySpaces.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text(
              'Additional & Utility Spaces',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: darkText,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: utilitySpaces.map((space) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: primaryCyan.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: primaryCyan.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle_outline, size: 14, color: primaryCyan),
                      const SizedBox(width: 6),
                      Text(
                        space,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: darkText,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBadgeItem({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          children: [
            Icon(icon, color: primaryCyan, size: 20),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 11, color: secondaryGray),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: darkText,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturesCard() {
    final typeName = _getPropertyTypeName((_property['propertyTypeId'] as num?)?.toInt());

    return _buildCard(
      title: 'Property Features (${_features.length})',
      icon: Icons.star_outline_rounded,
      trailing: IconButton(
        icon: const Icon(Icons.edit, size: 18, color: primaryCyan),
        onPressed: () async {
          final res = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PropertyFeaturesScreen(
                propertyId: widget.propertyId,
                propertyType: typeName,
              ),
            ),
          );
          if (res == true || mounted) _loadAllPropertyData();
        },
      ),
      child: _features.isEmpty
          ? const Text(
              'No features selected yet.',
              style: TextStyle(color: secondaryGray, fontSize: 13),
            )
          : Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _features.map((f) {
                final featureId = (f['featureId'] ?? f['FeatureId'] ?? f['id']) as num?;
                final featureName = f['featureName']?.toString() ??
                    f['FeatureName']?.toString() ??
                    'Feature';
                final icon = featureId != null
                    ? (_featureIcons[featureId.toInt()] ?? Icons.check_circle_outline)
                    : Icons.check_circle_outline;

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: primaryCyan.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: primaryCyan.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 16, color: primaryCyan),
                      const SizedBox(width: 6),
                      Text(
                        featureName,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: darkText,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }

  Widget _buildAmenitiesCard() {
    final typeName = _getPropertyTypeName((_property['propertyTypeId'] as num?)?.toInt());

    return _buildCard(
      title: 'Property Amenities (${_amenities.length})',
      icon: Icons.pool_outlined,
      trailing: IconButton(
        icon: const Icon(Icons.edit, size: 18, color: primaryCyan),
        onPressed: () async {
          final res = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PropertyAmenitiesScreen(
                propertyId: widget.propertyId,
                propertyType: typeName,
              ),
            ),
          );
          if (res == true || mounted) _loadAllPropertyData();
        },
      ),
      child: _amenities.isEmpty
          ? const Text(
              'No amenities selected yet.',
              style: TextStyle(color: secondaryGray, fontSize: 13),
            )
          : Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _amenities.map((a) {
                final amenityId = (a['amenityId'] ?? a['AmenityId'] ?? a['id']) as num?;
                final amenityName = a['amenityName']?.toString() ??
                    a['AmenityName']?.toString() ??
                    'Amenity';
                final icon = amenityId != null
                    ? (_amenityIcons[amenityId.toInt()] ?? Icons.verified_outlined)
                    : Icons.verified_outlined;

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 16, color: primaryCyan),
                      const SizedBox(width: 6),
                      Text(
                        amenityName,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: darkText,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }

  Widget _buildFinancialsCard() {
    final typeName = _getPropertyTypeName((_property['propertyTypeId'] as num?)?.toInt());
    final fin = _financials;

    return _buildCard(
      title: 'Financials & Charges',
      icon: Icons.payments_outlined,
      trailing: IconButton(
        icon: const Icon(Icons.edit, size: 18, color: primaryCyan),
        onPressed: () async {
          final res = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PropertyFinancialsScreen(
                propertyId: widget.propertyId,
                propertyType: typeName,
              ),
            ),
          );
          if (res == true || mounted) _loadAllPropertyData();
        },
      ),
      child: fin == null
          ? const Text(
              'No financial details entered yet.',
              style: TextStyle(color: secondaryGray, fontSize: 13),
            )
          : Column(
              children: [
                _buildInfoRow(
                  label: 'Maintenance Fee',
                  value:
                      'LKR ${_formatCurrency(fin['maintenanceFee'])} / ${_periodNames[(fin['maintenanceFeePeriod'] as num?)?.toInt()] ?? 'Monthly'}',
                ),
                const Divider(height: 18),
                _buildInfoRow(
                  label: 'Sinking Fund',
                  value:
                      'LKR ${_formatCurrency(fin['sinkingFundAmount'])} / ${_periodNames[(fin['sinkingFundPeriod'] as num?)?.toInt()] ?? 'Monthly'}',
                ),
                const Divider(height: 18),
                _buildInfoRow(
                  label: 'Utility Bills Status',
                  value: fin['billsUpToDate'] == true ? 'Up to Date' : 'Pending Bills',
                  valueColor: fin['billsUpToDate'] == true
                      ? Colors.green.shade700
                      : Colors.orange.shade800,
                ),
                if (fin['hasOutstandingCharges'] == true) ...[
                  const Divider(height: 18),
                  _buildInfoRow(
                    label: 'Outstanding Amount',
                    value: 'LKR ${_formatCurrency(fin['outstandingAmount'])}',
                    valueColor: Colors.red.shade700,
                  ),
                  if (fin['outstandingDescription'] != null &&
                      fin['outstandingDescription'].toString().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Note: ${fin['outstandingDescription']}',
                        style: const TextStyle(fontSize: 12, color: secondaryGray),
                      ),
                    ),
                  ],
                ],
              ],
            ),
    );
  }

  Widget _buildLegalDetailsCard() {
    final typeName = _getPropertyTypeName((_property['propertyTypeId'] as num?)?.toInt());
    final legal = _legalDetails;

    return _buildCard(
      title: 'Legal Details',
      icon: Icons.gavel_outlined,
      trailing: IconButton(
        icon: const Icon(Icons.edit, size: 18, color: primaryCyan),
        onPressed: () async {
          final res = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PropertyLegalDetailsScreen(
                propertyId: widget.propertyId,
                propertyType: typeName,
              ),
            ),
          );
          if (res == true || mounted) _loadAllPropertyData();
        },
      ),
      child: legal == null
          ? const Text(
              'No legal details entered yet.',
              style: TextStyle(color: secondaryGray, fontSize: 13),
            )
          : Column(
              children: [
                _buildInfoRow(
                  label: 'Ownership Type',
                  value: _getOwnershipTypeName((legal['ownershipType'] as num?)?.toInt()),
                ),
                const Divider(height: 18),
                _buildInfoRow(
                  label: 'Mortgage',
                  value: legal['hasMortgage'] == true
                      ? 'Yes (${legal['mortgageProvider'] ?? 'Provider not specified'})'
                      : 'None / Cleared',
                ),
                const Divider(height: 18),
                _buildInfoRow(
                  label: 'Legal Disputes / Issues',
                  value: legal['hasLegalIssues'] == true
                      ? 'Disclosed (${legal['legalIssueDescription'] ?? ''})'
                      : 'None / Clear Title',
                  valueColor: legal['hasLegalIssues'] == true
                      ? Colors.orange.shade800
                      : Colors.green.shade700,
                ),
                const Divider(height: 18),
                _buildInfoRow(
                  label: 'Legal Verification',
                  value: legal['legalVerified'] == true ? 'Verified' : 'Pending',
                  valueColor: legal['legalVerified'] == true
                      ? Colors.green.shade700
                      : Colors.grey.shade700,
                ),
              ],
            ),
    );
  }

  Widget _buildDocumentsCard() {
    final typeName = _getPropertyTypeName((_property['propertyTypeId'] as num?)?.toInt());

    return _buildCard(
      title: 'Legal & Official Documents (${_documents.length})',
      icon: Icons.folder_shared_outlined,
      trailing: IconButton(
        icon: const Icon(Icons.edit, size: 18, color: primaryCyan),
        tooltip: 'Manage Documents',
        onPressed: () async {
          final res = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PropertyDocumentsScreen(
                propertyId: widget.propertyId,
                propertyType: typeName,
              ),
            ),
          );
          if (res == true || mounted) _loadAllPropertyData();
        },
      ),
      child: _documents.isEmpty
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'No documents uploaded yet. Uploading deeds and approvals helps buyers verify your listing faster.',
                  style: TextStyle(color: secondaryGray, fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final res = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PropertyDocumentsScreen(
                          propertyId: widget.propertyId,
                          propertyType: typeName,
                        ),
                      ),
                    );
                    if (res == true || mounted) _loadAllPropertyData();
                  },
                  icon: const Icon(Icons.upload_file, size: 16, color: primaryCyan),
                  label: const Text(
                    'Upload Documents',
                    style: TextStyle(color: primaryCyan, fontWeight: FontWeight.w700),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: primaryCyan),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            )
          : Column(
              children: _documents.map((doc) {
                final typeId = (doc['documentTypeId'] as num?)?.toInt() ?? 1;
                final docTypeName = _getDocumentTypeName(typeId);
                final docIcon = _getDocumentTypeIcon(doc['documentTypeCode']?.toString(), docTypeName);
                final fileName = doc['originalFileName']?.toString() ?? 'Document';
                final bytes = doc['fileSizeBytes'];
                final num b = bytes is num ? bytes : num.tryParse(bytes?.toString() ?? '0') ?? 0;
                final sizeText = b >= (1024 * 1024)
                    ? '${(b / (1024 * 1024)).toStringAsFixed(1)} MB'
                    : '${(b / 1024).toStringAsFixed(0)} KB';
                final status = doc['status'] as num? ?? 1;

                Color badgeBg;
                Color badgeFg;
                String badgeText;
                switch (status.toInt()) {
                  case 2:
                    badgeBg = Colors.amber.shade50;
                    badgeFg = Colors.amber.shade900;
                    badgeText = 'Under Review';
                    break;
                  case 3:
                    badgeBg = Colors.green.shade50;
                    badgeFg = Colors.green.shade700;
                    badgeText = 'Verified';
                    break;
                  case 4:
                    badgeBg = Colors.red.shade50;
                    badgeFg = Colors.red.shade700;
                    badgeText = 'Rejected';
                    break;
                  default:
                    badgeBg = const Color(0xFFE0F7FA);
                    badgeFg = const Color(0xFF00838F);
                    badgeText = 'Uploaded';
                    break;
                }

                final rejectionReason = doc['rejectionReason']?.toString();
                final isDocRejected = status.toInt() == 4;

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDocRejected ? Colors.red.shade50.withValues(alpha: 0.5) : const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: isDocRejected ? Colors.red.shade200 : const Color(0xFFE5E7EB)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: isDocRejected ? Colors.red.shade100 : primaryCyan.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(docIcon, color: isDocRejected ? Colors.red.shade700 : primaryCyan, size: 20),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  docTypeName,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: darkText,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$fileName ($sizeText)',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: secondaryGray,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: badgeBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              badgeText,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: badgeFg,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (isDocRejected && rejectionReason != null && rejectionReason.trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.error_outline, size: 14, color: Colors.red.shade700),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Reason: $rejectionReason',
                                  style: TextStyle(fontSize: 11, color: Colors.red.shade900),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }

  Widget _buildInfoRow({
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: secondaryGray),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: valueColor ?? darkText,
          ),
        ),
      ],
    );
  }

  Widget _buildCard({
    required String title,
    required IconData icon,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: primaryCyan, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: darkText,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget? _buildBottomBar() {
    final isDraft = _isDraft;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: _openChatWithAgent,
              child: Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: primaryCyan.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: primaryCyan.withValues(alpha: 0.3)),
                ),
                child: const Icon(Icons.chat_bubble_rounded, color: primaryCyan, size: 20),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _showSectionPicker,
                icon: const Icon(Icons.edit_outlined, color: primaryCyan),
                label: const Text(
                  'Edit Sections',
                  style: TextStyle(
                    color: primaryCyan,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: primaryCyan, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            if (isDraft || _isChangesRequested) ...[
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isPublishing ? null : _publishProperty,
                  icon: _isPublishing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.send_rounded, color: Colors.white),
                  label: Text(
                    _isPublishing
                        ? 'Submitting...'
                        : (_isChangesRequested ? 'Resubmit for Approval' : 'Submit for Review'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: _isChangesRequested ? Colors.deepPurple : primaryCyan,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAdminFeedbackBanner() {
    final adminNotes = _property['adminNotes']?.toString() ?? _property['adminFeedback']?.toString();
    final rejectionReason = _property['rejectionReason']?.toString();
    final isChanges = _isChangesRequested;
    final status = (_property['status'] as num?)?.toInt() ?? 1;
    final isRejected = status == 10;

    if (isChanges && adminNotes != null && adminNotes.trim().isNotEmpty) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBEB),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.amber.shade400, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.amber.shade100.withValues(alpha: 0.5),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.assignment_late_rounded, color: Colors.amber.shade900, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Changes Requested by Admin',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Colors.amber.shade900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              adminNotes.trim(),
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: Color(0xFF451A03),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.info_outline, size: 14, color: Colors.amber.shade800),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Use "Edit Sections" below to update, then tap "Resubmit for Approval".',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.amber.shade800,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    if (isRejected && rejectionReason != null && rejectionReason.trim().isNotEmpty) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.red.shade300, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.cancel_rounded, color: Colors.red.shade800, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Listing Declined by Admin',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Colors.red.shade800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              rejectionReason.trim(),
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: Colors.red.shade900,
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

class _FullScreenImageViewer extends StatefulWidget {
  final List<Map<String, dynamic>> media;
  final int initialIndex;
  final String propertyId;
  final String? accessToken;

  const _FullScreenImageViewer({
    required this.media,
    required this.initialIndex,
    required this.propertyId,
    this.accessToken,
  });

  @override
  State<_FullScreenImageViewer> createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<_FullScreenImageViewer> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          '${_currentIndex + 1} / ${widget.media.length}',
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.media.length,
        onPageChanged: (i) => setState(() => _currentIndex = i),
        itemBuilder: (context, index) {
          final item = widget.media[index];
          final mediaId = item['id']?.toString() ?? item['mediaId']?.toString() ?? '';
          final imageUrl =
              '${ApiConstants.baseUrl}/api/v1/properties/${widget.propertyId}/media/$mediaId/download';

          return InteractiveViewer(
            minScale: 0.5,
            maxScale: 4.0,
            child: Center(
              child: Image.network(
                imageUrl,
                headers: widget.accessToken != null
                    ? {'Authorization': 'Bearer ${widget.accessToken}'}
                    : null,
                fit: BoxFit.contain,
                loadingBuilder: (_, child, prog) {
                  if (prog == null) return child;
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  );
                },
                errorBuilder: (context, error, stackTrace) => const Center(
                  child: Icon(Icons.broken_image, size: 60, color: Colors.white54),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
