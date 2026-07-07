import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/data/providers/local_storage_service.dart';
import 'package:darzis/data/models/order_model.dart';
import 'package:darzis/data/services/whatsapp_template_service.dart';
import 'package:darzis/l10n/app_strings.dart';
import 'package:darzis/presentation/widgets/collect_payment_sheet.dart';

/// Customers ranked by outstanding balance, with per-order mark-paid actions.
class OutstandingBalanceSheet extends StatefulWidget {
  const OutstandingBalanceSheet({super.key});

  @override
  State<OutstandingBalanceSheet> createState() => _OutstandingBalanceSheetState();
}

class _OutstandingBalanceSheetState extends State<OutstandingBalanceSheet> {
  final _storage = Get.find<LocalStorageService>();
  int? _expandedIndex;

  void _reload() => setState(() {});

  List<_CustomerBalance> _buildBalances() {
    final customerBalances = <_CustomerBalance>[];
    for (final customer in _storage.customersBox.values) {
      final orders = _storage.ordersBox.values
          .where((o) => o.customerId == customer.id && o.balanceDue > 0)
          .toList();
      if (orders.isNotEmpty) {
        final totalBalance = orders.fold<double>(0, (sum, o) => sum + o.balanceDue);
        orders.sort((a, b) => b.bookingDate.compareTo(a.bookingDate));
        customerBalances.add(_CustomerBalance(
          customerName: customer.name,
          phone: customer.phone,
          totalBalance: totalBalance,
          orders: orders,
        ));
      }
    }
    customerBalances.sort((a, b) => b.totalBalance.compareTo(a.totalBalance));
    return customerBalances;
  }

  @override
  Widget build(BuildContext context) {
    final customerBalances = _buildBalances();
    final grandTotal =
        customerBalances.fold<double>(0, (sum, c) => sum + c.totalBalance);

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        S.pending.tr,
                        style: const TextStyle(
                          color: AppColors.textMain,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        S.tapBalanceHint.tr,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.statusOverdue.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.statusOverdue.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        S.balanceDue.tr.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                      Text(
                        'Rs. ${_fmt(grandTotal)}',
                        style: const TextStyle(
                          color: AppColors.statusOverdue,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Divider(color: AppColors.border, height: 1),
          Expanded(
            child: customerBalances.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🎉', style: TextStyle(fontSize: 48)),
                        const SizedBox(height: 12),
                        Text(
                          S.paymentSettled.tr,
                          style: const TextStyle(
                            color: AppColors.statusReady,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    itemCount: customerBalances.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) =>
                        _buildCustomerTile(customerBalances[index], index),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerTile(_CustomerBalance item, int index) {
    final expanded = _expandedIndex == index;
    final latestOrder = item.orders.first;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() {
              _expandedIndex = expanded ? null : index;
            }),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.customerName,
                          style: const TextStyle(
                            color: AppColors.textMain,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          '${item.orders.length} order${item.orders.length > 1 ? 's' : ''}',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'Rs. ${_fmt(item.totalBalance)}',
                    style: const TextStyle(
                      color: AppColors.accentGold,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                  Icon(
                    expanded ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
          if (expanded) ...[
            const Divider(height: 1, color: AppColors.border),
            ...item.orders.map((order) => _buildOrderRow(order)),
          ] else if (item.phone.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
              child: Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () {
                    final msg = WhatsAppTemplateService.paymentReminder(
                      customerName: item.customerName,
                      orderNumber: latestOrder.orderNumber,
                      balance: item.totalBalance,
                    );
                    WhatsAppTemplateService.launch(item.phone, msg);
                  },
                  icon: const Icon(Icons.send, size: 14, color: AppColors.whatsApp),
                  label: const Text(
                    'WhatsApp',
                    style: TextStyle(color: AppColors.whatsApp, fontSize: 12),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildOrderRow(OrderModel order) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '#${order.orderNumber}',
                  style: const TextStyle(
                    color: AppColors.textMain,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  order.suitType ?? '',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            'Rs. ${order.balanceDue.toStringAsFixed(0)}',
            style: const TextStyle(
              color: AppColors.danger,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () {
              CollectPaymentSheet.show(
                order,
                onPaid: _reload,
              );
            },
            style: TextButton.styleFrom(
              backgroundColor: AppColors.successLight,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              S.markPaidBtn.tr,
              style: const TextStyle(
                color: AppColors.success,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _fmt(double v) {
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}k';
    return v.toStringAsFixed(0);
  }
}

class _CustomerBalance {
  final String customerName, phone;
  final double totalBalance;
  final List<OrderModel> orders;
  const _CustomerBalance({
    required this.customerName,
    required this.phone,
    required this.totalBalance,
    required this.orders,
  });
}
