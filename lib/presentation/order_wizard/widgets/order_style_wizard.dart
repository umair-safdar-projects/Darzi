import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/data/models/order_model.dart';
import 'package:darzis/presentation/order_wizard/model/order_style_config.dart';
import 'package:darzis/presentation/widgets/bento_tile.dart';

/// Mutable styling state for the Create Order workflow.
class OrderStyleState {
  OrderStyleState({
    this.suitType = 'Shalwar Kameez',
    this.shirtStyle = 'Plain',
    this.waistcoatToggle = false,
    this.pocketDetail,
    this.buttonCount = 0,
    this.cuffDesign,
    this.pocketDesign,
    this.pocketDetailController,
    this.pocketDesignController,
  });

  String suitType;
  String shirtStyle;
  bool waistcoatToggle;
  String? pocketDetail;
  int buttonCount;
  String? cuffDesign;
  String? pocketDesign;
  final TextEditingController? pocketDetailController;
  final TextEditingController? pocketDesignController;

  factory OrderStyleState.withControllers() {
    return OrderStyleState(
      pocketDetailController: TextEditingController(),
      pocketDesignController: TextEditingController(),
    );
  }

  void applyFromOrder({
    String? suitType,
    String? shirtStyle,
    bool? waistcoatToggle,
    String? pocketDetail,
    int? buttonCount,
    String? cuffDesign,
    String? pocketDesign,
  }) {
    if (suitType != null && suitType.isNotEmpty) this.suitType = suitType;
    if (shirtStyle != null && shirtStyle.isNotEmpty) this.shirtStyle = shirtStyle;
    if (waistcoatToggle != null) this.waistcoatToggle = waistcoatToggle;
    if (pocketDetail != null) {
      this.pocketDetail = pocketDetail;
      pocketDetailController?.text = pocketDetail;
    }
    if (buttonCount != null) this.buttonCount = buttonCount;
    if (cuffDesign != null) this.cuffDesign = cuffDesign;
    if (pocketDesign != null) {
      this.pocketDesign = pocketDesign;
      pocketDesignController?.text = pocketDesign;
    }
  }

  void disposeControllers() {
    pocketDetailController?.dispose();
    pocketDesignController?.dispose();
  }

  void applyToOrder(OrderModel order) {
    order.suitType = suitType;
    order.shirtStyle = shirtStyle;
    order.waistcoatToggle = waistcoatToggle;
    order.pocketDetail = pocketDetailController?.text.trim().isNotEmpty == true
        ? pocketDetailController!.text.trim()
        : pocketDetail;
    order.buttonCount = buttonCount > 0 ? buttonCount : null;
    order.cuffDesign = cuffDesign;
    order.pocketDesign = pocketDesignController?.text.trim().isNotEmpty == true
        ? pocketDesignController!.text.trim()
        : pocketDesign;
  }
}

/// Bento Box order styling wizard for the Create Order flow.
class OrderStyleWizard extends StatefulWidget {
  const OrderStyleWizard({
    super.key,
    required this.state,
    this.onSuitTypeChanged,
  });

  final OrderStyleState state;
  final ValueChanged<String>? onSuitTypeChanged;

  @override
  State<OrderStyleWizard> createState() => _OrderStyleWizardState();
}

class _OrderStyleWizardState extends State<OrderStyleWizard> {
  OrderStyleState get s => widget.state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildTopStyleBento(),
        const SizedBox(height: AppColors.bentoGap),
        _buildCenterStructureBento(),
        const SizedBox(height: AppColors.bentoGap),
        _buildWorkshopSpecBento(),
      ],
    );
  }

  Widget _buildTopStyleBento() {
    return BentoTile(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BentoSectionLabel('Suit & Shirt Style', fontSize: 10),
          const SizedBox(height: 12),
          const Text(
            'Suit Type / سوٹ',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 10),
          _chipRow(
            options: orderSuitTypeOptions,
            selected: s.suitType,
            accent: AppColors.primary,
            onSelected: (v) {
              setState(() => s.suitType = v);
              widget.onSuitTypeChanged?.call(v);
            },
          ),
          const SizedBox(height: 18),
          const Text(
            'Shirt Style / قمیض',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 10),
          _chipRow(
            options: orderShirtStyleOptions,
            selected: s.shirtStyle,
            accent: AppColors.accentCoral,
            onSelected: (v) => setState(() => s.shirtStyle = v),
          ),
        ],
      ),
    );
  }

  Widget _buildCenterStructureBento() {
    return BentoTile(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BentoSectionLabel('Structure & Details', fontSize: 10),
          const SizedBox(height: 12),
          _waistcoatRow(),
          const SizedBox(height: 16),
          const Text(
            'Button Count / بٹن',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 10),
          _buttonCounter(),
          const SizedBox(height: 16),
          const Text(
            'Cuff Design / کف',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 10),
          _chipRow(
            options: orderCuffDesignOptions,
            selected: s.cuffDesign,
            accent: AppColors.primary,
            onSelected: (v) => setState(() => s.cuffDesign = v),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkshopSpecBento() {
    return BentoTile(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BentoSectionLabel('Workshop Specification', fontSize: 10),
          const SizedBox(height: 12),
          const Text(
            'Pocket Detail / پاکٹ',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 10),
          _chipRow(
            options: orderPocketDetailOptions,
            selected: s.pocketDetail,
            accent: AppColors.accentCoral,
            onSelected: (v) {
              setState(() {
                s.pocketDetail = v;
                s.pocketDetailController?.text = v;
              });
            },
          ),
          const SizedBox(height: 14),
          if (s.pocketDetailController != null)
            TextField(
              controller: s.pocketDetailController,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: 'Extra pocket notes…',
                filled: true,
                fillColor: AppColors.surfaceSoft,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          const SizedBox(height: 16),
          const Text(
            'Pocket Design / ڈیزائن',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 10),
          _chipRow(
            options: orderPocketDesignOptions,
            selected: s.pocketDesign,
            accent: AppColors.primaryDark,
            onSelected: (v) {
              setState(() {
                s.pocketDesign = v;
                s.pocketDesignController?.text = v;
              });
            },
          ),
          const SizedBox(height: 14),
          if (s.pocketDesignController != null)
            TextField(
              controller: s.pocketDesignController,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: 'Pocket design specification…',
                filled: true,
                fillColor: AppColors.surfaceSoft,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _waistcoatRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: s.waistcoatToggle ? AppColors.primary : AppColors.border,
          width: s.waistcoatToggle ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Waistcoat (3-Piece)',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                Text(
                  'واسکٹ',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: s.waistcoatToggle,
            activeTrackColor: AppColors.primary.withValues(alpha: 0.45),
            activeThumbColor: AppColors.primary,
            onChanged: (v) {
              HapticFeedback.selectionClick();
              setState(() => s.waistcoatToggle = v);
            },
          ),
        ],
      ),
    );
  }

  Widget _buttonCounter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _counterBtn(Icons.remove_rounded, s.buttonCount > 0, () {
            HapticFeedback.selectionClick();
            setState(() => s.buttonCount = (s.buttonCount - 1).clamp(0, 24));
          }),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              '${s.buttonCount}',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          _counterBtn(Icons.add_rounded, s.buttonCount < 24, () {
            HapticFeedback.selectionClick();
            setState(() => s.buttonCount = (s.buttonCount + 1).clamp(0, 24));
          }),
        ],
      ),
    );
  }

  Widget _counterBtn(IconData icon, bool enabled, VoidCallback onTap) {
    return Material(
      color: enabled ? AppColors.primary : AppColors.border,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, color: Colors.white),
        ),
      ),
    );
  }

  Widget _chipRow({
    required List<String> options,
    required String? selected,
    required Color accent,
    required ValueChanged<String> onSelected,
  }) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((option) {
        final isSelected = selected == option;
        return GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            onSelected(option);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: isSelected
                  ? LinearGradient(colors: [accent, accent.withValues(alpha: 0.85)])
                  : null,
              color: isSelected ? null : AppColors.surfaceSoft,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? accent : AppColors.border,
                width: isSelected ? 0 : 1,
              ),
            ),
            child: Text(
              option,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.textSecondary,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
