import 'package:flutter/material.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/presentation/measurement_wizard/model/measurement_matrix_config.dart';
import 'package:darzis/presentation/widgets/bento_tile.dart';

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
        if (numeric.isNotEmpty) _buildNumericBento(numeric),
        if (notes != null) ...[
          if (numeric.isNotEmpty) const SizedBox(height: AppColors.bentoGap),
          _buildNotesBlock(notes),
        ],
      ],
    );
  }

  Widget _buildNumericBento(Map<String, String> numeric) {
    final entries = numeric.entries.toList();
    final rows = <Widget>[];

    for (int rowIndex = 0; rowIndex < (entries.length / 3).ceil(); rowIndex++) {
      final start = rowIndex * 3;
      final rowEntries = entries.skip(start).take(3).toList();
      rows.add(
        Padding(
          padding: EdgeInsets.only(top: rowIndex == 0 ? 0 : AppColors.bentoGap),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < 3; i++) ...[
                if (i > 0) const SizedBox(width: AppColors.bentoGap),
                Expanded(
                  child: i < rowEntries.length
                      ? _MeasurementValueCell(
                          label: measurementDisplayLabelUrdu(rowEntries[i].key),
                          value: rowEntries[i].value,
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return Column(children: rows);
  }

  Widget _buildNotesBlock(String notes) {
    return BentoTile(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'تفصیل',
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            notes,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: AppColors.textPrimary,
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
    return BentoTile(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: AppColors.textPrimary,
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
