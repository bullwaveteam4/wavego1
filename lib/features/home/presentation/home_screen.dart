import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/skeletons.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/models/location_model.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../../booking/presentation/providers/booking_provider.dart';
import '../../notifications/presentation/providers/notification_provider.dart';
import 'providers/home_providers.dart';

/// WaveGo brand palette for the "fluid urban mobility" home experience.
/// Kept local to this screen so the rest of the app's theme is untouched.
class _Wave {
  _Wave._();
  static const Color blue = Color(0xFF0077BE); // primary container / accent
  static const Color deepBlue = Color(0xFF005E97); // primary
  static const Color glassPeach = Color(0xFFFED9B8); // glass-peach tint
  static const Color onSurface = Color(0xFF1C1B1B);
  static const Color onSurfaceVariant = Color(0xFF404751);
}

/// A single selectable ride option shown in the "Choose your ride" rail.
class _RideOption {
  const _RideOption(this.label, this.icon, this.category);
  final String label;
  final IconData icon;
  final RideCategory category;
}

const List<_RideOption> _rideOptions = <_RideOption>[
  _RideOption('Bike', Icons.pedal_bike_rounded, RideCategory.bike),
  _RideOption('WaveGo Car', Icons.directions_car_rounded, RideCategory.mini),
  _RideOption('Rickshaw', Icons.electric_rickshaw_rounded, RideCategory.auto),
  _RideOption('Sedan', Icons.airline_seat_recline_normal_rounded,
      RideCategory.sedan),
  _RideOption('SUV', Icons.airport_shuttle_rounded, RideCategory.suv),
  _RideOption('Premium', Icons.local_taxi_rounded, RideCategory.premium),
];

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  RideCategory _selected = RideCategory.mini;

  void _startBooking(
    BuildContext context, {
    RideCategory? category,
    PlaceModel? destination,
  }) {
    final BookingNotifier notifier = ref.read(bookingProvider.notifier);
    notifier.reset();
    notifier.setPickup(ref.read(currentLocationProvider));
    if (category != null) notifier.selectCategory(category);
    if (destination != null) notifier.setDestination(destination);
    context.push(AppRoutes.booking);
  }

  @override
  Widget build(BuildContext context) {
    final String name =
        ref.watch(authProvider).user?.name.split(' ').first ?? 'there';
    final String? photoUrl = ref.watch(authProvider).user?.photoUrl;
    final int unread = ref.watch(unreadCountProvider);
    final PlaceModel current = ref.watch(currentLocationProvider);
    final double topInset = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: const Color(0xFFFCF9F8),
      drawer: _WaveDrawer(name: name, photoUrl: photoUrl),
      body: Stack(
        children: <Widget>[
          RefreshIndicator(
            color: _Wave.deepBlue,
            onRefresh: () async {
              ref.invalidate(recentPlacesProvider);
              ref.invalidate(nearbyDriversProvider);
            },
            child: ListView(
              padding: EdgeInsets.fromLTRB(20, topInset + 76, 20, 32),
              children: <Widget>[
                _MapHero(place: current),
                const SizedBox(height: 24),
                _SearchBar(onTap: () => _startBooking(context)),
                const SizedBox(height: 24),
                const _SectionLabel('CHOOSE YOUR RIDE'),
                const SizedBox(height: 16),
                _VehicleRail(
                  selected: _selected,
                  onSelect: (RideCategory c) =>
                      setState(() => _selected = c),
                ),
                const SizedBox(height: 24),
                _FastBookButton(
                  onTap: () => _startBooking(context, category: _selected),
                ),
                const SizedBox(height: 28),
                _RecentDestinations(
                  onSelect: (PlaceModel p) =>
                      _startBooking(context, destination: p),
                  onViewAll: () => _startBooking(context),
                ),
              ],
            ),
          ),
          _TopBar(
            photoUrl: photoUrl,
            unread: unread,
            onAvatar: () => context.push(AppRoutes.profile),
            onBell: () => context.push(AppRoutes.notifications),
          ),
        ],
      ),
    );
  }
}

/// Frosted, translucent panel that recreates the design's `.glass-panel`.
class _GlassPanel extends StatelessWidget {
  const _GlassPanel({
    required this.child,
    this.radius = 24,
    this.padding,
    this.color,
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: _Wave.blue.withValues(alpha: 0.08),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Material(
            color: color ?? Colors.white.withValues(alpha: 0.55),
            child: InkWell(
              onTap: onTap,
              child: Container(
                padding: padding,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  border: Border.all(
                    color: borderColor ?? Colors.white.withValues(alpha: 0.6),
                  ),
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fixed, blurred top app bar: menu, brand wordmark, notifications + avatar.
class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.photoUrl,
    required this.unread,
    required this.onAvatar,
    required this.onBell,
  });

  final String? photoUrl;
  final int unread;
  final VoidCallback onAvatar;
  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) {
    final double topInset = MediaQuery.of(context).padding.top;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: EdgeInsets.only(top: topInset, left: 12, right: 16),
          height: topInset + 64,
          decoration: BoxDecoration(
            color: const Color(0xFFFCF9F8).withValues(alpha: 0.6),
            border: Border(
              bottom: BorderSide(color: Colors.white.withValues(alpha: 0.4)),
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: _Wave.blue.withValues(alpha: 0.08),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Row(
            children: <Widget>[
              Builder(
                builder: (BuildContext context) => IconButton(
                  onPressed: () => Scaffold.of(context).openDrawer(),
                  icon: const Icon(Icons.menu_rounded, color: _Wave.deepBlue),
                ),
              ),
              const Text(
                'WaveGo',
                style: TextStyle(
                  color: _Wave.deepBlue,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: onBell,
                icon: Badge(
                  isLabelVisible: unread > 0,
                  label: Text('$unread'),
                  child: const Icon(Icons.notifications_none_rounded,
                      color: _Wave.deepBlue),
                ),
              ),
              const SizedBox(width: 4),
              GestureDetector(
                onTap: onAvatar,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: _Wave.blue.withValues(alpha: 0.3), width: 2),
                  ),
                  child: ClipOval(
                    child: photoUrl != null
                        ? Image.network(photoUrl!, fit: BoxFit.cover)
                        : Container(
                            color: _Wave.blue.withValues(alpha: 0.15),
                            child: const Icon(Icons.person_rounded,
                                color: _Wave.deepBlue),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Live status" hero with a soft map backdrop and gradient scrim.
class _MapHero extends StatelessWidget {
  const _MapHero({required this.place});
  final PlaceModel place;

  static const String _mapImage =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuANhwf_a-Nj50-p3YN2rh30EEBetOtkUIixV2UB7qEPYJnHGg4LgyuTB6-6u7lbNr3pJEq9kz65Mzt8gca8g9p0fMLnhVsb4OJoIsSeRUG0cxU2mVnOeGJjn-Di3_m-6bs9-tuPprFKaKExK7DY_v86HoOou6BKdkcG0veNEAwPsG6ovE0KJsXhrDmMzbyIltyDyUvZdvR75dpFnxhzpjRqmx9TuiiKmwzgYGwnSFJWIs7yUwxV6kQpACgENWPkH-zqvJKxVtbN3bI';

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: SizedBox(
        height: 192,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Image.network(
              _mapImage,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[_Wave.blue, _Wave.deepBlue],
                  ),
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: <Color>[Color(0xCCFCF9F8), Colors.transparent],
                ),
              ),
            ),
            Positioned(
              left: 16,
              bottom: 16,
              right: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Text(
                    'LIVE STATUS',
                    style: TextStyle(
                      color: _Wave.deepBlue,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Your city is active',
                    style: TextStyle(
                      color: _Wave.onSurface,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    place.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _Wave.onSurfaceVariant.withValues(alpha: 0.9),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Glass-peach pill search field that launches the booking flow.
class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Material(
          color: _Wave.glassPeach.withValues(alpha: 0.3),
          child: InkWell(
            onTap: onTap,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white.withValues(alpha: 0.6)),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.search_rounded, color: _Wave.deepBlue),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Where are you going?',
                      style: TextStyle(
                        color: _Wave.onSurfaceVariant.withValues(alpha: 0.6),
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Icon(Icons.mic_none_rounded,
                      color: _Wave.onSurfaceVariant.withValues(alpha: 0.6)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: _Wave.onSurfaceVariant.withValues(alpha: 0.85),
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.7,
      ),
    );
  }
}

/// Horizontally scrollable, selectable glass vehicle cards.
class _VehicleRail extends StatelessWidget {
  const _VehicleRail({required this.selected, required this.onSelect});

  final RideCategory selected;
  final ValueChanged<RideCategory> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 116,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: _rideOptions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 16),
        itemBuilder: (_, int i) {
          final _RideOption option = _rideOptions[i];
          final bool isActive = option.category == selected;
          return _VehicleCard(
            option: option,
            isActive: isActive,
            onTap: () => onSelect(option.category),
          );
        },
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({
    required this.option,
    required this.isActive,
    required this.onTap,
  });

  final _RideOption option;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _GlassPanel(
      radius: 20,
      onTap: onTap,
      color: isActive
          ? _Wave.blue.withValues(alpha: 0.08)
          : Colors.white.withValues(alpha: 0.5),
      borderColor: isActive ? _Wave.blue : Colors.white.withValues(alpha: 0.6),
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: 88,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive
                    ? _Wave.blue
                    : _Wave.glassPeach.withValues(alpha: 0.4),
                boxShadow: isActive
                    ? <BoxShadow>[
                        BoxShadow(
                          color: _Wave.blue.withValues(alpha: 0.4),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                option.icon,
                size: 26,
                color: isActive ? Colors.white : _Wave.deepBlue,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              option.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? _Wave.deepBlue : _Wave.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The headline "FAST-BOOK" call to action.
class _FastBookButton extends StatelessWidget {
  const _FastBookButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[_Wave.blue, _Wave.deepBlue],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: _Wave.blue.withValues(alpha: 0.4),
                blurRadius: 30,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(Icons.bolt_rounded, color: Colors.white, size: 26),
                SizedBox(width: 10),
                Text(
                  'FAST-BOOK',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Recent destinations list backed by [recentPlacesProvider].
class _RecentDestinations extends ConsumerWidget {
  const _RecentDestinations({required this.onSelect, required this.onViewAll});

  final ValueChanged<PlaceModel> onSelect;
  final VoidCallback onViewAll;

  IconData _iconFor(PlaceModel p) {
    final String text = '${p.label ?? ''} ${p.title}'.toLowerCase();
    if (text.contains('home')) return Icons.home_rounded;
    if (text.contains('coffee') || text.contains('cafe')) {
      return Icons.local_cafe_rounded;
    }
    if (text.contains('work') ||
        text.contains('office') ||
        text.contains('studio')) {
      return Icons.work_rounded;
    }
    return Icons.location_on_rounded;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<PlaceModel>> recent =
        ref.watch(recentPlacesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            const _SectionLabel('RECENT DESTINATIONS'),
            GestureDetector(
              onTap: onViewAll,
              child: const Text(
                'VIEW ALL',
                style: TextStyle(
                  color: _Wave.deepBlue,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        recent.when(
          loading: () => const Column(
            children: <Widget>[
              SkeletonListTile(),
              SkeletonListTile(),
              SkeletonListTile(),
            ],
          ),
          error: (Object e, StackTrace s) => const SizedBox.shrink(),
          data: (List<PlaceModel> places) {
            if (places.isEmpty) {
              return Text(
                'Your recent trips will appear here.',
                style: TextStyle(
                  color: _Wave.onSurfaceVariant.withValues(alpha: 0.7),
                ),
              );
            }
            return Column(
              children: <Widget>[
                for (final PlaceModel p in places) ...<Widget>[
                  _DestinationTile(
                    place: p,
                    icon: _iconFor(p),
                    onTap: () => onSelect(p),
                  ),
                  const SizedBox(height: 16),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _DestinationTile extends StatelessWidget {
  const _DestinationTile({
    required this.place,
    required this.icon,
    required this.onTap,
  });

  final PlaceModel place;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _GlassPanel(
      radius: 20,
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.7),
            ),
            child: Icon(icon, size: 20, color: _Wave.deepBlue),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  place.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _Wave.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  place.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: _Wave.onSurfaceVariant.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded,
              color: _Wave.onSurfaceVariant.withValues(alpha: 0.4)),
        ],
      ),
    );
  }
}

/// Slide-out menu reached from the top bar's hamburger icon.
class _WaveDrawer extends StatelessWidget {
  const _WaveDrawer({required this.name, this.photoUrl});

  final String name;
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFFFCF9F8),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: <Widget>[
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: _Wave.blue.withValues(alpha: 0.15),
                    backgroundImage:
                        photoUrl != null ? NetworkImage(photoUrl!) : null,
                    child: photoUrl == null
                        ? const Icon(Icons.person_rounded,
                            color: _Wave.deepBlue)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Hello, $name',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: _Wave.deepBlue,
                          ),
                        ),
                        Text(
                          'Fluid urban mobility',
                          style: TextStyle(
                            fontSize: 12,
                            color:
                                _Wave.onSurfaceVariant.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            _DrawerItem(
              icon: Icons.account_balance_wallet_rounded,
              label: 'Wallet',
              onTap: () => _go(context, AppRoutes.wallet),
            ),
            _DrawerItem(
              icon: Icons.credit_card_rounded,
              label: 'Payment methods',
              onTap: () => _go(context, AppRoutes.paymentMethods),
            ),
            _DrawerItem(
              icon: Icons.receipt_long_rounded,
              label: 'My rides',
              onTap: () => _go(context, AppRoutes.rides),
            ),
            _DrawerItem(
              icon: Icons.support_agent_rounded,
              label: 'Support',
              onTap: () => _go(context, AppRoutes.support),
            ),
            _DrawerItem(
              icon: Icons.settings_rounded,
              label: 'Settings',
              onTap: () => _go(context, AppRoutes.settings),
            ),
            const Spacer(),
            _DrawerItem(
              icon: Icons.sos_rounded,
              label: 'Emergency',
              color: Colors.red,
              onTap: () => _go(context, AppRoutes.emergency),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _go(BuildContext context, String route) {
    Navigator.of(context).pop();
    context.push(route);
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Color c = color ?? _Wave.onSurface;
    return ListTile(
      leading: Icon(icon, color: color ?? _Wave.deepBlue),
      title: Text(
        label,
        style: TextStyle(color: c, fontWeight: FontWeight.w600),
      ),
      onTap: onTap,
    );
  }
}