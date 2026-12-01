import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mongez/core/theme/app_colors.dart';
import 'package:mongez/features/shared/workers/data/models/worker_stats.dart';
import 'package:mongez/features/worker/home/presentation/cubit/worker_stats_cubit.dart';
import 'package:mongez/features/worker/home/presentation/screens/worker_reviews_screen.dart';
import 'package:mongez/generated/l10n.dart';

class RecentReviews extends StatelessWidget {
  const RecentReviews({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkerStatsCubit, WorkerStatsState>(
      builder: (ctx, state) {
        if (state is! WorkerStatsSuccess) return const SizedBox.shrink();
        final reviews = state.stats.recentReviews;
        if (reviews.isEmpty) return const SizedBox.shrink();
        final theme = Theme.of(ctx);
        final lang = S.of(ctx);
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                lang.recentReviews,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              for (final WorkerStatsReview r in reviews) ReviewTile(review: r),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => WorkerReviewsScreen(
                        workerId: state.stats.profileId,
                      ),
                    ),
                  ),
                  child: Text(lang.viewAll),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class ReviewTile extends StatelessWidget {
  final WorkerStatsReview review;
  const ReviewTile({super.key, required this.review});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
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
              CircleAvatar(
                radius: 16,
                backgroundColor: cs.primaryContainer,
                child: Text(
                  review.displayName.isNotEmpty
                      ? review.displayName[0].toUpperCase()
                      : '?',
                  style: TextStyle(
                    color: cs.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.displayName,
                      style: tt.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    Text(
                      _formatDate(review.createdAt),
                      style: tt.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: List.generate(5, (i) {
                  final filled = i < review.stars;
                  return Icon(
                    filled ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: 16,
                    color: filled
                        ? AppColors.highlight
                        : cs.onSurfaceVariant.withValues(alpha: 0.4),
                  );
                }),
              ),
            ],
          ),
          if (review.review.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              review.review,
              style: tt.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    if (dt.millisecondsSinceEpoch == 0) return '';
    return "${dt.day}/${dt.month}/${dt.year}";
  }
}
