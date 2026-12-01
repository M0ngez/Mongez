import 'package:flutter/material.dart';
import 'package:mongez/core/constants/endpoints.dart';
import 'package:mongez/core/di/services_locator.dart';
import 'package:mongez/core/network/api_service.dart';
import 'package:mongez/core/theme/app_colors.dart';
import 'package:mongez/core/widgets/custom_app_bar.dart';
import 'package:mongez/features/client/home/data/models/rating_model.dart';
import 'package:mongez/features/client/home/presentation/widgets/reviews_list.dart';
import 'package:mongez/generated/l10n.dart';

class WorkerReviewsScreen extends StatefulWidget {
  final int workerId;

  const WorkerReviewsScreen({super.key, required this.workerId});

  @override
  State<WorkerReviewsScreen> createState() => _WorkerReviewsScreenState();
}

class _WorkerReviewsScreenState extends State<WorkerReviewsScreen> {
  List<RatingModel> _ratings = [];
  bool _isLoading = true;
  String? _ratingsError;

  @override
  void initState() {
    super.initState();
    _fetchRatings();
  }

  Future<void> _fetchRatings() async {
    try {
      final apiService = getIt<ApiService>();
      final data = await apiService.get(
        endPoint: Endpoints.workerRatings(widget.workerId),
      );
      final ratingsList = (data is List ? data : <dynamic>[])
              .map((e) => RatingModel.fromJson(e as Map<String, dynamic>))
              .toList();
      if (!mounted) return;
      setState(() {
        _ratings = ratingsList;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('[RATINGS] Fetch failed: $e');
      if (!mounted) return;
      setState(() {
        _ratingsError = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

    // Summary computed locally from the already-fetched ratings — pure
    // presentation, no extra request.
    final avg = _ratings.isEmpty
        ? 0.0
        : _ratings.map((r) => r.stars).reduce((a, b) => a + b) /
            _ratings.length;

    return Scaffold(
      appBar: CustomAppBar(title: lang.reviews),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!_isLoading && _ratingsError == null && _ratings.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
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
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.highlight.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.star_rounded,
                        color: AppColors.highlight,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            avg.toStringAsFixed(1),
                            style: tt.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: cs.onSurface,
                            ),
                          ),
                          Text(
                            '${_ratings.length}',
                            style: tt.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: List.generate(5, (i) {
                        final filled = i < avg.round();
                        return Icon(
                          filled
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 18,
                          color: filled
                              ? AppColors.highlight
                              : cs.onSurfaceVariant.withValues(alpha: 0.4),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
            ReviewsList(
              ratings: _ratings,
              isLoading: _isLoading,
              errorMessage: _ratingsError,
            ),
          ],
        ),
      ),
    );
  }
}