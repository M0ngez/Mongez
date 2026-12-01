import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mongez/core/routing/navigation_service.dart';
import 'package:mongez/core/session/guest_session.dart';
import 'package:mongez/core/widgets/guest_empty_state.dart';
import 'package:mongez/core/widgets/custom_nav_bar.dart';
import 'package:mongez/features/client/home/presentation/screens/details_view.dart';
import 'package:mongez/features/client/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:mongez/features/client/home/presentation/widgets/service_card.dart';
import 'package:mongez/generated/l10n.dart';
import 'package:mongez/core/widgets/custom_app_bar.dart';
import 'package:mongez/core/widgets/skeletons/skeleton_service_card.dart';

class FavoiriteScreen extends StatelessWidget {
  const FavoiriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: CustomAppBar(title: lang.favorites, showBackButton: false),
      backgroundColor: theme.scaffoldBackgroundColor,
      body: GuestSession.isGuest
          ? GuestEmptyState(
              icon: Icons.favorite_border_rounded,
              message: lang.signInToViewData,
              onLogin: () =>
                  NavigationService.requireLogin(context, mainTabIndex: 1),
            )
          : BlocBuilder<FavoritesCubit, FavoritesState>(
              builder: (context, state) {
                final cs = theme.colorScheme;
                final tt = theme.textTheme;
                if (state is FavoritesLoading) {
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    itemCount: 3,
                    itemBuilder: (context, index) => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: SkeletonServiceCard(),
                    ),
                  );
                }
                if (state is FavoritesSuccess && state.favorites.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.favorite_border_rounded,
                            size: 44,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(lang.noFavorites, style: tt.titleMedium),
                      ],
                    ),
                  );
                }
                if (state is FavoritesFailure) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        state.errorMessage,
                        textAlign: TextAlign.center,
                        style: tt.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  );
                }
                if (state is FavoritesSuccess) {
                  final favorites = state.favorites;
                  return ListView.builder(
                    // Trailing clearance so the last favorite can scroll above
                    // the floating nav bar (extendBody overlay).
                    padding: EdgeInsets.fromLTRB(
                      20,
                      8,
                      20,
                      8 + CustomNavBar.clearanceOf(context),
                    ),
                    itemCount: favorites.length,
                    itemBuilder: (context, index) {
                      final fav = favorites[index];
                      final worker = fav.workerInfo;
                      if (worker == null) return const SizedBox();
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailsView(
                                  worker: worker,
                                  isCustomer: true,
                                ),
                              ),
                            );
                          },
                          child: ServiceCard(worker: worker, isCustomer: true),
                        ),
                      );
                    },
                  );
                }
                return const SizedBox();
              },
            ),
    );
  }
}
