import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../routing/router.dart';
import '../localization/app_strings.dart';
import '../role/user_role_mode_controller.dart';
import '../themes/colors.dart';

class _NavDestinationItem {
  const _NavDestinationItem({
    required this.keyName,
    required this.branchIndex,
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String keyName;
  final int branchIndex;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Shell autenticado com nested navigation ([StatefulNavigationShell]) e menu
/// inferior dinâmico conforme o [AppRoleMode] ativo.
class AppNavigationShell extends StatelessWidget {
  const AppNavigationShell({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  List<_NavDestinationItem> _destinationsFor(
    AppRoleMode mode,
    AppStrings strings,
  ) {
    return switch (mode) {
      AppRoleMode.petOwner => [
        _NavDestinationItem(
          keyName: 'nav_tab_explore',
          branchIndex: AppShellBranch.home,
          label: strings.navExplore,
          icon: Icons.explore_outlined,
          selectedIcon: Icons.explore_rounded,
        ),
        _NavDestinationItem(
          keyName: 'nav_tab_pets',
          branchIndex: AppShellBranch.pets,
          label: strings.navPets,
          icon: Icons.pets_outlined,
          selectedIcon: Icons.pets_rounded,
        ),
        _NavDestinationItem(
          keyName: 'nav_tab_bookings',
          branchIndex: AppShellBranch.bookings,
          label: strings.navBookings,
          icon: Icons.calendar_today_outlined,
          selectedIcon: Icons.calendar_today_rounded,
        ),
        _NavDestinationItem(
          keyName: 'nav_tab_menu',
          branchIndex: AppShellBranch.menu,
          label: strings.navMenu,
          icon: Icons.menu_outlined,
          selectedIcon: Icons.menu_rounded,
        ),
      ],
      AppRoleMode.provider => [
        _NavDestinationItem(
          keyName: 'nav_tab_provider_dashboard',
          branchIndex: AppShellBranch.providerDashboard,
          label: strings.navProviderDashboard,
          icon: Icons.dashboard_outlined,
          selectedIcon: Icons.dashboard_rounded,
        ),
        _NavDestinationItem(
          keyName: 'nav_tab_provider_requests',
          branchIndex: AppShellBranch.providerRequests,
          label: strings.navProviderRequests,
          icon: Icons.inbox_outlined,
          selectedIcon: Icons.inbox_rounded,
        ),
        _NavDestinationItem(
          keyName: 'nav_tab_provider_schedule',
          branchIndex: AppShellBranch.providerSchedule,
          label: strings.navProviderSchedule,
          icon: Icons.event_note_outlined,
          selectedIcon: Icons.event_note_rounded,
        ),
        _NavDestinationItem(
          keyName: 'nav_tab_menu',
          branchIndex: AppShellBranch.menu,
          label: strings.navMenu,
          icon: Icons.menu_outlined,
          selectedIcon: Icons.menu_rounded,
        ),
      ],
    };
  }

  int _resolveSelectedIndex(List<_NavDestinationItem> items) {
    final index = items.indexWhere(
      (item) => item.branchIndex == navigationShell.currentIndex,
    );
    return index >= 0 ? index : 0;
  }

  void _goBranch(List<_NavDestinationItem> items, int destinationIndex) {
    final targetBranch = items[destinationIndex].branchIndex;
    navigationShell.goBranch(
      targetBranch,
      initialLocation: targetBranch == navigationShell.currentIndex,
    );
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
      body: navigationShell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: dogmeColors.lineSubtle),
          ),
        ),
        child: NavigationBar(
          key: const ValueKey('app_bottom_navigation_bar'),
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) => _goBranch(items, index),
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
