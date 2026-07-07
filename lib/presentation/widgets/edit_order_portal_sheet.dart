import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:intl/intl.dart';

class EditOrderPortalSheet extends StatefulWidget {
  final String orderId;
  final double currentTotal;
  final double currentAdvance;
  final DateTime? currentDeliveryDate;
  final Function(String, double, double, DateTime?) onSave;

  const EditOrderPortalSheet({
    super.key,
    required this.orderId,
    required this.currentTotal,
    required this.currentAdvance,
    this.currentDeliveryDate,
    required this.onSave,
  });

  @override
  State<EditOrderPortalSheet> createState() => _EditOrderPortalSheetState();
}

class _EditOrderPortalSheetState extends State<EditOrderPortalSheet> {
  late TextEditingController totalController;
  late TextEditingController advanceController;
  DateTime? deliveryDate;

  @override
  void initState() {
    super.initState();
    totalController = TextEditingController(text: widget.currentTotal.toStringAsFixed(0));
    advanceController = TextEditingController(text: widget.currentAdvance.toStringAsFixed(0));
    deliveryDate = widget.currentDeliveryDate;
  }

  @override
  void dispose() {
    totalController.dispose();
    advanceController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: deliveryDate ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.accentGold,
              onPrimary: Colors.black,
              surface: AppColors.surface,
              onSurface: AppColors.textMain,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        deliveryDate = picked;
      });
    }
  }

  void _save() {
    final total = double.tryParse(totalController.text) ?? widget.currentTotal;
    final advance = double.tryParse(advanceController.text) ?? widget.currentAdvance;
    
    widget.onSave(widget.orderId, total, advance, deliveryDate);
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Edit Order Details',
            style: TextStyle(
              color: AppColors.textMain,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          
          _buildLabel('Total Suit Price (Rs)'),
          const SizedBox(height: 8),
          TextField(
            controller: totalController,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: AppColors.textMain, fontSize: 18),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.money, color: AppColors.textMuted),
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          _buildLabel('Advance Paid (Rs)'),
          const SizedBox(height: 8),
          TextField(
            controller: advanceController,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: AppColors.textMain, fontSize: 18),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.account_balance_wallet, color: AppColors.textMuted),
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          _buildLabel('Delivery Deadline'),
          const SizedBox(height: 8),
          InkWell(
            onTap: _pickDate,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, color: AppColors.textMuted),
                  const SizedBox(width: 12),
                  Text(
                    deliveryDate == null 
                        ? 'Select a date' 
                        : DateFormat('MMM dd, yyyy').format(deliveryDate!),
                    style: const TextStyle(color: AppColors.textMain, fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          
          ElevatedButton(
            onPressed: _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentGold,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('SAVE DETAILS', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        color: AppColors.textMuted,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
    );
  }
}
