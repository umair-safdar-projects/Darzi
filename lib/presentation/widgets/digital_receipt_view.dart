import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/core/utils/app_notifier.dart';
import 'package:darzis/data/models/order_model.dart';
import 'package:darzis/data/providers/local_storage_service.dart';
import 'package:darzis/data/models/measurement_model.dart';
import 'package:collection/collection.dart';

class DigitalReceiptView extends StatefulWidget {
  final OrderModel order;
  const DigitalReceiptView({super.key, required this.order});

  @override
  State<DigitalReceiptView> createState() => _DigitalReceiptViewState();
}

class _DigitalReceiptViewState extends State<DigitalReceiptView> {
  final _screenshotController = ScreenshotController();
  bool _isSharing = false;

  Future<void> _shareReceipt() async {
    setState(() => _isSharing = true);
    HapticFeedback.lightImpact();
    try {
      final image = await _screenshotController.capture(pixelRatio: 2.5);
      if (image == null) return;

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/receipt_${widget.order.orderNumber}.png');
      await file.writeAsBytes(image);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Receipt for ${widget.order.orderNumber}',
        ),
      );
    } catch (e) {
      AppNotifier.error('Error', 'Receipt share karne mein masla hua.');
    } finally {
      setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final storage = Get.find<LocalStorageService>();
    final customer = storage.customersBox.values.firstWhereOrNull((c) => c.id == widget.order.customerId);
    final measurement = storage.measurementsBox.values
        .where((m) => m.customerId == widget.order.customerId)
        .cast<MeasurementModel?>()
        .firstWhere((_) => true, orElse: () => null);
    final shopName = storage.shopSettings.shopName;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Digital Receipt'),
        centerTitle: true,
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.textMuted),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // The receipt widget — captured by screenshot
            Screenshot(
              controller: _screenshotController,
              child: _buildReceiptWidget(shopName, customer, measurement),
            ),
            const SizedBox(height: 24),
            // Share button
            ElevatedButton.icon(
              onPressed: _isSharing ? null : _shareReceipt,
              icon: _isSharing
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                  : const Icon(Icons.share, color: Colors.black),
              label: Text(
                _isSharing ? 'Tayyar ho raha hai...' : 'RECEIPT SHARE KAREIN 📄',
                style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w800, letterSpacing: 0.5),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentGold,
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReceiptWidget(String shopName, customer, MeasurementModel? measurement) {
    final order = widget.order;
    final balance = order.balanceDue;
    final dateStr = DateFormat('dd MMM yyyy').format(order.bookingDate);
    final deliveryStr = order.deliveryDate != null
        ? DateFormat('dd MMM yyyy').format(order.deliveryDate!)
        : 'Not set';

    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Shop header
          Center(
            child: Column(
              children: [
                Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.accentGold.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.accentGold, width: 1.5),
                  ),
                  child: const Center(child: Text('✂️', style: TextStyle(fontSize: 24))),
                ),
                const SizedBox(height: 10),
                Text(shopName, style: const TextStyle(color: AppColors.accentGold, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                const Text('OFFICIAL RECEIPT', style: TextStyle(color: AppColors.textMuted, fontSize: 10, letterSpacing: 2.5)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _divider(),
          const SizedBox(height: 16),
          // Order info
          _receiptRow('Order No:', order.orderNumber, bold: true),
          const SizedBox(height: 6),
          _receiptRow('Suit Type:', order.suitType ?? 'Shalwar Kameez'),
          const SizedBox(height: 6),
          _receiptRow('Booking Date:', dateStr),
          const SizedBox(height: 6),
          _receiptRow('Delivery Date:', deliveryStr, highlight: true),
          const SizedBox(height: 16),
          _divider(),
          const SizedBox(height: 16),
          // Customer
          _sectionLabel('CUSTOMER'),
          const SizedBox(height: 8),
          _receiptRow('Name:', customer?.name ?? '-'),
          const SizedBox(height: 6),
          _receiptRow('Phone:', customer?.phone?.isNotEmpty == true ? customer!.phone : '-'),
          if (measurement != null) ...[
            const SizedBox(height: 16),
            _divider(),
            const SizedBox(height: 16),
            _sectionLabel('MEASUREMENTS (INCHES)'),
            const SizedBox(height: 10),
            _measurementGrid(measurement),
          ],
          const SizedBox(height: 16),
          _divider(),
          const SizedBox(height: 16),
          // Financial summary
          _sectionLabel('PAYMENT SUMMARY'),
          const SizedBox(height: 10),
          _receiptRow('Kul Rakam:', 'Rs. ${order.totalAmount.toStringAsFixed(0)}'),
          const SizedBox(height: 6),
          _receiptRow('Advance Dia:', 'Rs. ${order.advancePaid.toStringAsFixed(0)}', valueColor: AppColors.statusReady),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: balance > 0
                  ? AppColors.accentGold.withValues(alpha: 0.1)
                  : AppColors.statusReady.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: balance > 0 ? AppColors.accentGold.withValues(alpha: 0.5) : AppColors.statusReady.withValues(alpha: 0.5)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('BAKI RAKAM:', style: const TextStyle(color: AppColors.textMuted, fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                Text(
                  balance > 0 ? 'Rs. ${balance.toStringAsFixed(0)}' : 'SAAF ✅',
                  style: TextStyle(
                    color: balance > 0 ? AppColors.accentGold : AppColors.statusReady,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _divider(),
          const SizedBox(height: 16),
          // Footer
          const Center(
            child: Column(
              children: [
                Text('Shukriya! JazakAllah Khair 🙏', style: TextStyle(color: AppColors.accentGold, fontSize: 14, fontWeight: FontWeight.w700)),
                SizedBox(height: 4),
                Text('Aapka suit amanat hai hamare paas.', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _divider() => Container(height: 1, color: AppColors.border);

  Widget _sectionLabel(String text) => Text(text,
      style: const TextStyle(color: AppColors.textMuted, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.5));

  Widget _receiptRow(String label, String value, {bool bold = false, bool highlight = false, Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? (highlight ? AppColors.accentGold : AppColors.textMain),
            fontSize: 13,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _measurementGrid(MeasurementModel m) {
    final items = m.displayFields.entries
        .where((e) => e.value.isNotEmpty)
        .toList();
    if (items.isEmpty) {
      return const Text('No measurements recorded.', style: TextStyle(color: AppColors.textMuted, fontSize: 12));
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((item) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
          boxShadow: AppColors.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.key, style: const TextStyle(color: AppColors.textMuted, fontSize: 9)),
            Text(item.value, style: const TextStyle(color: AppColors.textMain, fontSize: 14, fontWeight: FontWeight.w700)),
          ],
        ),
      )).toList(),
    );
  }
}
