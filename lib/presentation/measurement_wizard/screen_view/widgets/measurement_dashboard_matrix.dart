import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/presentation/measurement_wizard/model/measurement_matrix_config.dart';
import 'package:darzis/presentation/widgets/bento_tile.dart';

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
  late final Map<String, bool> _categoryExpanded;

  @override
  void initState() {
    super.initState();
    _orderedFields = allMeasurementMatrixFields;
    _categoryExpanded = {
      for (final category in measurementMatrixCategories)
        category.id: _isCategoryInitiallyExpanded(category),
    };
  }

  bool _isCategoryInitiallyExpanded(MeasurementMatrixCategory category) {
    if (!category.collapsible) return true;
    final hasSavedValue = category.fields.any(
      (field) => widget.valueControllers[field.key]?.text.trim().isNotEmpty ?? false,
    );
    return category.initiallyExpanded || hasSavedValue;
  }

  int? _focusIndexForKey(String key) {
    final index = _orderedFields.indexWhere((f) => f.key == key);
    if (index < 0) return null;
    return index;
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
                _CategoryBentoSection(
                  titleUrdu: category.titleUrdu,
                  titleRoman: category.titleRoman,
                  collapsible: category.collapsible,
                  isExpanded: _categoryExpanded[category.id] ?? true,
                  onToggle: category.collapsible
                      ? () => setState(() {
                            _categoryExpanded[category.id] =
                                !(_categoryExpanded[category.id] ?? true);
                          })
                      : null,
                  child: (_categoryExpanded[category.id] ?? true)
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 12),
                            ..._buildCategoryFields(category, crossAxisCount),
                          ],
                        )
                      : null,
                ),
                const SizedBox(height: AppColors.bentoGap),
              ],
              BentoTile(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _CategoryHeader(
                      titleUrdu: 'تفصیل',
                      titleRoman: 'Tafseel / Notes',
                    ),
                    const SizedBox(height: 12),
                    _TafseelField(
                      controller: widget.notesController,
                      focusNode: widget.notesFocusNode,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildCategoryFields(
    MeasurementMatrixCategory category,
    int crossAxisCount,
  ) {
    final widgets = <Widget>[];
    final gridFields = <MeasurementMatrixField>[];

    void flushGrid() {
      if (gridFields.isEmpty) return;
      final batch = List<MeasurementMatrixField>.from(gridFields);
      gridFields.clear();
      widgets.add(
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: AppColors.bentoGap,
            crossAxisSpacing: AppColors.bentoGap,
            mainAxisExtent: 56,
          ),
          itemCount: batch.length,
          itemBuilder: (context, index) {
            final field = batch[index];
            return _buildFieldCell(field);
          },
        ),
      );
    }

    for (final field in category.fields) {
      if (field.fullWidth) {
        flushGrid();
        widgets.add(_buildFieldCell(field, fullWidth: true));
        widgets.add(const SizedBox(height: AppColors.bentoGap));
      } else {
        gridFields.add(field);
      }
    }
    flushGrid();
    return widgets;
  }

  Widget _buildFieldCell(MeasurementMatrixField field, {bool fullWidth = false}) {
    final focusIndex = _focusIndexForKey(field.key);
    return _MeasurementFieldCell(
      field: field,
      controller: widget.valueControllers[field.key]!,
      focusNode: focusIndex != null ? widget.focusNodes[focusIndex] : null,
      isLastMetric: focusIndex == widget.focusNodes.length - 1,
      fullWidth: fullWidth,
      onNext: focusIndex != null ? () => _focusNextFrom(focusIndex) : null,
      onDone: () => widget.notesFocusNode.requestFocus(),
      onChanged: () => setState(() {}),
    );
  }
}

class _CategoryBentoSection extends StatelessWidget {
  const _CategoryBentoSection({
    required this.titleUrdu,
    required this.titleRoman,
    required this.collapsible,
    required this.isExpanded,
    this.onToggle,
    this.child,
  });

  final String titleUrdu;
  final String titleRoman;
  final bool collapsible;
  final bool isExpanded;
  final VoidCallback? onToggle;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return BentoTile(
      onTap: collapsible ? onToggle : null,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CategoryHeader(
            titleUrdu: titleUrdu,
            titleRoman: titleRoman,
            collapsible: collapsible,
            isExpanded: isExpanded,
          ),
          if (child != null) child!,
        ],
      ),
    );
  }
}

class _CategoryHeader extends StatelessWidget {
  const _CategoryHeader({
    required this.titleUrdu,
    required this.titleRoman,
    this.collapsible = false,
    this.isExpanded = true,
  });

  final String titleUrdu;
  final String titleRoman;
  final bool collapsible;
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.accentGold,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titleUrdu,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  height: 1.2,
                ),
              ),
              Text(
                titleRoman,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
        if (collapsible)
          Icon(
            isExpanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
            color: AppColors.textSecondary,
            size: 24,
          ),
      ],
    );
  }
}

class _MeasurementFieldCell extends StatelessWidget {
  const _MeasurementFieldCell({
    required this.field,
    required this.controller,
    required this.onDone,
    required this.onChanged,
    this.focusNode,
    this.isLastMetric = false,
    this.fullWidth = false,
    this.onNext,
  });

  final MeasurementMatrixField field;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final bool isLastMetric;
  final bool fullWidth;
  final VoidCallback? onNext;
  final VoidCallback onDone;
  final VoidCallback onChanged;

  InputDecoration _inputDecoration({String? hint}) {
    return InputDecoration(
      isDense: true,
      hintText: hint,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      filled: true,
      fillColor: AppColors.surfaceSoft,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: fullWidth ? 12 : 8,
        vertical: fullWidth ? 10 : 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: field.kind == MeasurementFieldKind.toggle
          ? _buildToggleRow()
          : fullWidth
              ? _buildFullWidthField()
              : _buildCompactField(),
    );
  }

  Widget _buildLabelColumn({bool compact = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          field.labelRoman,
          maxLines: compact ? 1 : 2,
          overflow: TextOverflow.ellipsis,
          style: _MeasurementDashboardMatrixState._metricStyle.copyWith(
            fontSize: compact ? 13 : 14,
          ),
        ),
        Text(
          field.labelUrdu,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textDirection: TextDirection.rtl,
          style: _MeasurementDashboardMatrixState._metricStyle.copyWith(
            fontSize: compact ? 11 : 12,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildToggleRow() {
    final isOn = isToggleFieldValueTrue(controller.text);
    return Row(
      children: [
        Expanded(child: _buildLabelColumn()),
        Switch.adaptive(
          value: isOn,
          activeTrackColor: AppColors.primary.withValues(alpha: 0.45),
          activeThumbColor: AppColors.primary,
          onChanged: (value) {
            controller.text = value ? toggleYesValue : '';
            onChanged();
          },
        ),
      ],
    );
  }

  Widget _buildFullWidthField() {
    if (field.kind == MeasurementFieldKind.select) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildLabelColumn(),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: controller.text.isEmpty ? null : controller.text,
            decoration: _inputDecoration(hint: 'Select…'),
            isExpanded: true,
            dropdownColor: AppColors.surface,
            style: _MeasurementDashboardMatrixState._metricStyle,
            items: field.options
                .map(
                  (option) => DropdownMenuItem(
                    value: option,
                    child: Text(option),
                  ),
                )
                .toList(),
            onChanged: (value) {
              controller.text = value ?? '';
              onChanged();
            },
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildLabelColumn(),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: field.kind == MeasurementFieldKind.numeric
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          textInputAction: TextInputAction.next,
          style: _MeasurementDashboardMatrixState._metricStyle,
          decoration: _inputDecoration(),
          inputFormatters: field.kind == MeasurementFieldKind.numeric
              ? [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))]
              : null,
          onChanged: (_) => onChanged(),
          onSubmitted: (_) {
            if (onNext != null) {
              onNext!();
            } else {
              onDone();
            }
          },
        ),
      ],
    );
  }

  Widget _buildCompactField() {
    if (field.kind == MeasurementFieldKind.select) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildLabelColumn(compact: true),
          const SizedBox(height: 4),
          DropdownButtonFormField<String>(
            value: controller.text.isEmpty ? null : controller.text,
            decoration: _inputDecoration(),
            isExpanded: true,
            dropdownColor: AppColors.surface,
            style: _MeasurementDashboardMatrixState._metricStyle.copyWith(fontSize: 12),
            items: field.options
                .map(
                  (option) => DropdownMenuItem(
                    value: option,
                    child: Text(option, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: (value) {
              controller.text = value ?? '';
              onChanged();
            },
          ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(flex: 11, child: _buildLabelColumn(compact: true)),
        const SizedBox(width: 4),
        Expanded(
          flex: 9,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            keyboardType: field.kind == MeasurementFieldKind.numeric
                ? const TextInputType.numberWithOptions(decimal: true)
                : TextInputType.text,
            textInputAction:
                isLastMetric ? TextInputAction.done : TextInputAction.next,
            textAlign: TextAlign.center,
            style: _MeasurementDashboardMatrixState._metricStyle,
            decoration: _inputDecoration(),
            inputFormatters: field.kind == MeasurementFieldKind.numeric
                ? [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))]
                : null,
            onSubmitted: (_) {
              if (isLastMetric) {
                onDone();
              } else {
                onNext?.call();
              }
            },
          ),
        ),
      ],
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
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1),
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
            fontWeight: FontWeight.w600,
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
