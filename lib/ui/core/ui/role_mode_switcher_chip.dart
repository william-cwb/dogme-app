import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/auth/auth_repository.dart';
import '../../../routing/routes.dart';
import '../localization/app_strings.dart';
import '../role/user_role_mode_controller.dart';
import '../themes/dimens.dart';

/// Badge/atalho exibido na AppBar apenas quando o usuário tem cadastro de fornecedor
/// e está no modo Fornecedor, permitindo retornar rapidamente ao modo Proprietário de Pet.
class RoleModeSwitcherChip extends StatelessWidget {
  const RoleModeSwitcherChip({super.key});

  @override
  Widget build(BuildContext context) {
    final roleController = context.watch<UserRoleModeController>();
    final canUseProviderMode = context.select<AuthRepository, bool>(
      (auth) => auth.currentUser?.canUseProviderMode ?? false,
    );
    if (!roleController.isProvider || !canUseProviderMode) {
      return const SizedBox.shrink();
    }

    final strings = AppStrings.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Tooltip(
        message: strings.roleSwitchTooltip,
        child: ActionChip(
          key: const ValueKey('appbar_role_switcher'),
          onPressed: () {
            roleController.toggleMode();
            final goRouter = GoRouter.maybeOf(context);
            if (goRouter != null && roleController.isPetOwner) {
              goRouter.go(Routes.home);
            }
          },
          backgroundColor: colorScheme.secondaryContainer,
          side: BorderSide(
            color: colorScheme.secondary.withValues(alpha: 0.35),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Dimens.radiusXl),
          ),
          avatar: Icon(
            Icons.storefront_rounded,
            size: 16,
            color: colorScheme.secondary,
          ),
          label: Text(
            strings.roleProviderLabel,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: colorScheme.secondary,
            ),
          ),
        ),
      ),
    );
  }
}
