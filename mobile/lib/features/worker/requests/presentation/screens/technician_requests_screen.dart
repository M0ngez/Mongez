import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mongez/features/worker/requests/presentation/cubit/technician_orders_cubit.dart';
import 'package:mongez/features/client/order/presentation/screens/order_details_screen.dart';
import 'package:mongez/features/client/order/presentation/widgets/order_card.dart';
import 'package:mongez/features/shared/profile/presentation/cubit/profile_cubit.dart';
import 'package:mongez/features/worker/home/presentation/widgets/incoming_requests.dart';
import 'package:mongez/generated/l10n.dart';
import 'package:mongez/core/widgets/custom_app_bar.dart';
import 'package:mongez/core/widgets/custom_nav_bar.dart';
import 'package:mongez/core/widgets/skeletons/skeleton_order_card.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  // Cached so dispose() never reads from `context` — a logout flow can
  // tear down the BlocProvider on the same frame the route is popped.
  TechnicianOrdersCubit? _cubit;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _cubit?.loadMore();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cubit ??= context.read<TechnicianOrdersCubit>();
    // Start a 15 s background poll so a freshly placed client order or
    // a dashboard-driven status change lands here without manual refresh.
    _cubit!.startPolling();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _cubit?.stopPolling();
    _cubit = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    return Scaffold(
      appBar: CustomAppBar(title: lang.requests, showBackButton: false),
      body: BlocBuilder<TechnicianOrdersCubit, TechnicianOrdersState>(
        builder: (context, state) {
          if (state is TechnicianOrdersInitial ||
              state is TechnicianOrdersLoading) {
            return ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: 3,
              itemBuilder: (context, index) => const SkeletonOrderCard(),
            );
          }
          if (state is TechnicianOrdersEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.inbox_rounded,
                      size: 36,
                      color: cs.primary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(lang.noPendingRequests, style: tt.titleMedium),
                ],
              ),
            );
          }
          if (state is TechnicianOrdersFailure) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  state.errorMessage,
                  textAlign: TextAlign.center,
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
            );
          }
          if (state is TechnicianOrdersSuccess) {
            final orders = state.orders;
            final currentUserId =
                (context.read<ProfileCubit>().state is ProfileSuccess)
                ? (context.read<ProfileCubit>().state as ProfileSuccess)
                      .profile
                      .id
                : -1;
            return RefreshIndicator(
              onRefresh: () =>
                  context.read<TechnicianOrdersCubit>().getOrders(),
              child: ListView.builder(
                controller: _scrollController,
                // Trailing clearance so the last request card can scroll
                // above the floating nav bar (extendBody overlay).
                padding: EdgeInsets.fromLTRB(
                  20,
                  20,
                  20,
                  20 + CustomNavBar.clearanceOf(context),
                ),
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  final isCustomer = order.clientId == currentUserId;
                  // Orders the worker was hired for use the redesigned
                  // request card; orders the worker placed as a client
                  // keep the customer OrderCard (cancel/confirm flows).
                  if (isCustomer) {
                    return OrderCard(
                      order: order,
                      isCustomer: isCustomer,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => OrderDetailsScreen(
                              order: order,
                              isCustomer: isCustomer,
                            ),
                          ),
                        );
                      },
                    );
                  }
                  return WorkerRequestCard(
                    order: order,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OrderDetailsScreen(
                            order: order,
                            isCustomer: isCustomer,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}
