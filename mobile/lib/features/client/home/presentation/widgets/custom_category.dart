import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mongez/core/theme/app_colors.dart';
import 'package:mongez/core/widgets/app_network_image.dart';
import 'package:mongez/features/client/home/data/models/categories.dart';

class CustomCategory extends StatefulWidget {
  final CategoriesModel category;
  final VoidCallback? onTap;

  const CustomCategory({super.key, required this.category, this.onTap});

  @override
  State<CustomCategory> createState() => _CustomCategoryState();
}

class _CustomCategoryState extends State<CustomCategory> {
  // Listener (not GestureDetector) so parent tap handlers — where a
  // screen wraps the tile — keep receiving the gesture.
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value || !mounted) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final category = widget.category;
    final label = category.displayName(locale);
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = screenWidth * 0.22;
    final iconSize = cardWidth * 0.72;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 10),
      child: SizedBox(
        width: cardWidth,
        child: Listener(
          onPointerDown: (_) => _setPressed(true),
          onPointerUp: (_) => _setPressed(false),
          onPointerCancel: (_) => _setPressed(false),
          child: AnimatedScale(
            scale: _pressed && !reduceMotion ? 0.94 : 1,
            duration: const Duration(milliseconds: 130),
            curve: Curves.easeOut,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onTap,
                borderRadius: BorderRadius.circular(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      curve: Curves.easeOut,
                      width: iconSize,
                      height: iconSize,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: cs.primary.withValues(
                            alpha: _pressed ? 0.35 : 0.10,
                          ),
                        ),
                        boxShadow: theme.brightness == Brightness.light
                            ? [
                                BoxShadow(
                                  color: AppColors.primary.withValues(
                                    alpha: _pressed ? 0.18 : 0.08,
                                  ),
                                  blurRadius: _pressed ? 14 : 10,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      alignment: Alignment.center,
                      clipBehavior: Clip.antiAlias,
                      child: category.imageUrl != null
                          ? (category.isSvgImage
                                ? SvgPicture.network(
                                    category.imageUrl!,
                                    fit: BoxFit.cover,
                                    placeholderBuilder: (_) => Icon(
                                      category.iconData,
                                      color: cs.onPrimaryContainer,
                                      size: iconSize * 0.50,
                                    ),
                                  )
                                : AppNetworkImage(
                                    imageUrl: category.imageUrl!,
                                    fit: BoxFit.cover,
                                    cacheWidth: iconSize.round(),
                                    errorWidget: (_, _, _) => Icon(
                                      category.iconData,
                                      color: cs.onPrimaryContainer,
                                      size: iconSize * 0.50,
                                    ),
                                  ))
                          : Icon(
                              category.iconData,
                              color: cs.onPrimaryContainer,
                              size: iconSize * 0.50,
                            ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: tt.bodySmall?.copyWith(
                        fontSize: screenWidth * 0.032,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
