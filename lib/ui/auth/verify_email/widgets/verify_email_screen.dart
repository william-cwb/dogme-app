import 'package:material_ui/material_ui.dart';

import '../../../../utils/result.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/themes/colors.dart';
import '../../../core/themes/dimens.dart';
import '../view_models/verify_email_viewmodel.dart';

/// Tela exibida após cadastro por e-mail enquanto a conta aguarda validação pelo link enviado.
class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({
    super.key,
    required this.viewModel,
  });

  final VerifyEmailViewModel viewModel;

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen>
    with WidgetsBindingObserver {
  String? _statusBanner;
  bool _isErrorBanner = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.viewModel.checkStatus.addListener(_onCheckStatusResult);
    widget.viewModel.resendEmail.addListener(_onResendResult);
  }

  @override
  void didUpdateWidget(covariant VerifyEmailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewModel != widget.viewModel) {
      oldWidget.viewModel.checkStatus.removeListener(_onCheckStatusResult);
      oldWidget.viewModel.resendEmail.removeListener(_onResendResult);
      widget.viewModel.checkStatus.addListener(_onCheckStatusResult);
      widget.viewModel.resendEmail.addListener(_onResendResult);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.viewModel.checkStatus.removeListener(_onCheckStatusResult);
    widget.viewModel.resendEmail.removeListener(_onResendResult);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        !widget.viewModel.checkStatus.running) {
      widget.viewModel.checkStatus.execute();
    }
  }

  void _onCheckStatusResult() {
    if (!mounted) return;
    final command = widget.viewModel.checkStatus;
    final result = command.result;
    if (result == null) return;

    final strings = AppStrings.of(context);
    switch (result) {
      case Ok(:final value):
        command.clearResult();
        if (value != true) {
          setState(() {
            _statusBanner = strings.verifyEmailNotVerifiedYet;
            _isErrorBanner = true;
          });
        }
      case Error(:final error):
        command.clearResult();
        setState(() {
          _statusBanner = error;
          _isErrorBanner = true;
        });
    }
  }

  void _onResendResult() {
    if (!mounted) return;
    final command = widget.viewModel.resendEmail;
    final result = command.result;
    if (result == null) return;

    final strings = AppStrings.of(context);
    switch (result) {
      case Ok():
        command.clearResult();
        setState(() {
          _statusBanner = strings.verifyEmailResentSuccess;
          _isErrorBanner = false;
        });
      case Error(:final error):
        command.clearResult();
        setState(() {
          _statusBanner = error;
          _isErrorBanner = true;
        });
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
        title: Text(strings.verifyEmailTitle),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: dimens.edgeInsetsScreenSymmetric,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: Dimens.maxFormWidth),
              child: ListenableBuilder(
                listenable: Listenable.merge([
                  widget.viewModel.checkStatus,
                  widget.viewModel.resendEmail,
                  widget.viewModel.logout,
                ]),
                builder: (context, _) {
                  final isChecking = widget.viewModel.checkStatus.running;
                  final isResending = widget.viewModel.resendEmail.running;
                  final isLoggingOut = widget.viewModel.logout.running;
                  final isBusy = isChecking || isResending || isLoggingOut;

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
                                Icons.mark_email_unread_outlined,
                                size: 32,
                                color: colorScheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            strings.verifyEmailTitle,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            strings.verifyEmailDescription(
                              widget.viewModel.email,
                            ),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: dogmeColors.inkMuted,
                            ),
                          ),
                          if (_statusBanner != null) ...[
                            const SizedBox(height: 16),
                            Container(
                              key: const ValueKey('verify_email_status_banner'),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: _isErrorBanner
                                    ? colorScheme.errorContainer
                                    : colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(
                                  Dimens.radiusMd,
                                ),
                              ),
                              child: Text(
                                _statusBanner!,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: _isErrorBanner
                                      ? colorScheme.onErrorContainer
                                      : colorScheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          FilledButton(
                            key: const ValueKey('verify_email_check_button'),
                            onPressed: isBusy
                                ? null
                                : () {
                                    setState(() => _statusBanner = null);
                                    widget.viewModel.checkStatus.execute();
                                  },
                            child: isChecking
                                ? Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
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
                                      Text(strings.verifyEmailChecking),
                                    ],
                                  )
                                : Text(strings.verifyEmailCheckButton),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            key: const ValueKey('verify_email_resend_button'),
                            onPressed: isBusy
                                ? null
                                : () {
                                    setState(() => _statusBanner = null);
                                    widget.viewModel.resendEmail.execute();
                                  },
                            child: isResending
                                ? Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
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
                                      Text(strings.verifyEmailResending),
                                    ],
                                  )
                                : Text(strings.verifyEmailResendButton),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            key: const ValueKey('verify_email_logout_button'),
                            onPressed: isBusy
                                ? null
                                : () => widget.viewModel.logout.execute(),
                            child: Text(strings.verifyEmailUseAnotherAccount),
                          ),
                        ],
                      ),
                    ),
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
