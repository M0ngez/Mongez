import 'dart:developer' as developer;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mongez/core/di/services_locator.dart';
import 'package:mongez/core/locale/localization_cubit.dart';
import 'package:mongez/core/network/api_service.dart';
import 'package:mongez/core/routing/navigation_service.dart';
import 'package:mongez/core/session/guest_session.dart';
import 'package:mongez/core/theme/app_colors.dart';
import 'package:mongez/core/theme/theme_cubit.dart';
import 'package:mongez/generated/l10n.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  /// Armed the moment the deletion link is handed to the browser.
  ///
  /// It has to be process-wide rather than per-State: Android routinely
  /// rebuilds this screen while the confirmation page is open, and only
  /// the backend knows whether the account is actually gone. Cleared on
  /// the successful sign-out, so the probe stops once it has done its job.
  static bool _deletionArmed = false;

  /// Keeps two overlapping resumes from firing the probe at once.
  static bool _verifying = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // A `resumed`-only check misses the case where the activity was
    // rebuilt while the browser was in front.
    if (_deletionArmed) _verifySession();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _deletionArmed) {
      _verifySession();
    }
  }

  /// Re-reads `users/me/` to see whether this session still has an owner.
  ///
  /// A plain token expiry is not handled here: DioClient's 401 handler
  /// refreshes and replays first, so a rejection that actually reaches us
  /// means the refresh failed too — the account is gone. 401 and 403 are
  /// both accepted because the backend test asserts exactly those two
  /// against a post-deletion token: DRF reports the failed authentication
  /// as 401, but a user who somehow authenticates is turned away by
  /// MyProfileView's IsProfileCompleted as 403.
  Future<void> _verifySession() async {
    if (_verifying) return;
    _verifying = true;
    try {
      await getIt.get<ApiService>().get(endPoint: 'users/me/');
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 401 || code == 403) await _signOutAfterDeletion();
    } catch (_) {
      // Transient failure: stay armed and re-check on the next resume.
    } finally {
      _verifying = false;
    }
  }

  Future<void> _signOutAfterDeletion() async {
    if (!mounted) return;
    final lang = S.of(context);
    final messenger = ScaffoldMessenger.of(context);

    _deletionArmed = false;
    await NavigationService.logout(context);
    // The messenger belongs to MaterialApp, not this screen, so it is
    // still valid after logout popped everything.
    messenger.showSnackBar(SnackBar(content: Text(lang.deleteAccountDone)));
  }

  /// Mint a single-use deletion link and hand it to the browser.
  ///
  /// The website has no client login, so the confirmation step (the list of
  /// what is removed plus the "this is permanent" checkbox) happens there —
  /// this just opens it, then arms the probe that signs us out when the
  /// account is really gone. A 409 means the account still has work in
  /// flight, which the user needs as a count rather than a generic failure.
  Future<void> _openDeletionPage() async {
    final lang = S.of(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      final data = await getIt.get<ApiService>().post(
            endPoint: 'auth/deletion-token/',
            body: const <String, dynamic>{},
          );

      final url = data['url'];
      if (url is! String || url.isEmpty) {
        throw const FormatException('deletion token response has no url');
      }

      await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      _deletionArmed = true;
    } on DioException catch (e) {
      final body = e.response?.data;
      final active = body is Map ? body['active_orders'] : null;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            active is int
                ? lang.deleteAccountActiveOrders(active)
                : lang.deleteAccountFailed,
          ),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(lang.deleteAccountFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        context.watch<ThemeCubit>().state.themeMode == ThemeMode.dark;
    final currentLocale = context
        .watch<LocalizationCubit>()
        .state
        .locale
        .languageCode;

    final lang = S.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(lang.settings)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          _SettingsTile(
            icon: isDark ? Icons.dark_mode : Icons.light_mode,
            title: lang.darkMode,
            trailing: Switch(
              value: isDark,
              onChanged: (value) {
                context.read<ThemeCubit>().setTheme(value);
              },
            ),
          ),
          const SizedBox(height: 12),
          _SettingsTile(
            icon: Icons.language,
            title: lang.language,
            trailing: DropdownButton<String>(
              value: currentLocale,
              underline: const SizedBox(),
              style: tt.titleMedium?.copyWith(color: cs.onSurface),
              items: [
                DropdownMenuItem(value: 'ar', child: Text(lang.arabic)),
                DropdownMenuItem(value: 'en', child: Text(lang.english)),
              ],
              onChanged: (value) {
                if (value != null) {
                  context.read<LocalizationCubit>().changeLanguage(value);
                  _syncLanguage(value);
                }
              },
            ),
          ),
          const SizedBox(height: 12),
          _SettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: lang.privacyPolicy,
            onTap: () => launchUrl(
              Uri.parse('https://mongez-psi.vercel.app/privacy'),
              mode: LaunchMode.externalApplication,
            ),
          ),
          // Destructive, and meaningless for a guest session — last row,
          // below the informational links.
          if (!GuestSession.isGuest) ...[
            const SizedBox(height: 12),
            _SettingsTile(
              icon: Icons.delete_forever_outlined,
              title: lang.deleteAccount,
              tint: cs.error,
              onTap: _openDeletionPage,
            ),
          ],
        ],
      ),
    );
  }
}

/// One premium settings row: soft-tinted icon circle + label + trailing
/// control/chevron, on a themed surface card.
class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final Color? tint;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.trailing,
    this.tint,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;
    final color = tint ?? cs.primary;

    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: isDark ? AppShadows.cardDark : AppShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: tt.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: tint,
                    ),
                  ),
                ),
                trailing ??
                    Icon(
                       Icons.chevron_right_rounded,
                      color: color.withValues(alpha: 0.6),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void _syncLanguage(String langCode) {
  if (GuestSession.isGuest) return;
  try {
    getIt.get<ApiService>().patch(
      endPoint: 'users/me/',
      body: {'language': langCode},
    ).catchError((Object e) {
      developer.log('Sync language failed: $e', name: 'Settings');
      return <String, dynamic>{};
    });
  } catch (e) {
    developer.log('Sync language failed: $e', name: 'Settings');
  }
}
