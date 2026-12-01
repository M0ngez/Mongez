import 'package:flutter/material.dart';
import 'package:mongez/core/theme/app_colors.dart';
import 'package:mongez/core/widgets/app_network_image.dart';
import 'package:mongez/features/shared/workers/data/models/worker_model.dart';

class CheckoutWorkerCard extends StatelessWidget {
  final WorkerModel worker;
  const CheckoutWorkerCard({super.key, required this.worker});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isLight = theme.brightness == Brightness.light;
    final locale = Localizations.localeOf(context).languageCode;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: isLight ? AppShadows.card : AppShadows.cardDark,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: ClipOval(
              child: worker.profileImage != null
                  ? AppNetworkImage(
                      imageUrl: worker.profileImage!,
                      fit: BoxFit.cover,
                      cacheWidth: 48,
                      errorWidget: (_, _, _) =>
                          Icon(Icons.person, color: cs.primary),
                    )
                  : Container(
                      color: cs.primary.withValues(alpha: 0.10),
                      child: Icon(Icons.person, color: cs.primary),
                    ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  worker.nameFor(locale),
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  worker.categoryName ?? '',
                  style: textTheme.bodySmall?.copyWith(
                    color: cs.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.verified_rounded,
            size: 20,
            color: cs.secondary,
          ),
        ],
      ),
    );
  }
}
