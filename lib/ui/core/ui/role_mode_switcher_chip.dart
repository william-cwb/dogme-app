import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/auth/auth_repository.dart';
import '../../../routing/routes.dart';
import '../localization/app_strings.dart';
import '../role/user_role_mode_controller.dart';

/// Atalho exibido na AppBar apenas para usuários com cadastro de fornecedor,
/// permitindo alternar entre os modos Proprietário de Pet e Fornecedor.
///
/// Em repouso exibe somente o ícone. Ao trocar de modo, expande suavemente
/// para a esquerda exibindo temporariamente o rótulo do modo ativo e depois
/// recolhe novamente para mostrar apenas o ícone.
class RoleModeSwitcherChip extends StatefulWidget {
  const RoleModeSwitcherChip({
    super.key,
    this.labelDisplayDuration = const Duration(milliseconds: 1800),
    this.animationDuration = const Duration(milliseconds: 260),
  });

  final Duration labelDisplayDuration;
  final Duration animationDuration;

  @override
  State<RoleModeSwitcherChip> createState() => _RoleModeSwitcherChipState();
}

class _RoleModeSwitcherChipState extends State<RoleModeSwitcherChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _expandController;
  late final Animation<double> _expandAnimation;
  Timer? _collapseTimer;
  UserRoleModeController? _roleController;
  AppRoleMode? _lastObservedMode;
  DateTime? _lastHandledSwitchAt;

  @override
  void initState() {
    super.initState();
    _expandController = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
      reverseDuration: widget.animationDuration,
    );
    _expandAnimation = CurvedAnimation(
      parent: _expandController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextController = context.read<UserRoleModeController>();
    if (_roleController != nextController) {
      _roleController?.removeListener(_handleRoleChanged);
      _roleController = nextController;
      _roleController!.addListener(_handleRoleChanged);
      _lastObservedMode = nextController.mode;
      _syncRecentSwitch(nextController);
    }
  }

  void _syncRecentSwitch(UserRoleModeController controller) {
    final switchedAt = controller.lastModeChangedAt;
    if (switchedAt == null || switchedAt == _lastHandledSwitchAt) return;

    final elapsed = DateTime.now().difference(switchedAt);
    if (elapsed >= Duration.zero && elapsed < widget.labelDisplayDuration) {
      _lastHandledSwitchAt = switchedAt;
      final remaining = widget.labelDisplayDuration - elapsed;
      _triggerTemporaryExpand(remaining);
    }
  }

  void _handleRoleChanged() {
    if (!mounted) return;
    final controller = _roleController;
    if (controller == null) return;

    if (_lastObservedMode != controller.mode) {
      _lastObservedMode = controller.mode;
      _lastHandledSwitchAt = controller.lastModeChangedAt;
      _triggerTemporaryExpand(widget.labelDisplayDuration);
    }
  }

  void _triggerTemporaryExpand(Duration holdDuration) {
    _collapseTimer?.cancel();
    _expandController.forward();
    _collapseTimer = Timer(holdDuration, () {
      if (mounted) {
        _expandController.reverse();
      }
    });
  }

  @override
  void dispose() {
    _collapseTimer?.cancel();
    _roleController?.removeListener(_handleRoleChanged);
    _expandController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final roleController = context.watch<UserRoleModeController>();
    final canUseProviderMode = context.select<AuthRepository, bool>(
      (auth) => auth.currentUser?.canUseProviderMode ?? false,
    );
    if (!canUseProviderMode) {
      return const SizedBox.shrink();
    }

    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isProvider = roleController.isProvider;

    final backgroundColor = isProvider
        ? colorScheme.secondaryContainer
        : colorScheme.primaryContainer;
    final foregroundColor = isProvider
        ? colorScheme.secondary
        : colorScheme.primary;
    final labelText = isProvider
        ? strings.roleProviderLabel
        : strings.rolePetOwnerLabel;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Center(
        child: Tooltip(
          message: strings.roleSwitchTooltip,
          child: Material(
            color: backgroundColor,
            shape: StadiumBorder(
              side: BorderSide(color: foregroundColor.withValues(alpha: 0.35)),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: const ValueKey('appbar_role_switcher'),
              onTap: () {
                roleController.toggleMode();
                final goRouter = GoRouter.maybeOf(context);
                if (goRouter != null) {
                  goRouter.go(
                    roleController.isPetOwner
                        ? Routes.home
                        : Routes.providerDashboard,
                  );
                }
              },
              child: SizedBox(
                height: 36,
                child: AnimatedBuilder(
                  animation: _expandAnimation,
                  builder: (context, child) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (!_expandController.isDismissed)
                          ClipRect(
                            child: SizeTransition(
                              sizeFactor: _expandAnimation,
                              axis: Axis.horizontal,
                              alignment: AlignmentDirectional.centerEnd,
                              child: FadeTransition(
                                opacity: _expandAnimation,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 12),
                                  child: Text(
                                    labelText,
                                    key: const ValueKey(
                                      'appbar_role_switcher_label',
                                    ),
                                    maxLines: 1,
                                    softWrap: false,
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          color: foregroundColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        child!,
                      ],
                    );
                  },
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: Center(
                      child: Icon(
                        isProvider
                            ? Icons.storefront_rounded
                            : Icons.pets_rounded,
                        size: 18,
                        color: foregroundColor,
                      ),
                    ),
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
