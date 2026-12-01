import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mongez/core/di/services_locator.dart';
import 'package:mongez/core/theme/app_themes.dart';
import 'package:mongez/core/widgets/custom_nav_bar.dart';
import 'package:mongez/features/shared/account/presentation/screens/account_screen.dart';
import 'package:mongez/features/shared/notifications/domain/notification_repository.dart';
import 'package:mongez/features/shared/notifications/presentation/cubit/notification_cubit.dart';
import 'package:mongez/features/shared/profile/domain/profile_repository.dart';
import 'package:mongez/features/shared/profile/presentation/cubit/profile_cubit.dart';
import 'package:mongez/generated/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Regression sweep for the floating-bar overlap question: on every
/// viewport we test, the last tile (Log Out) must be scrollable clear of
/// the pill AND remain tappable (no transparent overlay swallowing taps).
void main() {
  setUpAll(() async {
    await getIt.reset();
    setup();
    SharedPreferences.setMockInitialValues({});
    await S.load(const Locale('ar'));
  });

  Future<void> setViewport(
    WidgetTester tester,
    Size size, {
    double bottomInset = 0,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.view.padding = FakeViewPadding(bottom: bottomInset);
    tester.view.viewPadding = FakeViewPadding(bottom: bottomInset);
    addTearDown(() {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = FakeViewPadding();
      tester.view.viewPadding = FakeViewPadding();
    });
  }

  Widget app({required bool isCustomer, required ThemeData theme}) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              ProfileCubit(profileRepository: getIt.get<ProfileRepository>()),
        ),
        // CustomAppBar shows the notification badge even on Account.
        BlocProvider(
          create: (_) => NotificationCubit(
            notificationRepository: getIt.get<NotificationRepository>(),
          ),
        ),
      ],
      child: MaterialApp(
        theme: theme,
        locale: const Locale('ar'),
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,
        // Mirrors MainScreen: body extends under the floating bar.
        home: Scaffold(
          extendBody: true,
          body: AccountScreen(isCustomer: isCustomer),
          bottomNavigationBar: CustomNavBar(
            currentIndex: 3,
            onTap: (_) {},
            elements: const [
              NavItem(
                label: 'الرئيسية',
                iconPath: 'assets/images/home icon.png',
              ),
              NavItem(
                label: 'المفضلة',
                iconPath: 'assets/images/saved icon.png',
              ),
              NavItem(
                label: 'الطلبات',
                iconPath: 'assets/images/shopping-cart.png',
              ),
              NavItem(label: 'حسابي', iconPath: 'assets/images/user icon.png'),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> checkLogoutVisibleAndTappable(
    WidgetTester tester, {
    required bool isCustomer,
    required ThemeData theme,
  }) async {
    await tester.pumpWidget(app(isCustomer: isCustomer, theme: theme));
    await tester.pumpAndSettle();

    // Scroll the account list all the way down.
    await tester.drag(find.byType(ListView), const Offset(0, -4000));
    await tester.pumpAndSettle();

    final logout = find.text(S.current.logout);
    expect(logout, findsOneWidget, reason: 'Log Out tile must exist');

    final logoutRect = tester.getRect(logout);
    final navRect = tester.getRect(find.byType(CustomNavBar));
    expect(
      logoutRect.bottom,
      lessThanOrEqualTo(navRect.top),
      reason:
          'Log Out must sit ABOVE the floating pill, not under it: '
          'logout=${logoutRect.bottom}, navTop=${navRect.top}',
    );
    debugPrint(
      '${isCustomer ? "customer" : "technician"} ${theme.brightness}: '
      'logoutBottom=${logoutRect.bottom.toStringAsFixed(1)} '
      'navTop=${navRect.top.toStringAsFixed(1)}',
    );

    // Hit-test proof: tapping the visible label opens the confirmation
    // dialog, i.e. no overlay (nav bar / badge) intercepted the pointer.
    await tester.tap(logout);
    await tester.pumpAndSettle();
    expect(find.text(S.current.logoutConfirm), findsOneWidget);

    // The repository's first network call schedules PrefHelper's 3s token
    // read; flush it so the test framework doesn't finish with a timer.
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  }

  for (final viewport in [
    const Size(320, 568), // small legacy phone
    const Size(360, 640), // common Android
    const Size(390, 844), // modern phone
  ]) {
    testWidgets(
      'technician logout is clear of the nav bar at ${viewport.width}x'
      '${viewport.height}',
      (tester) async {
        await setViewport(tester, viewport);
        await checkLogoutVisibleAndTappable(
          tester,
          isCustomer: false,
          theme: AppThemes.lightTheme,
        );
      },
    );
  }

  testWidgets('technician logout stays clear with a 34px gesture inset', (
    tester,
  ) async {
    await setViewport(tester, const Size(390, 844), bottomInset: 34);
    await checkLogoutVisibleAndTappable(
      tester,
      isCustomer: false,
      theme: AppThemes.lightTheme,
    );
  });

  testWidgets('technician logout stays clear in dark mode', (tester) async {
    await setViewport(tester, const Size(360, 640));
    await checkLogoutVisibleAndTappable(
      tester,
      isCustomer: false,
      theme: AppThemes.darkTheme,
    );
  });

  testWidgets('customer logout is also clear of the floating bar', (
    tester,
  ) async {
    await setViewport(tester, const Size(320, 568));
    await checkLogoutVisibleAndTappable(
      tester,
      isCustomer: true,
      theme: AppThemes.lightTheme,
    );
  });
}
