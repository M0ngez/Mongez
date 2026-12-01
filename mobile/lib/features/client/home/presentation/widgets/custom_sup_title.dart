import 'package:flutter/material.dart';

class CustomSupTitle extends StatelessWidget {
  final String supTitle;

  const CustomSupTitle({super.key, required this.supTitle});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tt = theme.textTheme;

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              supTitle,
              style: tt.titleLarge?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Divider(color: theme.dividerColor, thickness: 1),
          ],
        ),
      ),
    );
  }
}
