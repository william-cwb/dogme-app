import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../routing/routes.dart';
import '../localization/app_strings.dart';
import '../role/user_role_mode_controller.dart';
import '../themes/colors.dart';

class _NavDestinationItem {
  const _NavDestinationItem({
    required this.keyName,
    required this.route,
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String keyName;
  final String route;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Shell autenticado com menu inferior dinâmico conforme o [AppRoleMode] ativo.
class AppNavigationShell extends StatelessWidget {
  const AppNavigationShell({
    super.key,
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  List<_NavDestinationItem> _destinationsFor(
    AppRoleMode mode,
    AppStrings strings,
  ) {
    return switch (mode) {
      AppRoleMode.petOwner => [
        _NavDestinationItem(
          keyName: 'nav_tab_explore',
          route: Routes.home,
          label: strings.navExplore,
          icon: Icons.explore_outlined,
          selectedIcon: Icons.explore_rounded,
        ),
        _NavDestinationItem(
          keyName: 'nav_tab_pets',
          route: Routes.pets,
          label: strings.navPets,
          icon: Icons.pets_outlined,
          selectedIcon: Icons.pets_rounded,
        ),
        _NavDestinationItem(
          keyName: 'nav_tab_bookings',
          route: Routes.bookings,
          label: strings.navBookings,
          icon: Icons.calendar_today_outlined,
          selectedIcon: Icons.calendar_today_rounded,
        ),
        _NavDestinationItem(
          keyName: 'nav_tab_profile',
          route: Routes.profile,
          label: strings.navProfile,
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
        ),
      ],
      AppRoleMode.provider => [
        _NavDestinationItem(
          keyName: 'nav_tab_provider_dashboard',
          route: Routes.providerDashboard,
          label: strings.navProviderDashboard,
          icon: Icons.dashboard_outlined,
          selectedIcon: Icons.dashboard_rounded,
        ),
        _NavDestinationItem(
          keyName: 'nav_tab_provider_schedule',
          route: Routes.providerSchedule,
          label: strings.navProviderSchedule,
          icon: Icons.event_note_outlined,
          selectedIcon: Icons.event_note_rounded,
        ),
        _NavDestinationItem(
          keyName: 'nav_tab_provider_services',
          route: Routes.providerServices,
          label: strings.navProviderServices,
          icon: Icons.work_outline_rounded,
          selectedIcon: Icons.work_rounded,
        ),
        _NavDestinationItem(
          keyName: 'nav_tab_profile',
          route: Routes.profile,
          label: strings.navProfile,
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
        ),
      ],
    };
  }

  int _resolveSelectedIndex(List<_NavDestinationItem> items) {
    final index = items.indexWhere((item) {
      if (item.route == Routes.home) {
        return location == Routes.home;
      }
      return location == item.route || location.startsWith('${item.route}/');
    });
    return index >= 0 ? index : 0;
  }

  @override
  Widget build(BuildContext context) {
    final roleController = context.watch<UserRoleModeController>();
    final strings = AppStrings.of(context);
    final dogmeColors =
        Theme.of(context).extension<DogmeColors>() ?? DogmeColors.light;

    final items = _destinationsFor(roleController.mode, strings);
    final selectedIndex = _resolveSelectedIndex(items);

    return Scaffold(
      body: child,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: dogmeColors.lineSubtle),
          ),
        ),
        child: NavigationBar(
          key: const ValueKey('app_bottom_navigation_bar'),
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) {
            final target = items[index].route;
            if (target != location) {
              context.go(target);
            }
          },
          destinations: [
            for (final item in items)
              NavigationDestination(
                key: ValueKey(item.keyName),
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon),
                label: item.label,
              ),
          ],
        ),
      ),
    );
  }
}
