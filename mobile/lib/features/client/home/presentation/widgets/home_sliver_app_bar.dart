import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mongez/core/di/services_locator.dart';
import 'package:mongez/features/auth/models/user.dart';
import 'package:mongez/features/client/address/data/repositories/address_repository.dart';
import 'package:mongez/features/shared/notifications/presentation/cubit/notification_cubit.dart';
import 'package:mongez/features/shared/notifications/presentation/screens/notification_screen.dart';
import 'package:mongez/core/widgets/app_network_image.dart';
import 'package:mongez/generated/l10n.dart';

class CustomSliverAppBarHome extends StatefulWidget {
  final User user;
  final bool isCustomer;
  const CustomSliverAppBarHome({
    super.key,
    required this.user,
    this.isCustomer = true,
  });

  @override
  State<CustomSliverAppBarHome> createState() => _CustomSliverAppBarHomeState();
}

class _CustomSliverAppBarHomeState extends State<CustomSliverAppBarHome> {
  late final AddressRepository _addressRepo;

  @override
  void initState() {
    super.initState();
    _addressRepo = getIt<AddressRepository>();
    _addressRepo.load();
  }

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final user = widget.user;

    final displayName = user.nameFor(locale).isNotEmpty
        ? user.nameFor(locale)
        : (user.username ?? '');
    final fallbackLocation = user.locationLabel();

    return ListenableBuilder(
      listenable: _addressRepo,
      builder: (context, _) {
        final defaultAddress = _addressRepo.defaultAddress;
        final location = defaultAddress != null &&
                defaultAddress.shortAddress.isNotEmpty
            ? defaultAddress.shortAddress
            : fallbackLocation;

        return SliverAppBar(
          backgroundColor: theme.scaffoldBackgroundColor,
          surfaceTintColor: Colors.transparent,
          pinned: false,
          floating: true,
          snap: true,
          elevation: 0,
          scrolledUnderElevation: 0,
          toolbarHeight: 112,
          automaticallyImplyLeading: false,
          titleSpacing: 0,
          title: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top row: location chip on the start, notification bell on the end.
                Row(
                  children: [
                    if (location.isNotEmpty)
                      _LocationChip(location: location)
                    else
                      const SizedBox.shrink(),
                    const Spacer(),
                    const _NotificationBell(),
                  ],
                ),
                const SizedBox(height: 12),
                // Greeting block + avatar with a primary-tinted ring.
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            lang.hello(displayName),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tt.headlineMedium?.copyWith(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (location.isEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tt.bodyMedium?.copyWith(
                                color: cs.onSurface.withValues(alpha: 0.55),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _Avatar(
                      imageUrl: user.profileImage,
                      fallbackInitial: displayName,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LocationChip extends StatelessWidget {
  final String location;
  const _LocationChip({required this.location});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

    return Container(
      constraints: const BoxConstraints(maxWidth: 200),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: cs.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.location_on_rounded, size: 16, color: cs.primary),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              location,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tt.labelMedium?.copyWith(
                color: cs.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String? imageUrl;
  final String? fallbackInitial;
  const _Avatar({this.imageUrl, this.fallbackInitial});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final initial = (fallbackInitial?.isNotEmpty ?? false)
        ? fallbackInitial![0].toUpperCase()
        : '?';

    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        shape: BoxShape.circle,
      ),
      // Foreground border so the photo fills the circle edge-to-edge
      // (a decoration border pads the child and leaves a ring) —
      // styled as a soft primary-tinted ring.
      foregroundDecoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: cs.primary.withValues(alpha: 0.45),
          width: 2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: imageUrl != null
          ? AppNetworkImage(
              imageUrl: imageUrl!,
              fit: BoxFit.cover,
              cacheWidth: 50,
              placeholder: (_, _) => _initialBadge(cs, initial),
              errorWidget: (_, _, _) => _initialBadge(cs, initial),
            )
          : _initialBadge(cs, initial),
    );
  }

  Widget _initialBadge(ColorScheme cs, String initial) => Center(
    child: Text(
      initial,
      style: TextStyle(
        color: cs.onPrimaryContainer,
        fontWeight: FontWeight.w700,
        fontSize: 17,
      ),
    ),
  );
}

class _NotificationBell extends StatelessWidget {
  const _NotificationBell();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return BlocBuilder<NotificationCubit, NotificationState>(
      builder: (context, state) {
        final unread = context.watch<NotificationCubit>().unreadCount;
        return Material(
          color: cs.surfaceContainerHighest,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationScreen()),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Badge(
                isLabelVisible: unread > 0,
                label: Text('$unread', style: const TextStyle(fontSize: 10)),
                child: Icon(
                  Icons.notifications_outlined,
                  size: 22,
                  color: cs.onSurface,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
