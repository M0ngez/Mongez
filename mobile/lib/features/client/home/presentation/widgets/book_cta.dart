import 'package:flutter/material.dart';
import 'package:mongez/core/theme/app_colors.dart';
import 'package:mongez/generated/l10n.dart';

class BookCTA extends StatefulWidget {
  final VoidCallback onTap;
  final String label;
  final String? rate;
  const BookCTA({
    super.key,
    required this.onTap,
    required this.label,
    this.rate,
  });

  @override
  State<BookCTA> createState() => _BookCTAState();
}

class _BookCTAState extends State<BookCTA> {
  // Pointer-level press feedback (Listener, not GestureDetector) so the
  // parent's own tap handling — if any — keeps working untouched.
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value || !mounted) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed && !reduceMotion ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Material(
          color: cs.primary,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                boxShadow: theme.brightness == Brightness.light
                    ? AppShadows.elevated
                    : AppShadows.cardDark,
              ),
              child: Row(
                children: [
                  if (widget.rate != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          widget.rate!,
                          style: tt.titleMedium?.copyWith(
                            color: cs.onPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          lang.perHour,
                          style: tt.labelSmall?.copyWith(
                            color: cs.onPrimary.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  const Spacer(),
                  Text(
                    widget.label,
                    style: tt.titleLarge?.copyWith(
                      color: cs.onPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Forward arrow that actually points forward in both
                  // directions (LTR right, RTL left).
                  Icon(
                    isRtl
                        ? Icons.arrow_back_rounded
                        : Icons.arrow_forward_rounded,
                    color: cs.onPrimary,
                    size: 20,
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
