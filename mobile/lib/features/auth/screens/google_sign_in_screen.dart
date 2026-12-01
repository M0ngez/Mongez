import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mongez/core/constants/api_constants.dart';
import 'package:mongez/core/di/services_locator.dart';
import 'package:mongez/core/network/api_service.dart';
import 'package:mongez/core/widgets/fade_slide_in.dart';
import 'package:mongez/features/auth/bloc/auth_cubit.dart';
import 'package:mongez/features/shared/notifications/presentation/cubit/notification_cubit.dart';
import 'package:mongez/features/worker/profile_setup/presentation/screens/complete_profile_screen.dart';
import 'package:mongez/features/worker/profile_setup/presentation/screens/pending_verification_screen.dart';
import 'package:mongez/core/routing/navigation_service.dart';
import 'package:mongez/generated/l10n.dart';
import 'package:mongez/core/widgets/logo.dart';
import 'package:mongez/main.dart' show fcmService;

class GoogleSignInScreen extends StatefulWidget {
  /// Tab of MainScreen to land on after login — lets the guest flow
  /// return to the screen where the user tapped "sign in".
  final int mainTabIndex;

  /// Runs right after MainScreen is pushed on a successful login with a
  /// completed profile (replay checkout, reopen a screen, toggle a
  /// favorite…). Not run for the complete-profile / pending-verification
  /// branches, which take over the flow.
  final VoidCallback? onLoggedIn;

  const GoogleSignInScreen({super.key, this.mainTabIndex = 0, this.onLoggedIn});

  @override
  State<GoogleSignInScreen> createState() => _GoogleSignInScreenState();
}

class _GoogleSignInScreenState extends State<GoogleSignInScreen> {
  late final GoogleSignIn _googleSignIn;

  @override
  void initState() {
    super.initState();
    final webClientId = ApiConstants.googleClientId;
    _googleSignIn = GoogleSignIn(
      scopes: ['email', 'profile'],
      clientId: kIsWeb ? (webClientId.isNotEmpty ? webClientId : null) : null,
      serverClientId: webClientId.isNotEmpty ? webClientId : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) async {
        if (state is AuthAuthenticated) {
          fcmService.attachNotificationCubit(context.read<NotificationCubit>());
          fcmService.initAfterLogin(getIt.get<ApiService>());
          final profileCompleted = state.auth.profileCompleted ?? false;
          final verificationStatus =
              state.auth.verificationStatus ?? 'verified';

          if (!profileCompleted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => CompleteProfileScreen(auth: state.auth),
              ),
            );
          } else if (verificationStatus == 'pending' ||
              verificationStatus == 'rejected') {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (_) => PendingVerificationScreen(auth: state.auth),
              ),
              (route) => false,
            );
          } else {
            await NavigationService.toMainScreen(
              context,
              state.auth,
              initialIndex: widget.mainTabIndex,
            );
            final afterLogin = widget.onLoggedIn;
            if (afterLogin != null && mounted) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                afterLogin();
              });
            }
          }
        } else if (state is AuthFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage),
              backgroundColor: cs.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          body: Stack(
            children: [
              /// Soft brand wash behind the hero area.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 320,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        cs.primary.withValues(alpha: 0.14),
                        cs.primary.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
              SafeArea(
                // Scrollable + intrinsic-height column: on small screens
                // or when the keyboard opens, the button stays reachable
                // instead of being pushed off-screen.
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(24),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight - 48,
                        ),
                        child: IntrinsicHeight(
                          child: Column(
                            children: [
                              const Spacer(),
                              FadeSlideIn(
                                offset: 20,
                                beginScale: 0.92,
                                child: Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: cs.surface,
                                    borderRadius: BorderRadius.circular(28),
                                    border: Border.all(color: cs.outline),
                                    boxShadow: [
                                      BoxShadow(
                                        color: cs.primary.withValues(
                                          alpha: 0.14,
                                        ),
                                        blurRadius: 28,
                                        offset: const Offset(0, 12),
                                      ),
                                    ],
                                  ),
                                  child: const Logo(),
                                ),
                              ),
                              const SizedBox(height: 28),
                              FadeSlideIn(
                                delay: const Duration(milliseconds: 120),
                                offset: 14,
                                child: Text(
                                  lang.welcomeToMongez,
                                  textAlign: TextAlign.center,
                                  style: tt.displaySmall?.copyWith(
                                    fontSize: 24,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              FadeSlideIn(
                                delay: const Duration(milliseconds: 200),
                                offset: 14,
                                child: Text(
                                  lang.signInToContinue,
                                  textAlign: TextAlign.center,
                                  style: tt.bodyLarge?.copyWith(
                                    color: tt.bodyMedium?.color,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              FadeSlideIn(
                                delay: const Duration(milliseconds: 300),
                                offset: 18,
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 250),
                                  switchInCurve: Curves.easeOutCubic,
                                  transitionBuilder: (child, animation) =>
                                      FadeTransition(
                                        opacity: animation,
                                        child: ScaleTransition(
                                          scale: Tween<double>(
                                            begin: 0.96,
                                            end: 1.0,
                                          ).animate(animation),
                                          child: child,
                                        ),
                                      ),
                                  child: state is AuthLoading
                                      ? const Center(
                                          key: ValueKey('login-spinner'),
                                          child: Padding(
                                            padding: EdgeInsets.symmetric(
                                              vertical: 14,
                                            ),
                                            child: CircularProgressIndicator(),
                                          ),
                                        )
                                      : SizedBox(
                                          key: const ValueKey('login-button'),
                                          width: double.infinity,
                                          height: 52,
                                          child: ElevatedButton.icon(
                                            onPressed: _handleGoogleSignIn,
                                            icon: Icon(
                                              Icons.g_mobiledata_rounded,
                                              size: 30,
                                              color: cs.error,
                                            ),
                                            label: Text(
                                              lang.signInWithGoogle,
                                              style: tt.titleMedium?.copyWith(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                                color: cs.onSurface,
                                              ),
                                            ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: cs.surface,
                                              foregroundColor: cs.onSurface,
                                              elevation: 0,
                                              shadowColor: cs.primary
                                                  .withValues(alpha: 0.25),
                                              side: BorderSide(
                                                color: cs.outline,
                                                width: 1.4,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                            ),
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(height: 32),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleGoogleSignIn() async {
    try {
      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      if (account == null) return;

      final GoogleSignInAuthentication auth = await account.authentication;
      final String? idToken = auth.idToken;

      if (!mounted) return;
      if (idToken != null) {
        context.read<AuthCubit>().signInWithGoogle(idToken: idToken);
      }
    } catch (error) {
      debugPrint('[AUTH] Google sign-in failed: $error');
      if (!mounted) return;
      final lang = S.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lang.googleSignInFailed),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
