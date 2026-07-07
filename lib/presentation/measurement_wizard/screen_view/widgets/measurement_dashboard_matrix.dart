import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/presentation/measurement_wizard/model/measurement_matrix_config.dart';

/// High-speed single-page measurement grid for master tailors.
class MeasurementDashboardMatrix extends StatefulWidget {
  const MeasurementDashboardMatrix({
    super.key,
    required this.valueControllers,
    required this.focusNodes,
    required this.notesController,
    required this.notesFocusNode,
  });

  final Map<String, TextEditingController> valueControllers;
  final List<FocusNode> focusNodes;
  final TextEditingController notesController;
  final FocusNode notesFocusNode;

  static const _cellFontSize = 15.0;
  static const _cellWeight = FontWeight.w800;

  @override
  State<MeasurementDashboardMatrix> createState() =>
      _MeasurementDashboardMatrixState();
}

class _MeasurementDashboardMatrixState extends State<MeasurementDashboardMatrix> {
  static const _metricStyle = TextStyle(
    fontSize: MeasurementDashboardMatrix._cellFontSize,
    fontWeight: MeasurementDashboardMatrix._cellWeight,
    color: AppColors.textPrimary,
    height: 1.1,
  );

  late final List<MeasurementMatrixField> _orderedFields;

  @override
  void initState() {
    super.initState();
    _orderedFields = allMeasurementMatrixFields;
  }

  int _focusIndexForKey(String key) {
    return _orderedFields.indexWhere((f) => f.key == key);
  }

  void _focusNextFrom(int index) {
    if (index + 1 < widget.focusNodes.length) {
      widget.focusNodes[index + 1].requestFocus();
    } else {
      widget.notesFocusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 520 ? 3 : 2;

        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final category in measurementMatrixCategories) ...[
                _CategoryHeader(
                  titleUrdu: category.titleUrdu,
                  titleRoman: category.titleRoman,
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    mainAxisExtent: 52,
                  ),
                  itemCount: category.fields.length,
                  itemBuilder: (context, index) {
                    final field = category.fields[index];
                    final focusIndex = _focusIndexForKey(field.key);
                    return _MeasurementGridCell(
                      field: field,
                      controller: widget.valueControllers[field.key]!,
                      focusNode: widget.focusNodes[focusIndex],
                      isLastMetric: focusIndex == widget.focusNodes.length - 1,
                      onNext: () => _focusNextFrom(focusIndex),
                      onDone: () => widget.notesFocusNode.requestFocus(),
                    );
                  },
                ),
                const SizedBox(height: 16),
              ],
              _CategoryHeader(
                titleUrdu: 'تفصیل',
                titleRoman: 'Tafseel / Notes',
              ),
              const SizedBox(height: 10),
              _TafseelField(
                controller: widget.notesController,
                focusNode: widget.notesFocusNode,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CategoryHeader extends StatelessWidget {
  const _CategoryHeader({
    required this.titleUrdu,
    required this.titleRoman,
  });

  final String titleUrdu;
  final String titleRoman;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.accentGold,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titleUrdu,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                ),
                Text(
                  titleRoman,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MeasurementGridCell extends StatelessWidget {
  const _MeasurementGridCell({
    required this.field,
    required this.controller,
    required this.focusNode,
    required this.isLastMetric,
    required this.onNext,
    required this.onDone,
  });

  final MeasurementMatrixField field;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isLastMetric;
  final VoidCallback onNext;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: AppColors.cardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 11,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  field.labelRoman,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _MeasurementDashboardMatrixState._metricStyle,
                ),
                Text(
                  field.labelUrdu,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.rtl,
                  style: _MeasurementDashboardMatrixState._metricStyle.copyWith(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            flex: 9,
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction:
                  isLastMetric ? TextInputAction.done : TextInputAction.next,
              textAlign: TextAlign.center,
              style: _MeasurementDashboardMatrixState._metricStyle,
              decoration: InputDecoration(
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide:
                      const BorderSide(color: AppColors.primary, width: 1.5),
                ),
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
              ],
              onSubmitted: (_) => isLastMetric ? onDone() : onNext(),
            ),
          ),
        ],
      ),
    );
  }
}

class _TafseelField extends StatelessWidget {
  const _TafseelField({
    required this.controller,
    required this.focusNode,
  });

  final TextEditingController controller;
  final FocusNode focusNode;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: AppColors.cardShadow,
      ),
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.right,
        minLines: 3,
        maxLines: 5,
        keyboardType: TextInputType.multiline,
        textInputAction: TextInputAction.newline,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
          height: 1.45,
        ),
        decoration: InputDecoration(
          hintText: 'کالر + آگے سے گول + 1 انچ بین',
          hintTextDirection: TextDirection.rtl,
          hintStyle: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.textMuted.withValues(alpha: 0.85),
          ),
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}
