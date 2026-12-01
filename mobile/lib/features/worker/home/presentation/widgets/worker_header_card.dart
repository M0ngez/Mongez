import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mongez/core/di/services_locator.dart';
import 'package:mongez/core/theme/app_colors.dart';
import 'package:mongez/core/widgets/app_network_image.dart';
import 'package:mongez/features/client/address/data/repositories/address_repository.dart';
import 'package:mongez/features/shared/profile/presentation/cubit/profile_cubit.dart';
import 'package:mongez/features/worker/home/presentation/cubit/worker_stats_cubit.dart';
import 'package:mongez/generated/l10n.dart';

class WorkerHeaderCard extends StatefulWidget {
  const WorkerHeaderCard({super.key});

  @override
  State<WorkerHeaderCard> createState() => _WorkerHeaderCardState();
}

class _WorkerHeaderCardState extends State<WorkerHeaderCard> {
  late final AddressRepository _addressRepo;

  @override
  void initState() {
    super.initState();
    _addressRepo = getIt<AddressRepository>();
    _addressRepo.load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final lang = S.of(context);

    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (ctx, profileState) {
        final profile =
            profileState is ProfileSuccess ? profileState.profile : null;
        final displayName = profile?.displayName ?? profile?.username ?? '';
        final governorate = profile?.governorateLabel ?? '';
        final city = profile?.city ?? '';
        final locationParts = [
          if (governorate.isNotEmpty) governorate,
          if (city.isNotEmpty) city,
        ];

        return BlocBuilder<WorkerStatsCubit, WorkerStatsState>(
          builder: (ctx, statsState) {
            final stats = statsState is WorkerStatsSuccess ? statsState.stats : null;

            return ListenableBuilder(
              listenable: _addressRepo,
              builder: (ctx, _) {
                // Prefer the address the user marked as default in My
                // Addresses; fall back to the profile governorate/city.
                final defaultAddress = _addressRepo.defaultAddress;
                final savedLocation = defaultAddress?.shortAddress ?? '';
                final locationText = savedLocation.isNotEmpty
                    ? savedLocation
                    : locationParts.join(' · ');

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(18),
                boxShadow: theme.brightness == Brightness.light
                    ? AppShadows.card
                    : AppShadows.cardDark,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Avatar with initial fallback — existing profile
                      // data only, no new endpoint.
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: cs.primaryContainer,
                            child: ClipOval(
                              child: (profile?.profileImage?.isNotEmpty ?? false)
                                  ? AppNetworkImage(
                                      imageUrl: profile!.profileImage!,
                                      width: 52,
                                      height: 52,
                                      cacheWidth: 52,
                                      errorWidget: (_, _, _) => Icon(
                                        Icons.person_rounded,
                                        size: 28,
                                        color: cs.primary,
                                      ),
                                    )
                                  : Icon(
                                      Icons.person_rounded,
                                      size: 28,
                                      color: cs.primary,
                                    ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lang.welcomeBack,
                              style: tt.labelMedium?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              displayName,
                              style: tt.headlineSmall?.copyWith(
                                color: cs.onSurface,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            // Role line — profession (ar preferred, en
                            // fallback) straight from the stats payload.
                            if (stats != null &&
                                (stats.professionAr.isNotEmpty ||
                                    stats.profession.isNotEmpty)) ...[
                              const SizedBox(height: 2),
                              Text(
                                stats.professionAr.isNotEmpty
                                    ? stats.professionAr
                                    : stats.profession,
                                style: tt.bodySmall?.copyWith(
                                  color: cs.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                            if (locationText.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on_outlined,
                                    size: 15,
                                    color: cs.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      locationText,
                                      style: tt.bodySmall?.copyWith(
                                        color: cs.onSurfaceVariant,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (stats?.isVerified ?? false)
                        Container(
                          margin: const EdgeInsetsDirectional.only(start: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.verified_rounded,
                                  size: 14, color: AppColors.success),
                              const SizedBox(width: 4),
                              Text(
                                lang.verified,
                                style: tt.labelSmall?.copyWith(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                 ],
               ),
             );
                },
            );
          },
        );
      },
    );
  }
}
