import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../routing/routes.dart';
import '../../../../utils/result.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/themes/colors.dart';
import '../../../core/themes/dimens.dart';
import '../../../core/ui/phone_input_formatter.dart';
import '../view_models/register_viewmodel.dart';

/// Tela de cadastro de nova conta (signup).
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.viewModel,
  });

  final RegisterViewModel viewModel;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _partnerCodeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    widget.viewModel.register.addListener(_onRegisterResult);
  }

  @override
  void didUpdateWidget(covariant RegisterScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewModel.register != widget.viewModel.register) {
      oldWidget.viewModel.register.removeListener(_onRegisterResult);
      widget.viewModel.register.addListener(_onRegisterResult);
    }
  }

  @override
  void dispose() {
    widget.viewModel.register.removeListener(_onRegisterResult);
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _partnerCodeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onRegisterResult() {
    if (!mounted) return;
    if (widget.viewModel.register.completed) {
      widget.viewModel.register.clearResult();
      GoRouter.maybeOf(context)?.go(Routes.home);
    }
  }

  void _submit() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    FocusScope.of(context).unfocus();
    final phone = normalizePhoneToE164(_phoneController.text);
    final partnerCode = _partnerCodeController.text.trim();
    widget.viewModel.register.execute(
      RegisterFormInput(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        passwordConfirmation: _confirmPasswordController.text,
        phone: phone.isEmpty ? null : phone,
        tenantCode: partnerCode.isEmpty ? null : partnerCode,
      ),
    );
  }

  void _clearErrorOnEdit() {
    if (widget.viewModel.register.error) {
      widget.viewModel.register.clearResult();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final dimens = Dimens.of(context);
    final strings = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.registerTitle),
      ),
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
                  Text(
                    strings.registerTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    strings.registerSubtitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: dogmeColors.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: ListenableBuilder(
                        listenable: widget.viewModel.register,
                        builder: (context, _) {
                          final command = widget.viewModel.register;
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
                                  Container(
                                    key: const ValueKey(
                                      'register_error_banner',
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colorScheme.errorContainer,
                                      borderRadius: BorderRadius.circular(
                                        Dimens.radiusMd,
                                      ),
                                    ),
                                    child: Text(
                                      errorMessage.isNotEmpty
                                          ? errorMessage
                                          : strings.registerGenericError,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: colorScheme.onErrorContainer,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                TextFormField(
                                  key: const ValueKey('register_name_field'),
                                  controller: _nameController,
                                  enabled: !isRunning,
                                  textCapitalization: TextCapitalization.words,
                                  textInputAction: TextInputAction.next,
                                  onChanged: (_) => _clearErrorOnEdit(),
                                  decoration: InputDecoration(
                                    labelText: strings.fullNameLabel,
                                    hintText: strings.fullNameHint,
                                    prefixIcon: const Icon(
                                      Icons.person_outline_rounded,
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return strings.fullNameRequired;
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  key: const ValueKey('register_email_field'),
                                  controller: _emailController,
                                  enabled: !isRunning,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  onChanged: (_) => _clearErrorOnEdit(),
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
                                  key: const ValueKey('register_phone_field'),
                                  controller: _phoneController,
                                  enabled: !isRunning,
                                  keyboardType: TextInputType.phone,
                                  inputFormatters: const [
                                    PhoneInputFormatter(),
                                  ],
                                  textInputAction: TextInputAction.next,
                                  onChanged: (_) => _clearErrorOnEdit(),
                                  decoration: InputDecoration(
                                    labelText: strings.profilePhoneLabel,
                                    hintText: strings.profilePhoneHint,
                                    prefixIcon: const Icon(
                                      Icons.phone_outlined,
                                    ),
                                  ),
                                  validator: (value) {
                                    final normalized = normalizePhoneToE164(
                                      value ?? '',
                                    );
                                    if (normalized.isEmpty) return null;
                                    if (!e164PhoneRegex.hasMatch(normalized)) {
                                      return strings.profilePhoneInvalid;
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  key: const ValueKey(
                                    'register_partner_code_field',
                                  ),
                                  controller: _partnerCodeController,
                                  enabled: !isRunning,
                                  textCapitalization:
                                      TextCapitalization.characters,
                                  textInputAction: TextInputAction.next,
                                  onChanged: (_) => _clearErrorOnEdit(),
                                  decoration: InputDecoration(
                                    labelText: strings.registerPartnerCodeLabel,
                                    hintText: strings.partnerCodeHint,
                                    prefixIcon: const Icon(
                                      Icons.storefront_outlined,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  key: const ValueKey(
                                    'register_password_field',
                                  ),
                                  controller: _passwordController,
                                  enabled: !isRunning,
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.next,
                                  onChanged: (_) => _clearErrorOnEdit(),
                                  decoration: InputDecoration(
                                    labelText: strings.passwordLabel,
                                    hintText: strings.passwordHint,
                                    prefixIcon: const Icon(
                                      Icons.lock_outline_rounded,
                                    ),
                                    suffixIcon: IconButton(
                                      onPressed: isRunning
                                          ? null
                                          : () => setState(
                                              () => _obscurePassword =
                                                  !_obscurePassword,
                                            ),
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
                                    if (value.length < 8) {
                                      return strings.passwordMinLength;
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  key: const ValueKey(
                                    'register_confirm_password_field',
                                  ),
                                  controller: _confirmPasswordController,
                                  enabled: !isRunning,
                                  obscureText: _obscureConfirm,
                                  textInputAction: TextInputAction.done,
                                  onChanged: (_) => _clearErrorOnEdit(),
                                  onFieldSubmitted: (_) => _submit(),
                                  decoration: InputDecoration(
                                    labelText: strings.confirmPasswordLabel,
                                    hintText: strings.passwordHint,
                                    prefixIcon: const Icon(
                                      Icons.lock_outline_rounded,
                                    ),
                                    suffixIcon: IconButton(
                                      onPressed: isRunning
                                          ? null
                                          : () => setState(
                                              () => _obscureConfirm =
                                                  !_obscureConfirm,
                                            ),
                                      icon: Icon(
                                        _obscureConfirm
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value != _passwordController.text) {
                                      return strings.passwordMismatch;
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 20),
                                FilledButton(
                                  key: const ValueKey('register_submit_button'),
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
                                            Text(strings.registering),
                                          ],
                                        )
                                      : Text(strings.registerButton),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        strings.alreadyHaveAccountPrompt,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: dogmeColors.inkMuted,
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            GoRouter.maybeOf(context)?.go(Routes.login),
                        child: Text(strings.loginButton),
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
