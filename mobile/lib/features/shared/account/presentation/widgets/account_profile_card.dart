import 'package:flutter/material.dart';
import 'package:mongez/core/theme/app_colors.dart';
import 'package:mongez/core/widgets/app_network_image.dart';

class AccountProfileCard extends StatelessWidget {
  final String username;
  final String phone;
  final String address;
  final String? imageUrl;

  /// Optional registered-email line (presentation only, read-only).
  final String email;

  /// Verified check overlay on the avatar (presentation only).
  final bool verified;

  const AccountProfileCard({
    super.key,
    required this.username,
    required this.phone,
    required this.address,
    this.imageUrl,
    this.email = '',
    this.verified = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: isDark ? AppShadows.cardDark : AppShadows.card,
      ),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: cs.primaryContainer,
                ),
                // Border lives in the FOREGROUND: a decoration border would
                // inset (pad) the child by its width, leaving a visible ring
                // of background between the photo and the border. Painted on
                // top instead, the photo runs edge-to-edge under it.
                foregroundDecoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: cs.primary.withValues(alpha: 0.35),
                    width: 2.5,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: imageUrl != null
                    ? AppNetworkImage(
                        imageUrl: imageUrl!,
                        fit: BoxFit.cover,
                        cacheWidth: 88,
                        errorWidget: (_, _, _) => _personFallback(cs),
                      )
                    : _personFallback(cs),
              ),
              if (verified)
                PositionedDirectional(
                  bottom: 0,
                  end: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: cs.secondary,
                      shape: BoxShape.circle,
                      border: Border.all(color: cs.surface, width: 2),
                    ),
                    child: Icon(Icons.check_rounded,
                        size: 14, color: cs.onSecondary),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            username,
            textAlign: TextAlign.center,
            style: tt.headlineSmall?.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (phone.isNotEmpty) ...[
            const SizedBox(height: 6),
            _ProfileInfoRow(icon: Icons.phone_outlined, text: phone),
          ],
          if (email.isNotEmpty) ...[
            const SizedBox(height: 4),
            _ProfileInfoRow(icon: Icons.mail_outline_rounded, text: email),
          ],
          if (address.isNotEmpty) ...[
            const SizedBox(height: 4),
            _ProfileInfoRow(
              icon: Icons.location_on_outlined,
              text: address,
              maxLines: 1,
            ),
          ],
        ],
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final int maxLines;

  const _ProfileInfoRow({
    required this.icon,
    required this.text,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 14, color: cs.onSurfaceVariant),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

Widget _personFallback(ColorScheme cs) => Container(
      color: cs.primaryContainer,
      alignment: Alignment.center,
      child: Icon(Icons.person_rounded, size: 40, color: cs.onPrimaryContainer),
    );
