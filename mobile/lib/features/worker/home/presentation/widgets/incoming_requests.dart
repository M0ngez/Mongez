import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mongez/core/theme/app_colors.dart';
import 'package:mongez/core/widgets/app_network_image.dart';
import 'package:mongez/features/client/order/data/models/order_model.dart';
import 'package:mongez/features/client/order/presentation/screens/order_details_screen.dart';
import 'package:mongez/features/client/order/presentation/widgets/order_card_actions.dart';
import 'package:mongez/features/shared/profile/presentation/cubit/profile_cubit.dart';
import 'package:mongez/features/worker/requests/presentation/cubit/technician_orders_cubit.dart';
import 'package:mongez/generated/l10n.dart';
import 'package:mongez/core/widgets/skeletons/skeleton_order_card.dart';

/// Redesigned request card for the worker area — premium surface shell
/// (status pill + id + date, title, location, client row) that embeds the
/// shared [OrderCardActions] so accept / reject / mark-finished keep the
/// exact same cubit wiring as before.
class WorkerRequestCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback? onTap;

  const WorkerRequestCard({
    super.key,
    required this.order,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final lang = S.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(18),
          boxShadow: theme.brightness == Brightness.light
              ? AppShadows.card
              : AppShadows.cardDark,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _StatusPill(status: order.status, cancellationReason: order.cancellationReason),
                const Spacer(),
                Text(
                  '#${order.id}',
                  style: tt.labelMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                ),
                ),
                const SizedBox(width: 8),
                Text(
                  _formatDate(order.createdAt),
                  style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              order.categoryName ?? 'Order #${order.id}',
              style: tt.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
            if (order.description.trim().isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                order.description,
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (order.address.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.location_on_outlined,
                      size: 15, color: cs.primary),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      order.address,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: cs.primaryContainer,
                  child: (order.clientImage?.isNotEmpty ?? false)
                      ? ClipOval(
                          child: AppNetworkImage(
                            imageUrl: order.clientImage!,
                            width: 28,
                            height: 28,
                            cacheWidth: 28,
                            errorWidget: (_, _, _) => Icon(
                              Icons.person_rounded,
                              size: 16,
                              color: cs.primary,
                            ),
                          ),
                        )
                      : Icon(
                          Icons.person_rounded,
                          size: 16,
                          color: cs.primary,
                        ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${lang.customer}: ${order.clientName ?? ""}',
                    style: tt.bodySmall?.copyWith(
                      color: cs.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // All action wiring (accept / reject / mark-finished spinners,
            // cubit calls) lives in the shared OrderCardActions widget —
            // unchanged from before the redesign.
            OrderCardActions(order: order, isCustomer: false),
          ],
        ),
      ),
    );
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

/// Soft status pill using the design-system status colors (same label
/// mapping the shared StatusBadge uses on the worker side).
class _StatusPill extends StatelessWidget {
  final OrderStatus status;
  final String? cancellationReason;
  const _StatusPill({required this.status, this.cancellationReason});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tt = theme.textTheme;
    final lang = S.of(context);

    final bool cancelledForWorkerDelay =
        status == OrderStatus.cancelled &&
            cancellationReason == kCancellationReasonWorkerDelay;

    final (Color color, String label) = switch (status) {
      OrderStatus.pending => (AppColors.warning, lang.pending),
      OrderStatus.accepted => (AppColors.info, lang.confirmed),
      OrderStatus.inProgress => (AppColors.info, lang.inProgress),
      OrderStatus.waitingConfirmation =>
        (AppColors.highlight, lang.waitingConfirmation),
      OrderStatus.completed => (AppColors.success, lang.completed),
      OrderStatus.rejected => (AppColors.danger, lang.rejected),
      OrderStatus.cancelled =>
        cancelledForWorkerDelay
            ? (AppColors.danger, lang.cancelledWorkerLate)
            : (AppColors.textTertiary, lang.cancelledByCustomer),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: tt.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class IncomingRequests extends StatelessWidget {
  const IncomingRequests({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final lang = S.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                lang.incomingRequests,
                style: tt.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
            ),
            BlocBuilder<TechnicianOrdersCubit, TechnicianOrdersState>(
              builder: (ctx, state) {
                if (state is! TechnicianOrdersSuccess) return const SizedBox();
                final currentUserId = (ctx.read<ProfileCubit>().state is ProfileSuccess)
                    ? (ctx.read<ProfileCubit>().state as ProfileSuccess).profile.id
                    : -1;
                final pending = state.orders
                    .where((o) => o.status == OrderStatus.pending && o.workerId == currentUserId)
                    .length;
                if (pending == 0) return const SizedBox();
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    lang.newCount(pending),
                    style: tt.labelSmall?.copyWith(
                      color: cs.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        BlocBuilder<TechnicianOrdersCubit, TechnicianOrdersState>(
          builder: (ctx, state) {
            if (state is TechnicianOrdersInitial ||
                state is TechnicianOrdersLoading) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  children: [
                    SkeletonOrderCard(),
                    SkeletonOrderCard(),
                  ],
                ),
              );
            }
            if (state is TechnicianOrdersFailure) {
              return _emptyState(
                context,
                icon: Icons.cloud_off_rounded,
                title: lang.couldNotLoadRequests,
                subtitle: state.errorMessage,
              );
            }
            if (state is TechnicianOrdersEmpty) {
              return _emptyState(
                context,
                icon: Icons.inbox_rounded,
                title: lang.noRequestsYet,
                subtitle:
                    lang.whenClientBooks,
              );
            }
            if (state is TechnicianOrdersSuccess) {
              final currentUserId = (context.read<ProfileCubit>().state is ProfileSuccess)
                  ? (context.read<ProfileCubit>().state as ProfileSuccess).profile.id
                  : -1;
              final orders = [...state.orders]
                  .where((o) => o.workerId == currentUserId)
                  .toList()
                ..sort((a, b) {
                  const pending = OrderStatus.pending;
                  if (a.status == pending && b.status != pending) return -1;
                  if (b.status == pending && a.status != pending) return 1;
                  return 0;
                });
              return Column(
                children: [
                  for (final OrderModel order in orders.take(3))
                    WorkerRequestCard(
                      order: order,
                      onTap: () => Navigator.push(
                        ctx,
                        MaterialPageRoute(
                          builder: (_) => OrderDetailsScreen(
                            order: order,
                            isCustomer: false,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            }
            return const SizedBox();
          },
        ),
      ],
    );
  }

  Widget _emptyState(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cs.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 32, color: cs.primary),
          ),
          const SizedBox(height: 14),
          Text(title, style: tt.titleMedium),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
