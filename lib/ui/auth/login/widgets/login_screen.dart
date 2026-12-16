import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../routing/routes.dart';
import '../../../../utils/result.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/localization/locale_controller.dart';
import '../../../core/themes/colors.dart';
import '../../../core/themes/dimens.dart';
import '../view_models/login_viewmodel.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.viewModel,
  });

  final LoginViewModel viewModel;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocusNode = FocusNode();

  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    widget.viewModel.login.addListener(_onLoginResult);
  }

  @override
  void didUpdateWidget(covariant LoginScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewModel.login != widget.viewModel.login) {
      oldWidget.viewModel.login.removeListener(_onLoginResult);
      widget.viewModel.login.addListener(_onLoginResult);
    }
  }

  @override
  void dispose() {
    widget.viewModel.login.removeListener(_onLoginResult);
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _onLoginResult() {
    if (!mounted) return;
    if (widget.viewModel.login.completed) {
      widget.viewModel.login.clearResult();
      GoRouter.maybeOf(context)?.go(Routes.home);
    }
  }

  void _submit() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    FocusScope.of(context).unfocus();
    widget.viewModel.login.execute((
      _emailController.text.trim(),
      _passwordController.text,
    ));
  }

  void _clearErrorOnEdit() {
    if (widget.viewModel.login.error) {
      widget.viewModel.login.clearResult();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final dimens = Dimens.of(context);
    final strings = AppStrings.of(context);
    final localeController = context.watch<LocaleController?>();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: dimens.edgeInsetsScreenSymmetric,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: Dimens.maxFormWidth),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (localeController != null) ...[
                    Align(
                      alignment: Alignment.centerRight,
                      child: _LoginLocaleButton(
                        localeController: localeController,
                        tooltip: strings.languageSectionTitle,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  _LoginBrandHeader(
                    title: strings.loginTitle,
                    subtitle: strings.loginSubtitle,
                    appName: strings.appName,
                  ),
                  const SizedBox(height: 28),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: ListenableBuilder(
                        listenable: widget.viewModel.login,
                        builder: (context, _) {
                          final command = widget.viewModel.login;
                          final isRunning = command.running;
                          final errorMessage = switch (command.result) {
                            Error(:final error) => error,
                            _ => null,
                          };

                          return Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (errorMessage != null) ...[
                                  _LoginErrorBanner(
                                    message: errorMessage.isNotEmpty
                                        ? errorMessage
                                        : strings.loginGenericError,
                                    onDismiss: command.clearResult,
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                TextFormField(
                                  key: const ValueKey('login_email_field'),
                                  controller: _emailController,
                                  enabled: !isRunning,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: const [AutofillHints.email],
                                  onChanged: (_) => _clearErrorOnEdit(),
                                  onFieldSubmitted: (_) =>
                                      _passwordFocusNode.requestFocus(),
                                  decoration: InputDecoration(
                                    labelText: strings.emailLabel,
                                    hintText: strings.emailHint,
                                    prefixIcon: const Icon(
                                      Icons.mail_outline_rounded,
                                    ),
                                  ),
                                  validator: (value) {
                                    final trimmed = value?.trim() ?? '';
                                    if (trimmed.isEmpty) {
                                      return strings.emailRequired;
                                    }
                                    if (!trimmed.contains('@') ||
                                        !trimmed.contains('.')) {
                                      return strings.emailInvalid;
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  key: const ValueKey('login_password_field'),
                                  controller: _passwordController,
                                  focusNode: _passwordFocusNode,
                                  enabled: !isRunning,
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.done,
                                  autofillHints: const [AutofillHints.password],
                                  onChanged: (_) => _clearErrorOnEdit(),
                                  onFieldSubmitted: (_) => _submit(),
                                  decoration: InputDecoration(
                                    labelText: strings.passwordLabel,
                                    hintText: strings.passwordHint,
                                    prefixIcon: const Icon(
                                      Icons.lock_outline_rounded,
                                    ),
                                    suffixIcon: IconButton(
                                      key: const ValueKey(
                                        'login_toggle_password',
                                      ),
                                      tooltip: _obscurePassword
                                          ? strings.showPasswordTooltip
                                          : strings.hidePasswordTooltip,
                                      onPressed: isRunning
                                          ? null
                                          : () {
                                              setState(() {
                                                _obscurePassword =
                                                    !_obscurePassword;
                                              });
                                            },
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return strings.passwordRequired;
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 8),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: isRunning
                                        ? null
                                        : () {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  strings.forgotPasswordSoon,
                                                ),
                                              ),
                                            );
                                          },
                                    child: Text(strings.forgotPassword),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                FilledButton(
                                  key: const ValueKey('login_submit_button'),
                                  onPressed: isRunning ? null : _submit,
                                  child: isRunning
                                      ? Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.2,
                                                color: colorScheme.onPrimary,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Text(strings.loggingIn),
                                          ],
                                        )
                                      : Text(strings.loginButton),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        strings.noAccountPrompt,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: dogmeColors.inkMuted,
                        ),
                      ),
                      TextButton(
                        key: const ValueKey('login_create_account_button'),
                        onPressed: () =>
                            GoRouter.maybeOf(context)?.push(Routes.register),
                        child: Text(strings.createAccount),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginLocaleButton extends StatelessWidget {
  const _LoginLocaleButton({
    required this.localeController,
    required this.tooltip,
  });

  final LocaleController localeController;
  final String tooltip;

  Future<void> _openLocaleSheet(BuildContext context) async {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final current = localeController.appLocale;

    final selected = await showModalBottomSheet<AppLocale>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Text(
                    tooltip,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: 8),
                for (final appLocale in AppLocale.values)
                  ListTile(
                    key: ValueKey('login_locale_option_${appLocale.code}'),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Dimens.radiusMd),
                    ),
                    selected: appLocale == current,
                    selectedTileColor: colorScheme.primaryContainer.withValues(
                      alpha: 0.45,
                    ),
                    leading: CircleAvatar(
                      radius: 16,
                      backgroundColor: appLocale == current
                          ? colorScheme.primary
                          : colorScheme.surfaceContainerHighest,
                      child: Text(
                        appLocale.shortLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: appLocale == current
                              ? colorScheme.onPrimary
                              : colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    title: Text(appLocale.nativeName),
                    trailing: appLocale == current
                        ? Icon(
                            Icons.check_rounded,
                            color: colorScheme.primary,
                          )
                        : null,
                    onTap: () => Navigator.of(sheetContext).pop(appLocale),
                  ),
              ],
            ),
          ),
        );
      },
    );

    if (selected != null) {
      localeController.setLocale(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = localeController.appLocale;

    return OutlinedButton.icon(
      key: const ValueKey('login_locale_button'),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 36),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        visualDensity: VisualDensity.compact,
      ),
      onPressed: () => _openLocaleSheet(context),
      icon: const Icon(Icons.language_rounded, size: 18),
      label: Text(current.shortLabel),
    );
  }
}

class _LoginBrandHeader extends StatelessWidget {
  const _LoginBrandHeader({
    required this.appName,
    required this.title,
    required this.subtitle,
  });

  final String appName;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(Dimens.radiusLg),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: 0.25),
            ),
          ),
          child: Icon(
            Icons.pets_rounded,
            size: 32,
            color: colorScheme.primary,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          appName,
          style: theme.textTheme.labelLarge?.copyWith(
            color: colorScheme.primary,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: dogmeColors.inkMuted,
          ),
        ),
      ],
    );
  }
}

class _LoginErrorBanner extends StatelessWidget {
  const _LoginErrorBanner({
    required this.message,
    required this.onDismiss,
  });

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      key: const ValueKey('login_error_banner'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(Dimens.radiusMd),
        border: Border.all(color: colorScheme.error.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              Icons.error_outline_rounded,
              size: 18,
              color: colorScheme.onErrorContainer,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onErrorContainer,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          InkWell(
            onTap: onDismiss,
            borderRadius: BorderRadius.circular(Dimens.radiusSm),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Icon(
                Icons.close_rounded,
                size: 16,
                color: colorScheme.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
