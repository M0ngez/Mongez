import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mongez/core/constants/endpoints.dart';
import 'package:mongez/core/error/failure.dart';
import 'package:mongez/core/theme/app_colors.dart';
import 'package:mongez/core/widgets/app_network_image.dart';
import 'package:mongez/features/client/order/data/models/order_model.dart';
import 'package:mongez/features/client/order/presentation/cubit/customer_orders_cubit.dart';
import 'package:mongez/features/worker/home/presentation/cubit/worker_stats_cubit.dart';
import 'package:mongez/generated/l10n.dart';
import 'package:mongez/core/network/api_service.dart';
import 'package:mongez/core/di/services_locator.dart';
import 'package:mongez/core/widgets/custom_app_bar.dart';

class RateOrderScreen extends StatefulWidget {
  final OrderModel order;

  const RateOrderScreen({super.key, required this.order});

  @override
  State<RateOrderScreen> createState() => _RateOrderScreenState();
}

class _RateOrderScreenState extends State<RateOrderScreen> {
  int _stars = 0;
  final _reviewController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_stars == 0) return;
    setState(() => _submitting = true);

    // Capture refs before await — the BlocProvider may go away if the
    // user backs out while the request is in flight.
    final ordersCubit = context.read<CustomerOrdersCubit>();
    final statsCubit = context.read<WorkerStatsCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final lang = S.of(context);
    final errorColor = Theme.of(context).colorScheme.error;

    try {
      await getIt.get<ApiService>().post(endPoint: Endpoints.ratings, body: {
        'order': widget.order.id,
        'stars': _stars,
        'review': _reviewController.text.trim(),
      });

      // Refresh both surfaces so the "Rate" button disappears on the
      // client side and the worker's stats card picks the new average
      // up without waiting for its 30 s poll.
      ordersCubit.getOrders();
      statsCubit.load();

      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(lang.ratingSubmitted)));
      navigator.pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);

      // Surface the backend's real message — "You already rated this
      // order", "The order must be completed before rating", etc.
      var message = lang.errorOccurred;
      if (e is DioException) {
        message = ServerFailure.fromDioException(e).errorMessage;
      }
      messenger.showSnackBar(
        SnackBar(content: Text(message), backgroundColor: errorColor),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isLight = theme.brightness == Brightness.light;
    final avatar = widget.order.workerImage;

    return Scaffold(
      appBar: CustomAppBar(title: lang.rateService),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ─── Service / provider card ─────────────────────────────
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(18),
                boxShadow: isLight ? AppShadows.card : AppShadows.cardDark,
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: cs.primary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(
                      child: avatar != null && avatar.isNotEmpty
                          ? AppNetworkImage(
                              imageUrl: avatar,
                              width: 72,
                              height: 72,
                              fit: BoxFit.cover,
                              cacheWidth: 72,
                              errorWidget: (_, _, _) =>
                                  Icon(Icons.person, size: 40, color: cs.primary),
                            )
                          : SizedBox(
                              width: 72,
                              height: 72,
                              child: Icon(Icons.person, size: 40, color: cs.primary),
                            ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    widget.order.categoryName ?? 'Order #${widget.order.id}',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (widget.order.workerName != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '${lang.serviceProvider}: ${widget.order.workerName}',
                      style: textTheme.bodySmall?.copyWith(
                        color: cs.onSurface.withValues(alpha: 0.6),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) {
                      return GestureDetector(
                        onTap: _submitting
                            ? null
                            : () => setState(() => _stars = i + 1),
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 150),
                            child: Icon(
                              i < _stars
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              key: ValueKey('$i-${i < _stars}'),
                              size: 42,
                              color: i < _stars
                                  ? AppColors.highlight
                                  : cs.onSurface.withValues(alpha: 0.25),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _reviewController,
              enabled: !_submitting,
              maxLines: 4,
              maxLength: 500,
              style: textTheme.bodyLarge?.copyWith(color: cs.onSurface),
              cursorColor: cs.primary,
              decoration: InputDecoration(
                hintText: lang.reviewHint,
                counterStyle: textTheme.labelSmall?.copyWith(
                  color: cs.onSurface.withValues(alpha: 0.5),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: (_stars == 0 || _submitting) ? null : _submit,
                child: _submitting
                    ? SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: cs.onPrimary,
                        ),
                      )
                    : Text(lang.submitRating),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
