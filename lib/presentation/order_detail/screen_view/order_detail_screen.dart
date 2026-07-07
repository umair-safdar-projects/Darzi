import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/presentation/widgets/edit_order_portal_sheet.dart';
import 'package:darzis/presentation/widgets/whatsapp_template_sheet.dart';
import 'package:darzis/presentation/widgets/worker_share_card.dart';
import '../controller/order_detail_controller.dart';
import 'package:darzis/presentation/digital_register/controller/digital_register_controller.dart';
import 'package:darzis/l10n/app_strings.dart';
import 'package:darzis/presentation/widgets/measurements_display_grid.dart';

class OrderDetailScreen extends GetView<OrderDetailController> {
  const OrderDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textMain),
        title: GetBuilder<OrderDetailController>(
          builder: (ctrl) => Text(
            'Order #${ctrl.order.orderNumber}',
            style: const TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
        actions: [
          GetBuilder<OrderDetailController>(
            builder: (ctrl) => IconButton(
              icon: const Icon(Icons.message, color: AppColors.whatsApp),
              onPressed: () {
                Get.bottomSheet(
                  WhatsAppTemplateSheet(order: ctrl.order),
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                );
              },
              tooltip: 'Send WhatsApp',
            ),
          ),
          GetBuilder<OrderDetailController>(
            builder: (ctrl) => IconButton(
              icon: const Icon(Icons.edit_note, color: AppColors.accentGold),
              onPressed: () {
                _openEditFinancials(ctrl);
              },
              tooltip: 'Edit Financials',
            ),
          ),
          GetBuilder<OrderDetailController>(
            builder: (ctrl) => IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _confirmDelete(context, ctrl),
              tooltip: 'Delete Order',
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildCustomerHeader(),
            const SizedBox(height: 24),
            GetBuilder<OrderDetailController>(builder: (_) => _buildPaymentCard()),
            const SizedBox(height: 24),
            _buildMeasurementsCard(),
            const SizedBox(height: 16),
            Obx(
              () => WorkerShareCard(
                order: controller.order,
                customer: controller.customer.value,
                measurement: controller.measurements.value,
              ),
            ),
            const SizedBox(height: 24),
            _buildInstructionsSection(),
            const SizedBox(height: 24),
            _buildPhotosSection(context),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  void _openEditFinancials(OrderDetailController ctrl) {
    Get.bottomSheet(
      EditOrderPortalSheet(
        orderId: ctrl.order.id,
        currentTotal: ctrl.order.totalAmount,
        currentAdvance: ctrl.order.advancePaid,
        currentDeliveryDate: ctrl.order.deliveryDate,
        onSave: (id, total, advance, date) {
          final registerCtrl = Get.find<DigitalRegisterController>();
          registerCtrl.updateOrderDetails(
            orderId: id,
            totalAmount: total,
            advancePaid: advance,
            deliveryDate: date,
          );
          ctrl.order.totalAmount = total;
          ctrl.order.advancePaid = advance;
          ctrl.order.deliveryDate = date;
          ctrl.refreshOrder();
        },
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildCustomerHeader() {
    return Obx(() {
      final customer = controller.customer.value;
      if (customer == null) return const SizedBox.shrink();

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: AppColors.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              customer.name,
              style: const TextStyle(color: AppColors.textMain, fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.phone, size: 16, color: AppColors.textMuted),
                const SizedBox(width: 8),
                Text(
                  customer.phone,
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 16),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildPaymentCard() {
    final order = controller.order;
    final balance = order.balanceDue;
    final isPaid = balance <= 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            S.collectPaymentTitle.tr.toUpperCase(),
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(S.basePriceLabel.tr, style: const TextStyle(color: AppColors.textMuted)),
              Text(
                'Rs. ${order.totalAmount.toStringAsFixed(0)}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(S.advancePaidLabel.tr, style: const TextStyle(color: AppColors.textMuted)),
              Text(
                'Rs. ${order.advancePaid.toStringAsFixed(0)}',
                style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: AppColors.border),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                S.balanceDue.tr,
                style: const TextStyle(
                  color: AppColors.textMain,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              Text(
                isPaid ? S.paymentSettled.tr : 'Rs. ${balance.toStringAsFixed(0)}',
                style: TextStyle(
                  color: isPaid ? AppColors.success : AppColors.danger,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          if (!isPaid) ...[
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                Get.find<DigitalRegisterController>().showCollectPaymentSheet(
                  order,
                  onPaid: () {
                    controller.refreshOrder();
                  },
                );
              },
              icon: const Icon(Icons.payments_outlined, color: Colors.white),
              label: Text(S.markPaidBtn.tr, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMeasurementsCard() {
    return Obx(() {
      final m = controller.measurements.value;

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: AppColors.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              S.currentMeasurements.tr.toUpperCase(),
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 16),
            if (m == null)
              Text(
                S.noMeasurementsRecorded.tr,
                style: const TextStyle(color: AppColors.textMuted),
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
              )
            else
              MeasurementsDisplayGrid(
                fields: m.displayFields,
                emptyMessage: S.noMeasurementsRecorded.tr,
              ),
          ],
        ),
      );
    });
  }

  Widget _buildInstructionsSection() {
    final textController = TextEditingController(text: controller.instructions.value);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'INSTRUCTIONS / NOTES',
          style: TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5),
        ),
        const SizedBox(height: 8),
        Focus(
          onFocusChange: (hasFocus) {
            if (!hasFocus) {
              controller.saveInstructions(textController.text);
            }
          },
          child: TextField(
            controller: textController,
            maxLines: 4,
            style: const TextStyle(color: AppColors.textMain, fontSize: 16),
            decoration: InputDecoration(
              hintText: 'Add special tailoring instructions here...',
              hintStyle: const TextStyle(color: AppColors.textMuted),
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.accentGold),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhotosSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'REFERENCE PHOTOS',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5),
            ),
            TextButton.icon(
              onPressed: () => _showPhotoPickerMenu(context),
              icon: const Icon(Icons.add_a_photo, size: 16, color: AppColors.accentGold),
              label: const Text('Add Photo', style: TextStyle(color: AppColors.accentGold)),
            )
          ],
        ),
        const SizedBox(height: 8),
        Obx(() {
          final photos = controller.photoPaths;
          if (photos.isEmpty) {
            return Container(
              height: 100,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border, style: BorderStyle.solid),
              ),
              child: const Center(
                child: Text('No photos added', style: TextStyle(color: AppColors.textMuted)),
              ),
            );
          }

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: photos.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (context, index) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(photos[index]),
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: () => controller.removePhoto(index),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, size: 14, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        }),
      ],
    );
  }

  void _showPhotoPickerMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: AppColors.textMain),
                title: const Text('Take a Photo', style: TextStyle(color: AppColors.textMain)),
                onTap: () {
                  Get.back();
                  controller.pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: AppColors.textMain),
                title: const Text('Choose from Gallery', style: TextStyle(color: AppColors.textMain)),
                onTap: () {
                  Get.back();
                  controller.pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, OrderDetailController ctrl) {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Delete Order', style: TextStyle(color: AppColors.textMain)),
        content: Text('Are you sure you want to delete order #${ctrl.order.orderNumber}?', style: const TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.primary)),
          ),
          TextButton(
            onPressed: () {
              Get.back(); // close dialog
              ctrl.deleteOrder();
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
