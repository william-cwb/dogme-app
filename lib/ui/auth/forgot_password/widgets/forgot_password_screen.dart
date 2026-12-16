import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../routing/routes.dart';
import '../../../../utils/result.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/themes/colors.dart';
import '../../../core/themes/dimens.dart';
import '../view_models/forgot_password_viewmodel.dart';

/// Tela para solicitar o e-mail com link de redefinição de senha (pela web).
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    required this.viewModel,
    this.initialEmail,
  });

  final ForgotPasswordViewModel viewModel;
  final String? initialEmail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;

  bool _sent = false;
  String? _sentEmail;
  String? _serverMessage;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(
      text: widget.initialEmail?.trim() ?? '',
    );
    widget.viewModel.sendResetLink.addListener(_onResult);
  }

  @override
  void didUpdateWidget(covariant ForgotPasswordScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewModel.sendResetLink != widget.viewModel.sendResetLink) {
      oldWidget.viewModel.sendResetLink.removeListener(_onResult);
      widget.viewModel.sendResetLink.addListener(_onResult);
    }
  }

  @override
  void dispose() {
    widget.viewModel.sendResetLink.removeListener(_onResult);
    _emailController.dispose();
    super.dispose();
  }

  void _onResult() {
    if (!mounted) return;
    final command = widget.viewModel.sendResetLink;
    final result = command.result;
    if (result == null) return;

    if (result case Ok(:final value)) {
      command.clearResult();
      setState(() {
        _sent = true;
        _sentEmail = _emailController.text.trim();
        _serverMessage = value is String && value.trim().isNotEmpty
            ? value.trim()
            : null;
      });
    }
  }

  void _submit() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    FocusScope.of(context).unfocus();
    widget.viewModel.sendResetLink.execute(_emailController.text.trim());
  }

  void _resend() {
    final email = _sentEmail ?? _emailController.text.trim();
    if (email.isEmpty) return;
    widget.viewModel.sendResetLink.execute(email);
  }

  void _clearErrorOnEdit() {
    if (widget.viewModel.sendResetLink.error) {
      widget.viewModel.sendResetLink.clearResult();
    }
  }

  void _backToLogin() {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      if (router.canPop()) {
        router.pop();
      } else {
        router.go(Routes.login);
      }
      return;
    }
    Navigator.of(context).maybePop();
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
        title: Text(strings.forgotPasswordTitle),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: dimens.edgeInsetsScreenSymmetric,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: Dimens.maxFormWidth),
              child: ListenableBuilder(
                listenable: widget.viewModel.sendResetLink,
                builder: (context, _) {
                  final command = widget.viewModel.sendResetLink;
                  final isRunning = command.running;
                  final errorMessage = switch (command.result) {
                    Error(:final error) => error,
                    _ => null,
                  };

                  if (_sent) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(
                              child: Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  color: colorScheme.primaryContainer,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.mark_email_read_outlined,
                                  size: 32,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              strings.forgotPasswordSentTitle,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              strings.forgotPasswordSentDescription(
                                _sentEmail ?? '',
                              ),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: dogmeColors.inkMuted,
                              ),
                            ),
                            if (_serverMessage != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                _serverMessage!,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.primary,
                                ),
                              ),
                            ],
                            if (errorMessage != null) ...[
                              const SizedBox(height: 16),
                              _ErrorBanner(
                                message: errorMessage.isNotEmpty
                                    ? errorMessage
                                    : strings.forgotPasswordGenericError,
                              ),
                            ],
                            const SizedBox(height: 24),
                            FilledButton(
                              key: const ValueKey(
                                'forgot_password_back_login_button',
                              ),
                              onPressed: isRunning ? null : _backToLogin,
                              child: Text(strings.forgotPasswordBackToLogin),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              key: const ValueKey(
                                'forgot_password_resend_button',
                              ),
                              onPressed: isRunning ? null : _resend,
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
                                            color: colorScheme.primary,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(strings.forgotPasswordSending),
                                      ],
                                    )
                                  : Text(strings.forgotPasswordResendButton),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        strings.forgotPasswordTitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        strings.forgotPasswordSubtitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: dogmeColors.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (errorMessage != null) ...[
                                  _ErrorBanner(
                                    message: errorMessage.isNotEmpty
                                        ? errorMessage
                                        : strings.forgotPasswordGenericError,
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                TextFormField(
                                  key: const ValueKey(
                                    'forgot_password_email_field',
                                  ),
                                  controller: _emailController,
                                  enabled: !isRunning,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.done,
                                  autofillHints: const [AutofillHints.email],
                                  onChanged: (_) => _clearErrorOnEdit(),
                                  onFieldSubmitted: (_) => _submit(),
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
                                const SizedBox(height: 20),
                                FilledButton(
                                  key: const ValueKey(
                                    'forgot_password_submit_button',
                                  ),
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
                                            Text(strings.forgotPasswordSending),
                                          ],
                                        )
                                      : Text(strings.forgotPasswordSendButton),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      key: const ValueKey('forgot_password_error_banner'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(Dimens.radiusMd),
      ),
      child: Text(
        message,
        style: theme.textTheme.bodySmall?.copyWith(
          color: colorScheme.onErrorContainer,
        ),
      ),
    );
  }
}
