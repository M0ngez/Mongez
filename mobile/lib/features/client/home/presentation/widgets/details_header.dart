import 'package:flutter/material.dart';
import 'package:mongez/core/theme/app_colors.dart';
import 'package:mongez/core/widgets/app_network_image.dart';
import 'package:mongez/core/widgets/fade_slide_in.dart';
import 'package:mongez/core/widgets/favorite_button.dart';
import 'package:mongez/features/shared/workers/data/models/worker_model.dart';
import 'package:mongez/generated/l10n.dart';

class DetailsHeader extends StatelessWidget {
  final WorkerModel worker;
  final bool isCustomer;
  final String name;
  final String profession;
  final String location;

  const DetailsHeader({
    super.key,
    required this.worker,
    required this.isCustomer,
    required this.name,
    required this.profession,
    required this.location,
  });

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context);
    final theme = Theme.of(context);
    final tt = theme.textTheme;
    return SliverToBoxAdapter(
      child: FadeSlideIn(
        offset: 24,
        child: Container(
          decoration: const BoxDecoration(
            gradient: AppGradients.brand,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
          ),
          // Clip so the radial highlight below stays inside the rounded
          // hero shape.
          clipBehavior: Clip.antiAlias,
          // Faint radial highlight so the hero reads as a lit surface
          // rather than a flat color block.
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(-0.6, -0.9),
                radius: 1.4,
                colors: [
                  Colors.white.withValues(alpha: 0.14),
                  Colors.white.withValues(alpha: 0),
                ],
              ),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.of(context).padding.top + 12,
                20,
                28,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _CircleButton(
                        icon: Icons.arrow_back_rounded,
                        onTap: () => Navigator.maybePop(context),
                      ),
                      const Spacer(),
                      if (isCustomer)
                        FavoriteButton(workerId: worker.userId ?? worker.id),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Elegant avatar: white ring + soft drop shadow +
                      // verified badge overlaid on the corner.
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 92,
                            height: 92,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.16),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            // Foreground border so the photo fills the
                            // circle edge-to-edge (a decoration border
                            // pads the child and leaves a ring).
                            foregroundDecoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.fromBorderSide(
                                BorderSide(color: Colors.white, width: 3),
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: worker.profileImage != null
                                ? AppNetworkImage(
                                    imageUrl: worker.profileImage!,
                                    fit: BoxFit.cover,
                                    cacheWidth: 92,
                                    errorWidget: (_, e, s) => const Icon(
                                      Icons.person,
                                      size: 44,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(
                                    Icons.person,
                                    size: 44,
                                    color: Colors.white,
                                  ),
                          ),
                          if (worker.isVerified)
                            Positioned(
                              bottom: -2,
                              right: -2,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.verified_rounded,
                                  color: AppColors.accent,
                                  size: 18,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tt.titleLarge?.copyWith(
                                color: Colors.white,
                                fontSize: 23,
                                fontWeight: FontWeight.w800,
                                height: 1.2,
                              ),
                            ),
                            if (profession.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  profession,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: tt.bodyMedium?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.95),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                _GlassChip(
                                  icon: Icons.star_rounded,
                                  iconColor: AppColors.highlight,
                                  text:
                                      '${worker.averageRating.toStringAsFixed(1)} '
                                      '(${worker.completedJobs})',
                                ),
                                if (location.isNotEmpty)
                                  _GlassChip(
                                    icon: Icons.place_outlined,
                                    text: location,
                                  ),
                                if (worker.isFeatured)
                                  _GlassChip(
                                    icon: Icons.workspace_premium_outlined,
                                    iconColor: AppColors.highlight,
                                    text: lang.topRated,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleButton({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.16),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}

class _GlassChip extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String text;
  const _GlassChip({required this.icon, required this.text, this.iconColor});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor ?? Colors.white),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
