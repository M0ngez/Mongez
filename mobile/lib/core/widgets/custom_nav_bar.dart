import 'package:flutter/material.dart';
import 'package:mongez/core/theme/app_colors.dart';
import 'package:mongez/core/widgets/unread_badge.dart';

/// Floating bottom navigation.
///
/// The bar is a detached, elevated pill: ~20px horizontal margins from
/// both screen edges, a 16px gap above the bottom safe area, a 32px
/// radius, a delicate border and a brand-tinted shadow so it reads as
/// floating above the page. The surface follows the active theme —
/// clean white in light mode, Mongez deep navy in dark mode.
/// Destinations, badges and their semantics are owned by the caller
/// (see MainScreen) — this widget is pure presentation.
class CustomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<NavItem> elements;

  const CustomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.elements,
  });

  /// Trailing-content clearance for screens mounted behind this bar.
  ///
  /// The parent Scaffold uses `extendBody: true` (see MainScreen), so
  /// Flutter raises the body's `MediaQuery.padding.bottom` to this
  /// bar's measured height (system gesture inset included) — i.e. the
  /// exact distance from the screen bottom to the top of the floating
  /// pill. Scroll views append it as END-of-list content padding so the
  /// final item can be scrolled clear of the bar, while mid-list
  /// content still travels behind it (the bar itself reserves no
  /// layout space). Returns the plain system inset when called outside
  /// such a Scaffold, which is a harmless small value.
  static double clearanceOf(BuildContext context) =>
      MediaQuery.of(context).padding.bottom;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    // Horizontal inset from both edges + a real gap above the device
    // bottom — the container never touches the screen edge.
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: 20,
          end: 20,
          bottom: 14,
        ),
        child: DecoratedBox(
          // Kept as DecoratedBox (not Container with clip) so the
          // shadow, rounded corners and badge overlays are never clipped.
          decoration: BoxDecoration(
            // Theme-driven surface: white in light mode, Mongez deep
            // navy in dark mode — switching the theme in Settings
            // rebuilds this widget, so the bar follows instantly.
            color: isDark ? AppColors.surfaceDark : cs.surface,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: isDark
                  ? AppColors.outlineDark.withValues(alpha: 0.8)
                  : cs.outline.withValues(alpha: 0.9),
              width: 1,
            ),
            boxShadow: isDark
                ? AppShadows.floatingBarDark
                : AppShadows.floatingBar,
          ),
          child: Padding(
            // Telegram-like vertical rhythm: ~15–20% shorter than the
            // previous floating build, with items centered on the cross axis.
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: elements.asMap().entries.map((entry) {
                final i = entry.key;
                final item = entry.value;
                final selected = currentIndex == i;
                return Expanded(
                  child: _NavButton(
                    item: item,
                    selected: selected,
                    onTap: () => onTap(i),
                    selectedColor: cs.primary,
                    unselectedColor: isDark
                        // Muted light blue-gray on the navy surface.
                        ? AppColors.textSecondaryDark
                        // Crisp, understated gray on the white surface.
                        : cs.onSurface.withValues(alpha: 0.55),
                    textTheme: theme.textTheme,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final NavItem item;
  final bool selected;
  final VoidCallback onTap;
  final Color selectedColor;
  final Color unselectedColor;
  final TextTheme textTheme;

  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
    required this.selectedColor,
    required this.unselectedColor,
    required this.textTheme,
  });

  static const _quick = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    // Reduced motion: jump straight to the target state.
    final motion = MediaQuery.disableAnimationsOf(context);
    final duration = motion ? Duration.zero : _quick;

    return Semantics(
      selected: selected,
      button: true,
      label: item.label,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 1, horizontal: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Soft rounded background behind the active icon,
                    // animating in/out when the destination changes.
                    AnimatedContainer(
                      duration: duration,
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? cs.primary.withValues(alpha: isDark ? 0.18 : 0.14)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      // Gentle emphasis on the active icon — no bounce.
                      child: AnimatedScale(
                        scale: selected ? 1.08 : 1.0,
                        duration: duration,
                        curve: Curves.easeOutCubic,
                        child: Image.asset(
                          item.iconPath,
                          width: 24,
                          height: 24,
                          color: selected ? selectedColor : unselectedColor,
                        ),
                      ),
                    ),
                    // Anchored to the pill's top-end so the dot reads as
                    // part of the icon; `end` keeps it correct in RTL.
                    // The parent never clips, so it stays fully visible.
                    PositionedDirectional(
                      top: -5,
                      end: -7,
                      child: UnreadBadge(
                        count: item.badgeCount,
                        semanticsLabel: item.badgeSemanticsLabel,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 1),
                AnimatedDefaultTextStyle(
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  style:
                      textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        height: 1.2,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected ? selectedColor : unselectedColor,
                      ) ??
                      const TextStyle(),
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class NavItem {
  final String label;
  final String iconPath;

  /// Unread count rendered as an overlay badge — 0 hides it.
  final int badgeCount;

  /// What screen readers announce instead of the bare number.
  final String? badgeSemanticsLabel;

  const NavItem({
    required this.label,
    required this.iconPath,
    this.badgeCount = 0,
    this.badgeSemanticsLabel,
  });
}
