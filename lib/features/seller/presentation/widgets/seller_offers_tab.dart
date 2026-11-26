import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../buyer/data/services/buyer_offer_service.dart';
import '../../../buyer/models/property_offer_model.dart';

class SellerOffersTab extends StatefulWidget {
  const SellerOffersTab({super.key});

  @override
  State<SellerOffersTab> createState() => _SellerOffersTabState();
}

class _SellerOffersTabState extends State<SellerOffersTab> {
  static const Color primaryCyan = Color(0xFF00C6D4);
  static const Color purpleAccent = Color(0xFF6366F1);
  static const Color darkSlate = Color(0xFF0F172A);

  final BuyerOfferService _offerService = BuyerOfferService();

  String _formatCurrency(double amount) {
    final whole = amount.toStringAsFixed(0);
    return whole.replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
  }

  String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final hour12 = local.hour == 0 ? 12 : (local.hour > 12 ? local.hour - 12 : local.hour);
    final amPm = local.hour >= 12 ? 'PM' : 'AM';
    final min = local.minute.toString().padLeft(2, '0');
    return '${local.day.toString().padLeft(2, '0')} ${months[local.month - 1]} ${local.year}, $hour12:$min $amPm';
  }

  List<PropertyOfferModel> _offers = [];
  bool _isLoading = true;
  String? _error;
  String _selectedFilter = 'pending'; // pending, all, accepted, rejected
  String? _processingOfferId;

  @override
  void initState() {
    super.initState();
    _loadOffers();
  }

  Future<void> _loadOffers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final list = await _offerService.getSellerOffers();
      if (!mounted) return;
      setState(() {
        _offers = list;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  List<PropertyOfferModel> get _filteredOffers {
    return _offers.where((o) {
      switch (_selectedFilter) {
        case 'pending':
          return o.status == PropertyOfferModel.statusSubmitted ||
              o.status == PropertyOfferModel.statusCountered;
        case 'accepted':
          return o.status == PropertyOfferModel.statusAccepted;
        case 'rejected':
          return o.status == PropertyOfferModel.statusRejected ||
              o.status == PropertyOfferModel.statusWithdrawn ||
              o.status == PropertyOfferModel.statusExpired;
        default:
          return true;
      }
    }).toList();
  }

  Future<void> _callBuyer(String phone) async {
    final cleaned = phone.replaceAll(RegExp(r'[^\d+]'), '');
    if (cleaned.isEmpty) return;
    final uri = Uri.parse('tel:$cleaned');
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  Future<void> _handleAcceptOffer(PropertyOfferModel offer) async {
    final notesController = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.verified_rounded, color: Color(0xFF10B981)),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Confirm Buyer Selection',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sell "${offer.propertyTitle}" to ${offer.buyerName.isNotEmpty ? offer.buyerName : 'this buyer'} for LKR ${_formatCurrency(offer.offerAmount)}?',
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text(
              'Accepting this final offer will mark your property as Sold and decline any other competing offers on the same property.',
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B), height: 1.4),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notesController,
              decoration: InputDecoration(
                labelText: 'Closing Notes (optional)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.check_circle_rounded, size: 16),
            label: const Text('Confirm & Sell', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _processingOfferId = offer.offerId);
    try {
      await _offerService.acceptOffer(
        offer.offerId,
        notes: notesController.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Sale confirmed with ${offer.buyerName.isNotEmpty ? offer.buyerName : 'buyer'}! Property marked as Sold.',
          ),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
        ),
      );
      await _loadOffers();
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

  Future<void> _handleDeclineOffer(PropertyOfferModel offer) async {
    final reasonController = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.cancel_outlined, color: Color(0xFFEF4444)),
            SizedBox(width: 8),
            Text('Decline Final Offer', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Decline LKR ${_formatCurrency(offer.offerAmount)} from ${offer.buyerName.isNotEmpty ? offer.buyerName : 'buyer'}?',
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              decoration: InputDecoration(
                labelText: 'Reason (optional)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Decline Offer'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _processingOfferId = offer.offerId);
    try {
      await _offerService.rejectOffer(
        offer.offerId,
        reason: reasonController.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Offer declined.'),
          backgroundColor: Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
        ),
      );
      await _loadOffers();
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

  @override
  Widget build(BuildContext context) {
    final pendingCount = _offers
        .where((o) =>
            o.status == PropertyOfferModel.statusSubmitted ||
            o.status == PropertyOfferModel.statusCountered)
        .length;

    return Container(
      color: const Color(0xFFF7F9FA),
      child: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: primaryCyan.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.gavel_rounded, color: primaryCyan, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Final Buyer Offers',
                            style: TextStyle(
                              color: darkSlate,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          Text(
                            pendingCount > 0
                                ? '$pendingCount offer(s) ready for your buyer selection'
                                : 'Review completed-document offers for your listings',
                            style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _loadOffers,
                      icon: const Icon(Icons.refresh_rounded, color: primaryCyan),
                      tooltip: 'Refresh Offers',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('pending', 'Pending ($pendingCount)'),
                      const SizedBox(width: 8),
                      _buildFilterChip('accepted', 'Selected / Sold'),
                      const SizedBox(width: 8),
                      _buildFilterChip('rejected', 'Declined'),
                      const SizedBox(width: 8),
                      _buildFilterChip('all', 'All (${_offers.length})'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Body
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: primaryCyan))
                : _error != null
                    ? _buildErrorState()
                    : _filteredOffers.isEmpty
                        ? _buildEmptyState()
                        : RefreshIndicator(
                            color: primaryCyan,
                            onRefresh: _loadOffers,
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                              itemCount: _filteredOffers.length,
                              separatorBuilder: (_, _) => const SizedBox(height: 14),
                              itemBuilder: (_, i) => _buildOfferCard(_filteredOffers[i]),
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String key, String label) {
    final selected = _selectedFilter == key;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = key),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? primaryCyan : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? primaryCyan : const Color(0xFFE2E8F0),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : const Color(0xFF475569),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildOfferCard(PropertyOfferModel offer) {
    final isActionable = offer.status == PropertyOfferModel.statusSubmitted ||
        offer.status == PropertyOfferModel.statusCountered;
    final isBusy = _processingOfferId == offer.offerId;
    final locationText = [offer.cityName, offer.districtName]
        .where((s) => s.trim().isNotEmpty)
        .join(', ');

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: offer.status == PropertyOfferModel.statusAccepted
              ? const Color(0xFF10B981).withValues(alpha: 0.5)
              : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status + Ref Row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: offer.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: offer.color.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(offer.icon, size: 13, color: offer.color),
                      const SizedBox(width: 5),
                      Text(
                        offer.status == PropertyOfferModel.statusAccepted
                            ? 'Selected Buyer • Sold'
                            : offer.statusName,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: offer.color,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                if (offer.propertyReferenceNo.isNotEmpty)
                  Text(
                    '#${offer.propertyReferenceNo}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF64748B),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 12),

            // Property Summary
            Text(
              offer.propertyTitle,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),
            if (locationText.isNotEmpty) ...[
              const SizedBox(height: 3),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF64748B)),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      locationText,
                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 12),

            // Final Offer Amount Highlight Box
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    primaryCyan.withValues(alpha: 0.1),
                    purpleAccent.withValues(alpha: 0.08),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: primaryCyan.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'FINAL OFFER AMOUNT',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF475569),
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'LKR ${_formatCurrency(offer.offerAmount)}',
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (offer.askingPrice > 0)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'Asking Price',
                          style: TextStyle(fontSize: 10.5, color: Color(0xFF64748B)),
                        ),
                        Text(
                          'LKR ${_formatCurrency(offer.askingPrice)}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Buyer Details Box
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: purpleAccent.withValues(alpha: 0.15),
                        child: Text(
                          offer.buyerName.isNotEmpty ? offer.buyerName[0].toUpperCase() : 'B',
                          style: const TextStyle(
                            color: purpleAccent,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              offer.buyerName.isNotEmpty ? offer.buyerName : 'Interested Buyer',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            if (offer.buyerEmail.isNotEmpty)
                              Text(
                                offer.buyerEmail,
                                style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                              ),
                          ],
                        ),
                      ),
                      if (offer.buyerPhone.isNotEmpty)
                        IconButton(
                          onPressed: () => _callBuyer(offer.buyerPhone),
                          icon: const Icon(Icons.phone_in_talk_rounded, color: Color(0xFF10B981), size: 20),
                          tooltip: 'Call ${offer.buyerPhone}',
                        ),
                    ],
                  ),
                  if (offer.buyerPhone.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Phone: ${offer.buyerPhone}',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF475569), fontWeight: FontWeight.w600),
                    ),
                  ],
                  if (offer.buyerNotes != null && offer.buyerNotes!.trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      offer.buyerNotes!.trim(),
                      style: const TextStyle(fontSize: 12, color: Color(0xFF334155), height: 1.35),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    'Submitted: ${_formatDate(offer.createdAt)}',
                    style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                  ),
                ],
              ),
            ),

            if (isActionable) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: OutlinedButton.icon(
                      onPressed: isBusy ? null : () => _handleDeclineOffer(offer),
                      icon: const Icon(Icons.close_rounded, size: 16, color: Color(0xFFEF4444)),
                      label: const Text(
                        'Decline',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFFEF4444)),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFFCA5A5)),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: ElevatedButton.icon(
                      onPressed: isBusy ? null : () => _handleAcceptOffer(offer),
                      icon: isBusy
                          ? const SizedBox(
                              width: 15,
                              height: 15,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.verified_rounded, size: 17),
                      label: Text(
                        isBusy ? 'Processing...' : 'Select & Sell to Buyer',
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ] else if (offer.sellerNotes != null && offer.sellerNotes!.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                'Note: ${offer.sellerNotes!.trim()}',
                style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Color(0xFF64748B)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: primaryCyan.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.handshake_outlined, size: 42, color: primaryCyan),
            ),
            const SizedBox(height: 16),
            const Text(
              'No Final Offers Yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
            ),
            const SizedBox(height: 8),
            const Text(
              'Once your Realtor Advisor completes document verification and submits a final offer from interested buyers, they will appear here for your selection.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Color(0xFF64748B), height: 1.45),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 44, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text(
              _error ?? 'Could not load offers',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13.5, color: Color(0xFF475569)),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: _loadOffers,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(backgroundColor: primaryCyan, foregroundColor: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
