import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mongez/core/routing/navigation_service.dart';
import 'package:mongez/core/session/guest_session.dart';
import 'package:mongez/core/theme/app_colors.dart';
import 'package:mongez/core/widgets/guest_empty_state.dart';
import 'package:mongez/features/shared/notifications/data/models/notification_model.dart';
import 'package:mongez/features/shared/notifications/presentation/cubit/notification_cubit.dart';
import 'package:mongez/features/client/order/domain/order_repository.dart';
import 'package:mongez/features/client/order/presentation/screens/order_details_screen.dart';
import 'package:mongez/features/shared/profile/presentation/cubit/profile_cubit.dart';
import 'package:mongez/generated/l10n.dart';
import 'package:mongez/core/di/services_locator.dart';
import 'package:mongez/core/widgets/skeletons/skeleton_notification_tile.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final ScrollController _scrollController = ScrollController();
  NotificationCubit? _cubit;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // The cubit only polls the cheap unread-count endpoint in the
    // background; the full list loads here when the screen opens.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _cubit = context.read<NotificationCubit>();
      _cubit!.refresh();
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _cubit?.loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        title: Text(lang.notifications),
        centerTitle: true,
        actions: [
          BlocBuilder<NotificationCubit, NotificationState>(
            builder: (context, state) {
              if (state is NotificationSuccess &&
                  state.notifications.any((n) => !n.isRead)) {
                return Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: TextButton(
                    onPressed: () =>
                        context.read<NotificationCubit>().markAllAsRead(),
                    child: Text(lang.markAllRead),
                  ),
                );
              }
              return const SizedBox();
            },
          ),
        ],
      ),
      body: GuestSession.isGuest
          ? GuestEmptyState(
              icon: Icons.notifications_none_rounded,
              message: lang.signInToViewData,
              onLogin: () => NavigationService.requireLogin(
                context,
                mainTabIndex: 0,
                onLoggedIn: () => NavigationService.navigatorKey.currentState
                    ?.push(
                  MaterialPageRoute(builder: (_) => const NotificationScreen()),
                ),
              ),
            )
          : BlocBuilder<NotificationCubit, NotificationState>(
        builder: (context, state) {
          if (state is NotificationInitial ||
              state is NotificationLoading ||
              state is NotificationCountChanged) {
            return ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: 6,
              itemBuilder: (context, index) => const SkeletonNotificationTile(),
            );
          }
          if (state is NotificationSuccess) {
            final notifications = state.notifications;
            if (notifications.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.notifications_none_rounded,
                        size: 44,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(lang.noNotifications, style: tt.titleMedium),
                  ],
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: () => context.read<NotificationCubit>().refresh(),
              child: ListView.separated(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                itemCount: notifications.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) => _NotificationTile(notif: notifications[index]),
              ),
            );
          }
          if (state is NotificationFailure) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.wifi_off_rounded,
                      size: 48, color: cs.onSurfaceVariant),
                  const SizedBox(height: 12),
                  Text(
                    state.errorMessage,
                    textAlign: TextAlign.center,
                    style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<NotificationCubit>().refresh(),
                    child: Text(lang.retry),
                  ),
                ],
              ),
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationModel notif;
  const _NotificationTile({required this.notif});

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;
    final isUnread = !notif.isRead;
    // Soft tint by source when the payload carries a type: pushes get the
    // accent wash, in-app items the brand primary wash.
    final isPush = notif.type == 'push';
    final tint = isPush ? AppColors.accentDark : cs.primary;

    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: isDark ? AppShadows.cardDark : AppShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (isUnread) {
              context.read<NotificationCubit>().markAsRead(notif.id);
            }
            if (notif.orderId != null) {
              _navigateToOrder(context, notif.orderId!);
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: tint.withValues(alpha: isUnread ? 0.15 : 0.10),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isPush
                        ? Icons.notifications_active_outlined
                        : Icons.notifications_outlined,
                    color: isUnread ? tint : cs.onSurfaceVariant,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notif.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tt.titleMedium?.copyWith(
                          fontWeight:
                              isUnread ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        notif.message,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      if (notif.createdAt != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          _formatTime(notif.createdAt!, lang),
                          style: tt.labelSmall?.copyWith(
                            color: cs.onSurface.withValues(alpha: 0.45),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (isUnread) ...[
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: cs.primary,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: cs.primary.withValues(alpha: 0.45),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatTime(String dateStr, S lang) {
    try {
      final dt = DateTime.parse(dateStr);
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inMinutes < 1) return lang.justNow;
      if (diff.inMinutes < 60) return lang.minutesAgo(diff.inMinutes);
      if (diff.inHours < 24) return lang.hoursAgo(diff.inHours);
      if (diff.inDays < 7) return lang.daysAgo(diff.inDays);
      return "${dt.day}/${dt.month}/${dt.year}";
    } catch (_) {
      return dateStr;
    }
  }

  void _navigateToOrder(BuildContext context, int orderId) async {
    final repo = getIt.get<OrderRepository>();
    final result = await repo.getOrderById(orderId);
    result.fold(
      (_) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(S.of(context).errorOccurred)),
        );
      },
      (order) {
        if (!context.mounted) return;
        final currentUserId = (context.read<ProfileCubit>().state is ProfileSuccess)
            ? (context.read<ProfileCubit>().state as ProfileSuccess).profile.id
            : -1;
        final isCustomer = order.clientId == currentUserId;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OrderDetailsScreen(order: order, isCustomer: isCustomer),
          ),
        );
      },
    );
  }
}
