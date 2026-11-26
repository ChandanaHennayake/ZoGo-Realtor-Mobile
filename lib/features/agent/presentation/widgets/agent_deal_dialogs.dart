import 'package:flutter/material.dart';

class FinalOfferDialogResult {
  final double offerAmount;
  final String notes;

  const FinalOfferDialogResult({
    required this.offerAmount,
    required this.notes,
  });
}

Future<String?> showMarkDocumentsRequestedDialog(
  BuildContext context, {
  required String propertyTitle,
  required String buyerName,
  bool darkMode = false,
}) async {
  final notesController = TextEditingController();
  const bg = Colors.white;
  const textPrimary = Color(0xFF0F172A);
  const textSecondary = Color(0xFF475569);
  const fill = Color(0xFFF8FAFC);

  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: Row(
        children: [
          const Icon(Icons.description_rounded, color: Color(0xFFF59E0B), size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Request Documents',
              style: TextStyle(color: textPrimary, fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Move "$propertyTitle" with buyer $buyerName to Document Requested? The seller will see both buyer and property details in their Listings tab.',
              style: TextStyle(color: textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notesController,
              style: TextStyle(color: textPrimary, fontSize: 13),
              decoration: InputDecoration(
                labelText: 'Required Document Notes (optional)',
                labelStyle: TextStyle(color: textSecondary, fontSize: 12),
                hintText: 'e.g., Deed copy, Survey plan, NIC verification',
                hintStyle: TextStyle(color: textSecondary.withValues(alpha: 0.6), fontSize: 12),
                filled: true,
                fillColor: fill,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: textSecondary.withValues(alpha: 0.25)),
                ),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, null),
          child: Text('Cancel', style: TextStyle(color: textSecondary)),
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF59E0B),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: () => Navigator.pop(ctx, notesController.text.trim()),
          icon: const Icon(Icons.send_rounded, size: 16),
          label: const Text('Request Docs', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
      ],
    ),
  );
}

Future<FinalOfferDialogResult?> showMarkFinalOfferDialog(
  BuildContext context, {
  required String propertyTitle,
  required String buyerName,
  required double initialPrice,
  bool darkMode = false,
}) async {
  final amountController = TextEditingController(
    text: initialPrice > 0 ? initialPrice.toStringAsFixed(0) : '',
  );
  final notesController = TextEditingController();
  String? errorText;

  const bg = Colors.white;
  const textPrimary = Color(0xFF0F172A);
  const textSecondary = Color(0xFF475569);
  const fill = Color(0xFFF8FAFC);

  return showDialog<FinalOfferDialogResult>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setStateDialog) => AlertDialog(
        backgroundColor: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            const Icon(Icons.local_offer_rounded, color: Color(0xFF00C6D4), size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Mark Final Offer',
                style: TextStyle(color: textPrimary, fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Documents completed for $buyerName on "$propertyTitle". Submit the agreed final offer for the seller\'s selection.',
                style: TextStyle(color: textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: TextStyle(color: textPrimary, fontSize: 15, fontWeight: FontWeight.w700),
                decoration: InputDecoration(
                  labelText: 'Final Offer Amount (LKR) *',
                  labelStyle: TextStyle(color: textSecondary, fontSize: 12),
                  errorText: errorText,
                  filled: true,
                  fillColor: fill,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesController,
                style: TextStyle(color: textPrimary, fontSize: 13),
                decoration: InputDecoration(
                  labelText: 'Advisor / Offer Notes (optional)',
                  labelStyle: TextStyle(color: textSecondary, fontSize: 12),
                  hintText: 'e.g., Deeds verified, buyer ready for settlement',
                  hintStyle: TextStyle(color: textSecondary.withValues(alpha: 0.6), fontSize: 12),
                  filled: true,
                  fillColor: fill,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, null),
            child: Text('Cancel', style: TextStyle(color: textSecondary)),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00C6D4),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              final cleaned = amountController.text.replaceAll(',', '').trim();
              final parsed = double.tryParse(cleaned);
              if (parsed == null || parsed <= 0) {
                setStateDialog(() => errorText = 'Enter a valid offer amount > 0');
                return;
              }
              Navigator.pop(
                ctx,
                FinalOfferDialogResult(
                  offerAmount: parsed,
                  notes: notesController.text.trim(),
                ),
              );
            },
            icon: const Icon(Icons.verified_rounded, size: 16),
            label: const Text('Submit Final Offer', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    ),
  );
}
