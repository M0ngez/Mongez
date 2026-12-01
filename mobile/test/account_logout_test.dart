import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mongez/core/di/services_locator.dart';
import 'package:mongez/core/theme/app_themes.dart';
import 'package:mongez/core/widgets/custom_nav_bar.dart';
import 'package:mongez/features/auth/bloc/auth_cubit.dart';
import 'package:mongez/features/auth/repos/auth_repository.dart';
import 'package:mongez/features/auth/screens/google_sign_in_screen.dart';
import 'package:mongez/features/client/favorites/domain/favorites_repository.dart';
import 'package:mongez/features/client/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:mongez/features/client/home/data/repositories/home_repo.dart';
import 'package:mongez/features/client/home/presentation/cubit/categories_cubit.dart';
import 'package:mongez/features/client/home/presentation/cubit/workers_cubit.dart';
import 'package:mongez/features/client/order/domain/order_repository.dart';
import 'package:mongez/features/client/order/presentation/cubit/checkout_cubit.dart';
import 'package:mongez/features/client/order/presentation/cubit/customer_orders_cubit.dart';
import 'package:mongez/features/shared/account/presentation/screens/account_screen.dart';
import 'package:mongez/features/shared/notifications/domain/notification_repository.dart';
import 'package:mongez/features/shared/notifications/presentation/cubit/notification_cubit.dart';
import 'package:mongez/features/shared/profile/domain/profile_repository.dart';
import 'package:mongez/features/shared/profile/presentation/cubit/profile_cubit.dart';
import 'package:mongez/features/shared/unread/presentation/cubit/unread_counts_cubit.dart';
import 'package:mongez/features/shared/workers/domain/worker_repository.dart';
import 'package:mongez/features/worker/home/presentation/cubit/worker_stats_cubit.dart';
import 'package:mongez/features/worker/profile_setup/presentation/cubit/create_worker_profile_cubit.dart';
import 'package:mongez/features/worker/requests/presentation/cubit/job_history_cubit.dart';
import 'package:mongez/features/worker/requests/presentation/cubit/technician_orders_cubit.dart';
import 'package:mongez/generated/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    await getIt.reset();
    setup();
    SharedPreferences.setMockInitialValues({});
    // The real logout calls GoogleSignIn().signOut(). Let the method
    // channel answer immediately so the async flow can reach navigation.
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/google_sign_in'),
      (call) async => null,
    );
    // PrefHelper.clearAll() deletes the token via flutter_secure_storage.
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (call) async => null,
    );
  });

  testWidgets('worker account screen: Log Out is reachable, confirms, and '
      'runs the real logout flow', (tester) async {
    await S.load(const Locale('ar'));

    // Mirrors MyApp's providers so NavigationService.logout can reset
    // every cubit it touches — same wiring the app ships with.
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) =>
                AuthCubit(authRepository: getIt.get<AuthRepository>()),
          ),
          BlocProvider(
            create: (_) => CategoriesCubit(homeRepo: getIt.get<HomeRepo>()),
          ),
          BlocProvider(
            create: (_) =>
                WorkersCubit(workerRepository: getIt.get<WorkerRepository>()),
          ),
          BlocProvider(
            create: (_) =>
                ProfileCubit(profileRepository: getIt.get<ProfileRepository>()),
          ),
          BlocProvider(
            create: (_) => CustomerOrdersCubit(
              orderRepository: getIt.get<OrderRepository>(),
            ),
          ),
          BlocProvider(
            create: (_) => TechnicianOrdersCubit(
              orderRepository: getIt.get<OrderRepository>(),
            ),
          ),
          BlocProvider(
            create: (_) =>
                JobHistoryCubit(orderRepository: getIt.get<OrderRepository>()),
          ),
          BlocProvider(
            create: (_) =>
                CheckoutCubit(orderRepository: getIt.get<OrderRepository>()),
          ),
          BlocProvider(
            create: (_) => FavoritesCubit(
              favoritesRepository: getIt.get<FavoritesRepository>(),
            ),
          ),
          BlocProvider(
            create: (_) => CreateWorkerProfileCubit(
              workerRepository: getIt.get<WorkerRepository>(),
            ),
          ),
          BlocProvider(
            create: (_) => WorkerStatsCubit(
              workerRepository: getIt.get<WorkerRepository>(),
            ),
          ),
          BlocProvider(
            create: (_) => NotificationCubit(
              notificationRepository: getIt.get<NotificationRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => UnreadCountsCubit(
              notificationCubit: context.read<NotificationCubit>(),
              technicianOrdersCubit: context.read<TechnicianOrdersCubit>(),
              profileCubit: context.read<ProfileCubit>(),
              favoritesCubit: context.read<FavoritesCubit>(),
            ),
          ),
        ],
        child: MaterialApp(
          theme: AppThemes.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          // Same integration as production: extendBody + floating bar,
          // so the end-of-list clearance is really exercised.
          home: Scaffold(
            extendBody: true,
            body: const AccountScreen(isCustomer: false),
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
                NavItem(
                  label: 'حسابي',
                  iconPath: 'assets/images/user icon.png',
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // 1) Log Out lives at the end of the WORKER account list and must
    //    scroll CLEAR ABOVE the floating bar — with the old missing
    //    clearance it sat fully hidden behind the pill here.
    await tester.drag(find.byType(ListView), const Offset(0, -3000));
    await tester.pumpAndSettle();

    final logoutTile = find.text(S.current.logout);
    expect(logoutTile, findsOneWidget);
    final navTop = tester.getRect(find.byType(CustomNavBar)).top;
    expect(tester.getRect(logoutTile).bottom, lessThanOrEqualTo(navTop));

    // 2) Tapping opens the confirmation dialog — the real wiring from
    //    the tile to _confirmLogout.
    await tester.tap(logoutTile);
    await tester.pumpAndSettle();
    expect(find.text(S.current.logoutConfirm), findsOneWidget);

    // 3) Confirming runs the app's pre-existing NavigationService.logout
    //    (reset cubits → Google signOut → clear prefs → navigate) and
    //    lands on the sign-in screen.
    await tester.tap(find.widgetWithText(TextButton, S.current.logout));
    // logout() awaits Google sign-out + shared-prefs clearing before it
    // pushes the sign-in route; give those real async gaps time to finish.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(GoogleSignInScreen), findsOneWidget);
  });
}
