import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/core/routes/app_routes.dart';
import 'package:darzis/l10n/app_strings.dart';
import 'package:darzis/presentation/widgets/bento_tile.dart';
import '../controller/delivery_calendar_controller.dart';

class DeliveryCalendarScreen extends GetView<DeliveryCalendarController> {
  const DeliveryCalendarScreen({super.key});

  static const _monthNames = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  static const _weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(S.calendarTitle.tr, style: const TextStyle(fontWeight: FontWeight.w800)),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: BentoTile(
              padding: EdgeInsets.zero,
              onTap: () {
                controller.focusedMonth.value = DateTime.now();
                controller.selectDay(DateTime.now());
              },
              child: const SizedBox(
                width: 44,
                height: 44,
                child: Icon(Icons.today_rounded, color: AppColors.primary),
              ),
            ),
          ),
        ],
      ),
      body: Obx(() {
        final orders = controller.selectedDayOrders;
        final day = controller.selectedDay.value;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildStatsBentoRow(orders.length),
              const SizedBox(height: AppColors.bentoGap),
              _buildCalendarBento(),
              const SizedBox(height: AppColors.bentoGap),
              BentoSectionLabel(DateFormat('EEEE, MMMM d').format(day)),
              const SizedBox(height: 8),
              if (orders.isEmpty) _buildEmptyDayBento() else ..._buildOrderBentoGrid(orders),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildStatsBentoRow(int orderCount) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 2,
            child: BentoTile(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Deliveries Today', style: TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text(
                    '$orderCount',
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 32, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppColors.bentoGap),
          Expanded(
            child: BentoTile(
              padding: const EdgeInsets.all(16),
              gradient: AppColors.cobaltGradient,
              borderColor: AppColors.primary.withValues(alpha: 0.3),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.local_shipping_rounded, color: Colors.white, size: 28),
                  SizedBox(height: 8),
                  Text('Schedule', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarBento() {
    return Obx(() {
      final month = controller.focusedMonth.value;
      final firstDay = DateTime(month.year, month.month, 1);
      final startOffset = (firstDay.weekday - 1) % 7;
      final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
      final today = DateTime.now();

      return BentoTile(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                _navBtn(Icons.chevron_left_rounded, controller.previousMonth),
                Expanded(
                  child: Text(
                    '${_monthNames[month.month - 1]} ${month.year}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                ),
                _navBtn(Icons.chevron_right_rounded, controller.nextMonth),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: _weekDays
                  .map((d) => Expanded(
                        child: Center(
                          child: Text(d, style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w700)),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                childAspectRatio: 1,
              ),
              itemCount: startOffset + daysInMonth,
              itemBuilder: (context, index) {
                if (index < startOffset) return const SizedBox();
                final dayNum = index - startOffset + 1;
                final date = DateTime(month.year, month.month, dayNum);
                final isToday = _sameDay(date, today);
                final isSelected = _sameDay(date, controller.selectedDay.value);
                final hasOrders = controller.hasOrders(date);
                final count = controller.orderCount(date);
                final isPast = date.isBefore(DateTime(today.year, today.month, today.day));

                return GestureDetector(
                  onTap: () => controller.selectDay(date),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: isSelected ? AppColors.cobaltCoralGradient : null,
                      color: isSelected
                          ? null
                          : isToday
                              ? AppColors.primarySurface
                              : AppColors.surfaceSoft,
                      borderRadius: BorderRadius.circular(14),
                      border: isToday && !isSelected
                          ? Border.all(color: AppColors.primary.withValues(alpha: 0.4))
                          : null,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Text(
                          '$dayNum',
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : isPast
                                    ? AppColors.textMuted.withValues(alpha: 0.5)
                                    : AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: isToday || isSelected ? FontWeight.w800 : FontWeight.w500,
                          ),
                        ),
                        if (hasOrders)
                          Positioned(
                            bottom: 4,
                            child: _buildDot(count, isPast, isSelected),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      );
    });
  }

  Widget _navBtn(IconData icon, VoidCallback onTap) {
    return Material(
      color: AppColors.surfaceSoft,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: AppColors.primary),
        ),
      ),
    );
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Widget _buildDot(int count, bool isPast, bool isSelected) {
    final color = isSelected
        ? Colors.white
        : isPast
            ? AppColors.textMuted
            : count >= 3
                ? AppColors.accentCoral
                : count >= 2
                    ? AppColors.primary
                    : AppColors.statusReady;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        count.clamp(1, 3),
        (_) => Container(
          width: 4,
          height: 4,
          margin: const EdgeInsets.symmetric(horizontal: 1),
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ),
    );
  }

  Widget _buildEmptyDayBento() {
    return BentoTile(
      child: Column(
        children: [
          Icon(Icons.event_busy_rounded, size: 48, color: AppColors.primary.withValues(alpha: 0.4)),
          const SizedBox(height: 12),
          const Text(
            'Is din koi delivery nahi',
            style: TextStyle(color: AppColors.textMuted, fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildOrderBentoGrid(List orders) {
    final widgets = <Widget>[];
    for (int i = 0; i < orders.length; i++) {
      if (i % 3 == 0) {
        widgets.add(_OrderBentoTile(order: orders[i], wide: true));
      } else {
        final left = orders[i];
        final right = i + 1 < orders.length && (i + 1) % 3 != 0 ? orders[i + 1] : null;
        widgets.add(
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _OrderBentoTile(order: left)),
                if (right != null) ...[
                  const SizedBox(width: AppColors.bentoGap),
                  Expanded(child: _OrderBentoTile(order: right)),
                ],
              ],
            ),
          ),
        );
        if (right != null) i++;
      }
      widgets.add(const SizedBox(height: AppColors.bentoGap));
    }
    return widgets;
  }
}

class _OrderBentoTile extends StatelessWidget {
  const _OrderBentoTile({required this.order, this.wide = false});

  final dynamic order;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final statusColors = {
      'cutting': AppColors.statusCutting,
      'stitching': AppColors.statusStitching,
      'ready': AppColors.statusReady,
      'overdue': AppColors.statusOverdue,
    };
    final color = statusColors[order.status.toLowerCase()] ?? AppColors.textMuted;

    return BentoTile(
      onTap: () => Get.toNamed(AppRoutes.ORDER_DETAIL, arguments: order),
      padding: EdgeInsets.all(wide ? 20 : 14),
      borderColor: color.withValues(alpha: 0.25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: wide ? 48 : 36,
            height: 4,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(height: wide ? 14 : 10),
          Text(
            order.orderNumber,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: wide ? 16 : 13,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            order.suitType ?? 'Shalwar Kameez',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  order.status.toUpperCase(),
                  style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w800),
                ),
              ),
              const Spacer(),
              Text(
                'Rs. ${order.totalAmount.toStringAsFixed(0)}',
                style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
