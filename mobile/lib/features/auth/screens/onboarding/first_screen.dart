import 'package:flutter/material.dart';
import 'package:mongez/generated/l10n.dart';

class FirstScreen extends StatelessWidget {
  const FirstScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth > 400
                ? 500.0
                : constraints.maxWidth * 0.9;
            return Container(
              width: width,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: colorScheme.outline.withValues(alpha: 0.6),
                ),
              ),
              child: Image.asset(
                'assets/images/one.png',
                width: double.infinity,
                fit: BoxFit.contain,
              ),
            );
          },
        ),

        const SizedBox(height: 24),

        /// Title
        Text(
          lang.howItWorks,
          textAlign: TextAlign.center,
          style: textTheme.displaySmall?.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: colorScheme.primary,
          ),
        ),

        const SizedBox(height: 12),

        /// Description
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            lang.firstScreenDesc,
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(
              height: 1.6,
              color: textTheme.bodyMedium?.color, // 👈 يخليها تمشي مع الدارك
            ),
          ),
        ),
      ],
    );
  }
}
