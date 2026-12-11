import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/notifications/notification_repository.dart';
import '../../../routing/routes.dart';
import '../localization/app_strings.dart';

/// Botão de notificações com badge de não lidas para a AppBar.
class NotificationsBellButton extends StatelessWidget {
  const NotificationsBellButton({super.key});

  @override
  Widget build(BuildContext context) {
    final unreadCount = context.select<NotificationRepository, int>(
      (repo) => repo.unreadCount,
    );
    final strings = AppStrings.of(context);

    return IconButton(
      key: const ValueKey('appbar_notifications_button'),
      tooltip: strings.notificationsTitle,
      onPressed: () => context.push(Routes.notifications),
      icon: Badge(
        key: const ValueKey('appbar_notifications_badge'),
        isLabelVisible: unreadCount > 0,
        label: Text(unreadCount > 99 ? '99+' : '$unreadCount'),
        child: const Icon(Icons.notifications_outlined),
      ),
    );
  }
}
