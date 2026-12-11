import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_strings.dart';
import '../../core/themes/colors.dart';
import '../../core/themes/dimens.dart';
import '../../core/ui/notifications_bell_button.dart';
import '../../core/ui/role_mode_switcher_chip.dart';
import '../view_models/home_viewmodel.dart';

/// Tela inicial autenticada placeholder para fechar o fluxo Login -> Home -> Logout.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.viewModel,
  });

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final dimens = Dimens.of(context);
    final strings = AppStrings.of(context);

    final user = viewModel.user;
    final tenant = viewModel.tenant;

    return Scaffold(
      appBar: AppBar(
        title: Text(tenant?.name ?? strings.appName),
        actions: [
          const RoleModeSwitcherChip(),
          const NotificationsBellButton(),
          ListenableBuilder(
            listenable: viewModel.logout,
            builder: (context, _) {
              final isRunning = viewModel.logout.running;
              return IconButton(
                key: const ValueKey('home_logout_button'),
                tooltip: strings.logoutButton,
                onPressed: isRunning ? null : viewModel.logout.execute,
                icon: isRunning
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.primary,
                        ),
                      )
                    : const Icon(Icons.logout_rounded),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: dimens.edgeInsetsScreenSymmetric,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: Dimens.maxFormWidth),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${strings.homeGreeting} ${user?.name ?? ''}',
                        style: theme.textTheme.headlineSmall,
                      ),
                      if (user != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          user.email,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: dogmeColors.inkMuted,
                          ),
                        ),
                      ],
                      if (tenant != null) ...[
                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 16),
                        Text(
                          strings.activeBrandLabel,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: dogmeColors.inkMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tenant.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colorScheme.primary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
