import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mongez/core/theme/app_colors.dart';
import 'package:mongez/features/client/order/data/models/order_model.dart';
import 'package:mongez/features/client/order/presentation/cubit/customer_orders_cubit.dart';
import 'package:mongez/features/client/order/presentation/screens/rate_order_screen.dart';
import 'package:mongez/features/client/order/presentation/widgets/order_card_actions.dart';
import 'package:mongez/features/client/order/presentation/widgets/status_badge.dart';
import 'package:mongez/generated/l10n.dart';

class OrderCard extends StatelessWidget {
  final OrderModel order;
  final bool isCustomer;
  final VoidCallback? onTap;

  const OrderCard({
    super.key,
    required this.order,
    required this.isCustomer,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isLight = theme.brightness == Brightness.light;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(18),
          boxShadow: isLight ? AppShadows.card : AppShadows.cardDark,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.home_repair_service_outlined,
                    size: 20,
                    color: cs.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    order.categoryName ?? 'Order #${order.id}',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                StatusBadge(
                  status: order.status,
                  isCustomer: isCustomer,
                  cancellationReason: order.cancellationReason,
                ),
              ],
            ),
            if (order.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                order.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(
                  color: cs.onSurface.withValues(alpha: 0.75),
                  height: 1.45,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.person_outline,
                    size: 15, color: cs.onSurface.withValues(alpha: 0.55)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    isCustomer
                        ? '${lang.serviceProvider}: ${order.workerName ?? ""}'
                        : '${lang.customer}: ${order.clientName ?? ""}',
                    style: textTheme.bodySmall?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.65),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(Icons.schedule,
                    size: 14, color: cs.onSurface.withValues(alpha: 0.45)),
                const SizedBox(width: 4),
                Text(
                  _formatDate(order.createdAt),
                  style: textTheme.labelSmall?.copyWith(
                    color: cs.onSurface.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            OrderCardActions(order: order, isCustomer: isCustomer),
            if (isCustomer && order.status == OrderStatus.completed)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: order.isRated
                    ? _buildRatedBanner(context)
                    : SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _navigateToRateOrder(context),
                          icon: const Icon(Icons.star_half, size: 18),
                          label: Text(S.of(context).rateOrder),
                        ),
                      ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRatedBanner(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: AppColors.success, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              S.of(context).ratingSubmitted,
              style: tt.labelMedium?.copyWith(
                color: AppColors.success,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _navigateToRateOrder(BuildContext context) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RateOrderScreen(order: order),
      ),
    );
    if (!context.mounted) return;
    if (result == true) {
      context.read<CustomerOrdersCubit>().getOrders();
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final dt = DateTime.parse(dateStr);
      return "${dt.day}/${dt.month}/${dt.year}";
    } catch (_) {
      return dateStr;
    }
  }
}
