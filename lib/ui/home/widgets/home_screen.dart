import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_strings.dart';
import '../../core/themes/colors.dart';
import '../../core/themes/dimens.dart';
import '../../core/ui/notifications_bell_button.dart';
import '../../core/ui/role_mode_switcher_chip.dart';
import '../view_models/home_viewmodel.dart';

/// Tela inicial autenticada placeholder para fechar o fluxo Login -> Home -> Logout.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final dimens = Dimens.of(context);
    final strings = AppStrings.of(context);

    final tenant = viewModel.tenant;

    return Scaffold(
      appBar: AppBar(
        title: Text(tenant?.name ?? strings.appName),
        actions: [
          const RoleModeSwitcherChip(),
          const NotificationsBellButton(),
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
                      Text('Home', style: theme.textTheme.headlineSmall),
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
