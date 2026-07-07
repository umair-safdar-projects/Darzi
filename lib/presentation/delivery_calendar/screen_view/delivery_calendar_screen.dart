import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/core/routes/app_routes.dart';
import 'package:darzis/l10n/app_strings.dart';
import '../controller/delivery_calendar_controller.dart';

class DeliveryCalendarScreen extends GetView<DeliveryCalendarController> {
  const DeliveryCalendarScreen({super.key});

  static const _monthNames = [
    'January','February','March','April','May','June',
    'July','August','September','October','November','December',
  ];
  static const _weekDays = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(S.calendarTitle.tr),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.today, color: AppColors.accentGold),
            onPressed: () {
              controller.focusedMonth.value = DateTime.now();
              controller.selectDay(DateTime.now());
            },
            tooltip: 'Today',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildCalendar(),
          const Divider(color: AppColors.border, height: 1),
          Expanded(child: _buildOrdersForDay()),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    return Obx(() {
      final month = controller.focusedMonth.value;
      final firstDay = DateTime(month.year, month.month, 1);
      // Monday = 0 offset
      final startOffset = (firstDay.weekday - 1) % 7;
      final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
      final today = DateTime.now();

      return Container(
        color: AppColors.surface,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          children: [
            // Month nav
            Row(
              children: [
                IconButton(
                  onPressed: controller.previousMonth,
                  icon: const Icon(Icons.chevron_left, color: AppColors.textMain),
                ),
                Expanded(
                  child: Text(
                    '${_monthNames[month.month - 1]} ${month.year}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textMain, fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  onPressed: controller.nextMonth,
                  icon: const Icon(Icons.chevron_right, color: AppColors.textMain),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Weekday labels
            Row(
              children: _weekDays.map((d) => Expanded(
                child: Center(
                  child: Text(d, style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w600)),
                ),
              )).toList(),
            ),
            const SizedBox(height: 8),
            // Calendar grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
                childAspectRatio: 1,
              ),
              itemCount: startOffset + daysInMonth,
              itemBuilder: (context, index) {
                if (index < startOffset) return const SizedBox();
                final day = index - startOffset + 1;
                final date = DateTime(month.year, month.month, day);
                final isToday = date.year == today.year && date.month == today.month && date.day == today.day;
                final isSelected = date.year == controller.selectedDay.value.year &&
                    date.month == controller.selectedDay.value.month &&
                    date.day == controller.selectedDay.value.day;
                final hasOrders = controller.hasOrders(date);
                final count = controller.orderCount(date);
                final isPast = date.isBefore(DateTime(today.year, today.month, today.day));

                return GestureDetector(
                  onTap: () => controller.selectDay(date),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.accentGold
                          : isToday
                              ? AppColors.accentGold.withValues(alpha: 0.15)
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: isToday && !isSelected
                          ? Border.all(color: AppColors.accentGold.withValues(alpha: 0.5))
                          : null,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Text(
                          '$day',
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : isPast
                                    ? AppColors.textMuted.withValues(alpha: 0.5)
                                    : AppColors.textMain,
                            fontSize: 13,
                            fontWeight: isToday || isSelected ? FontWeight.w800 : FontWeight.normal,
                          ),
                        ),
                        if (hasOrders)
                          Positioned(
                            bottom: 3,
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

  Widget _buildDot(int count, bool isPast, bool isSelected) {
    final color = isSelected
        ? Colors.white
        : isPast
            ? AppColors.textMuted
            : count >= 3
                ? AppColors.statusOverdue
                : count >= 2
                    ? AppColors.statusCutting
                    : AppColors.statusReady;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count.clamp(1, 3), (_) => Container(
        width: 4, height: 4,
        margin: const EdgeInsets.symmetric(horizontal: 1),
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      )),
    );
  }

  Widget _buildOrdersForDay() {
    return Obx(() {
      final orders = controller.selectedDayOrders;
      final day = controller.selectedDay.value;
      final dayStr = DateFormat('EEEE, MMMM d').format(day);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                Text(
                  dayStr,
                  style: const TextStyle(color: AppColors.textMain, fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                if (orders.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.accentGold.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('${orders.length} orders', style: const TextStyle(color: AppColors.accentGold, fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
              ],
            ),
          ),
          if (orders.isEmpty)
            const Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('📅', style: TextStyle(fontSize: 40)),
                    SizedBox(height: 10),
                    Text('Is din koi delivery nahi', style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: orders.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return _buildOrderTile(order);
                },
              ),
            ),
        ],
      );
    });
  }

  Widget _buildOrderTile(order) {
    final statusColors = {
      'cutting': AppColors.statusCutting,
      'stitching': AppColors.statusStitching,
      'ready': AppColors.statusReady,
      'overdue': AppColors.statusOverdue,
    };
    final color = statusColors[order.status.toLowerCase()] ?? AppColors.textMuted;

    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.ORDER_DETAIL, arguments: order),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
      child: Row(
        children: [
          Container(
            width: 4, height: 40,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.orderNumber, style: const TextStyle(color: AppColors.textMain, fontWeight: FontWeight.w700, fontSize: 14)),
                Text(order.suitType ?? 'Shalwar Kameez', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(order.status.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 4),
              Text('Rs. ${order.totalAmount.toStringAsFixed(0)}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ],
          ),
        ],
      ),
    ));
  }
}
