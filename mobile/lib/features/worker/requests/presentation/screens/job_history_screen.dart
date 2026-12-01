import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mongez/features/worker/requests/presentation/cubit/job_history_cubit.dart';
import 'package:mongez/features/client/order/presentation/screens/order_details_screen.dart';
import 'package:mongez/features/client/order/presentation/widgets/order_card.dart';
import 'package:mongez/features/shared/profile/presentation/cubit/profile_cubit.dart';
import 'package:mongez/generated/l10n.dart';
import 'package:mongez/core/widgets/custom_app_bar.dart';
import 'package:mongez/core/widgets/custom_nav_bar.dart';
import 'package:mongez/core/widgets/skeletons/skeleton_order_card.dart';

class JobHistoryScreen extends StatelessWidget {
  const JobHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    return Scaffold(
      appBar: CustomAppBar(title: lang.jobHistory, showBackButton: false),
      body: BlocBuilder<JobHistoryCubit, JobHistoryState>(
        builder: (context, state) {
          if (state is JobHistoryInitial || state is JobHistoryLoading) {
            return ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: 3,
              itemBuilder: (context, index) => const SkeletonOrderCard(),
            );
          }
          if (state is JobHistoryEmpty) {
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
                      Icons.history_rounded,
                      size: 36,
                      color: cs.primary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(lang.noJobHistory, style: tt.titleMedium),
                ],
              ),
            );
          }
          if (state is JobHistoryFailure) {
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
          if (state is JobHistorySuccess) {
            final jobs = state.jobs;
            final currentUserId =
                (context.read<ProfileCubit>().state is ProfileSuccess)
                ? (context.read<ProfileCubit>().state as ProfileSuccess)
                      .profile
                      .id
                : -1;
            return RefreshIndicator(
              onRefresh: () => context.read<JobHistoryCubit>().getJobHistory(),
              child: ListView.builder(
                // Trailing clearance so the last job card can scroll
                // above the floating nav bar (extendBody overlay).
                padding: EdgeInsets.fromLTRB(
                  20,
                  20,
                  20,
                  20 + CustomNavBar.clearanceOf(context),
                ),
                itemCount: jobs.length,
                itemBuilder: (context, index) {
                  final job = jobs[index];
                  final isCustomer = job.clientId == currentUserId;
                  return OrderCard(
                    order: job,
                    isCustomer: isCustomer,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OrderDetailsScreen(
                            order: job,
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
