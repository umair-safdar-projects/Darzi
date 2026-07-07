import 'package:flutter/material.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/presentation/measurement_wizard/model/measurement_matrix_config.dart';

/// Shared 3-column measurement grid — same layout as customer profile, Urdu labels.
class MeasurementsDisplayGrid extends StatelessWidget {
  const MeasurementsDisplayGrid({
    super.key,
    required this.fields,
    this.emptyMessage,
  });

  final Map<String, String> fields;
  final String? emptyMessage;

  @override
  Widget build(BuildContext context) {
    final numeric = measurementNumericFields(fields);
    final notes = measurementNotesValue(fields);

    if (numeric.isEmpty && notes == null) {
      return Text(
        emptyMessage ?? 'کوئی ناپ درج نہیں۔',
        style: const TextStyle(color: AppColors.textMuted),
        textDirection: TextDirection.rtl,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (numeric.isNotEmpty) _buildNumericGrid(numeric),
        if (notes != null) ...[
          if (numeric.isNotEmpty) const SizedBox(height: 20),
          _buildNotesBlock(notes),
        ],
      ],
    );
  }

  Widget _buildNumericGrid(Map<String, String> numeric) {
    final entries = numeric.entries.toList();
    return Column(
      children: List.generate((entries.length / 3).ceil(), (rowIndex) {
        final start = rowIndex * 3;
        final rowEntries = entries.skip(start).take(3).toList();
        return Padding(
          padding: EdgeInsets.only(top: rowIndex == 0 ? 0 : 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < 3; i++)
                Expanded(
                  child: i < rowEntries.length
                      ? _MeasurementValueCell(
                          label: measurementDisplayLabelUrdu(rowEntries[i].key),
                          value: rowEntries[i].value,
                        )
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildNotesBlock(String notes) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'تفصیل',
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            notes,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: AppColors.textMain,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _MeasurementValueCell extends StatelessWidget {
  const _MeasurementValueCell({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textMuted.withValues(alpha: 1),
              fontSize: 18,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: AppColors.textMain,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}
