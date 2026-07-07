import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/l10n/app_strings.dart';

class StatusUpdateBottomSheet extends StatefulWidget {
  final String orderId;
  final String currentStatus;
  final Function(String, String) onStatusUpdate;

  const StatusUpdateBottomSheet({
    super.key,
    required this.orderId,
    required this.currentStatus,
    required this.onStatusUpdate,
  });

  @override
  State<StatusUpdateBottomSheet> createState() => _StatusUpdateBottomSheetState();
}

class _StatusUpdateBottomSheetState extends State<StatusUpdateBottomSheet> {
  late String _activeStatus;

  static const _statusKeys = [
    'Cutting',
    'Stitching',
    'Ready',
    'Delivered',
    'Overdue',
  ];

  @override
  void initState() {
    super.initState();
    _activeStatus = widget.currentStatus;
  }

  String _labelFor(String key) {
    switch (key.toLowerCase()) {
      case 'cutting':
        return S.statusCutting.tr;
      case 'stitching':
        return S.statusStitching.tr;
      case 'ready':
        return S.statusReady.tr;
      case 'delivered':
        return S.statusDelivered.tr;
      case 'overdue':
        return S.statusOverdue.tr;
      default:
        return key;
    }
  }

  Color _colorFor(String key) {
    switch (key.toLowerCase()) {
      case 'cutting':
        return AppColors.statusCutting;
      case 'stitching':
        return AppColors.statusStitching;
      case 'ready':
        return AppColors.statusReady;
      case 'delivered':
        return Colors.grey;
      case 'overdue':
        return AppColors.statusOverdue;
      default:
        return AppColors.textSecondary;
    }
  }

  IconData _iconFor(String key) {
    switch (key.toLowerCase()) {
      case 'cutting':
        return Icons.content_cut;
      case 'stitching':
        return Icons.design_services;
      case 'ready':
        return Icons.check_circle_outline;
      case 'delivered':
        return Icons.local_shipping;
      case 'overdue':
        return Icons.warning_amber_rounded;
      default:
        return Icons.circle_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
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
            Text(
              S.updateStatusTitle.tr,
              style: const TextStyle(
                color: AppColors.textMain,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ..._statusKeys.take(4).map((key) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildStatusButton(key),
                )),
            const Divider(color: AppColors.border, height: 32),
            _buildStatusButton('Overdue'),
            SizedBox(height: MediaQuery.of(context).padding.bottom + 12),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusButton(String statusKey) {
    final isSelected =
        _activeStatus.trim().toLowerCase() == statusKey.trim().toLowerCase();
    final color = _colorFor(statusKey);
    final label = _labelFor(statusKey);

    return InkWell(
      onTap: () {
        if (!isSelected) {
          setState(() => _activeStatus = statusKey);
          widget.onStatusUpdate(widget.orderId, statusKey);
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: isSelected ? color : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ]
              : null,
        ),
        child: Row(
          children: [
            Icon(
              _iconFor(statusKey),
              color: isSelected ? Colors.black : AppColors.textMuted,
              size: 24,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.black : AppColors.textMain,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: Colors.black, size: 24),
          ],
        ),
      ),
    );
  }
}
