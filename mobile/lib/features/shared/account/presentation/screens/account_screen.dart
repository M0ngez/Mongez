import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mongez/core/di/services_locator.dart';
import 'package:mongez/core/routing/navigation_service.dart';
import 'package:mongez/core/session/guest_session.dart';
import 'package:mongez/core/widgets/custom_app_bar.dart';
import 'package:mongez/core/widgets/custom_nav_bar.dart';
import 'package:mongez/core/widgets/guest_empty_state.dart';
import 'package:mongez/features/client/address/data/repositories/address_repository.dart';
import 'package:mongez/features/client/address/presentation/screens/addresses_screen.dart';
import 'package:mongez/features/shared/account/presentation/widgets/account_profile_card.dart';
import 'package:mongez/features/shared/account/presentation/widgets/account_stat_tile.dart';
import 'package:mongez/features/shared/account/presentation/widgets/account_tile.dart';
import 'package:mongez/features/shared/profile/presentation/cubit/profile_cubit.dart';
import 'package:mongez/features/shared/profile/presentation/screens/edit_profile_screen.dart';
import 'package:mongez/features/shared/settings/presentation/screens/settings_screen.dart';
import 'package:mongez/features/worker/profile_setup/presentation/screens/add_service_screen.dart';
import 'package:mongez/features/worker/home/presentation/screens/worker_reviews_screen.dart';
import 'package:mongez/generated/l10n.dart';

class AccountScreen extends StatefulWidget {
  final bool isCustomer;

  const AccountScreen({super.key, required this.isCustomer});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  late final AddressRepository _addressRepo;

  @override
  void initState() {
    super.initState();
    _addressRepo = getIt<AddressRepository>();
    _addressRepo.load();
  }

  Future<void> _openAddresses() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SavedAddressPage()),
    );
    _addressRepo.invalidate();
  }

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: CustomAppBar(title: lang.account, showBackButton: false),
      backgroundColor: theme.scaffoldBackgroundColor,
      body: ListenableBuilder(
        listenable: _addressRepo,
        builder: (context, _) {
          final defaultAddress = _addressRepo.defaultAddress;
          return BlocBuilder<ProfileCubit, ProfileState>(
            builder: (context, state) {
              final profile = state is ProfileSuccess ? state.profile : null;
              final profileAddress = [
                if ((profile?.governorateLabel ?? '').isNotEmpty)
                  profile!.governorateLabel!,
                if ((profile?.city ?? '').isNotEmpty) profile!.city!,
                if ((profile?.address ?? '').isNotEmpty) profile!.address,
              ].join(' · ');
              final address =
                  defaultAddress != null &&
                      defaultAddress.displayAddress.isNotEmpty
                  ? defaultAddress.displayAddress
                  : profileAddress;
              if (GuestSession.isGuest) {
                return ListView(
                  // Trailing clearance so the last tile can scroll above
                  // the floating nav bar (extendBody overlay).
                  padding: EdgeInsets.fromLTRB(
                    20,
                    8,
                    20,
                    24 + CustomNavBar.clearanceOf(context),
                  ),
                  children: [
                    GuestEmptyState(
                      icon: Icons.person_outline_rounded,
                      message: lang.signInToViewProfile,
                      onLogin: () => NavigationService.requireLogin(
                        context,
                        mainTabIndex: 3,
                      ),
                    ),
                    _SectionLabel(lang.settings),
                    AccountTile(
                      icon: Icons.settings_outlined,
                      title: lang.settings,
                      subtitle: lang.settingsDesc,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SettingsScreen(),
                        ),
                      ),
                    ),
                  ],
                );
              }
              return ListView(
                // Trailing clearance so the last tile (Log Out) can
                // scroll clear above the floating nav bar — without it
                // the final tile sits hidden behind the bar at full
                // scroll (extendBody overlay).
                padding: EdgeInsets.fromLTRB(
                  20,
                  8,
                  20,
                  24 + CustomNavBar.clearanceOf(context),
                ),
                children: [
                  GestureDetector(
                    onTap: profile == null
                        ? null
                        : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  EditProfileScreen(profile: profile),
                            ),
                          ),
                    child: AccountProfileCard(
                      username:
                          profile?.displayName ?? profile?.username ?? '...',
                      phone: profile?.phone ?? '',
                      address: address,
                      imageUrl: profile?.profileImage,
                      email: profile?.email ?? '',
                      verified: profile?.verificationStatus == 'verified',
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (!widget.isCustomer) ...[
                    _SectionLabel(lang.ratings),
                    AccountStatTile(
                      rating: profile?.averageRating ?? 0,
                      jobs: profile?.completedJobs ?? 0,
                      label: lang.ratings,
                      onTap: profile == null
                          ? null
                          : () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    WorkerReviewsScreen(workerId: profile.id),
                              ),
                            ),
                    ),
                    const SizedBox(height: 8),
                    AccountTile(
                      icon: Icons.edit_note_rounded,
                      title: lang.editService,
                      subtitle: lang.editServiceDesc,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const AddServiceScreen(isEditMode: true),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  AccountTile(
                    icon: Icons.location_on_outlined,
                    title: lang.addresses,
                    subtitle: lang.addressesDesc,
                    onTap: _openAddresses,
                  ),
                  _SectionLabel(lang.settings),
                  AccountTile(
                    icon: Icons.settings_outlined,
                    title: lang.settings,
                    subtitle: lang.settingsDesc,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _LogoutTile(
                    label: lang.logout,
                    onTap: () => _confirmLogout(context, lang, cs),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  void _confirmLogout(BuildContext context, S lang, ColorScheme cs) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(lang.logout),
        content: Text(lang.logoutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(lang.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              NavigationService.logout(context);
            },
            child: Text(
              lang.logout,
              style: TextStyle(color: cs.error, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small tertiary group header above each block of tiles —
/// the premium "sectioned settings" language.
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: Text(
        text,
        style: tt.labelMedium?.copyWith(
          color: cs.onSurfaceVariant,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

/// Full-width danger row that opens the logout confirmation dialog.
class _LogoutTile extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _LogoutTile({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Material(
      color: cs.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: cs.error.withValues(alpha: 0.35),
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.logout_rounded, color: cs.error, size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: tt.titleMedium?.copyWith(
                  color: cs.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
