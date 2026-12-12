import 'package:material_ui/material_ui.dart';

import '../../../../data/services/api/model/pet_models.dart';
import '../../../../utils/result.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/themes/colors.dart';
import '../../../core/themes/dimens.dart';
import '../view_models/pet_invite_viewmodel.dart';

/// Tela dedicada para convidar contas por e-mail e gerenciar usuários convidados de um pet.
class PetInviteScreen extends StatefulWidget {
  const PetInviteScreen({
    super.key,
    required this.viewModel,
  });

  final PetInviteViewModel viewModel;

  @override
  State<PetInviteScreen> createState() => _PetInviteScreenState();
}

class _PetInviteScreenState extends State<PetInviteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_loadInitialData);
  }

  Future<void> _loadInitialData() async {
    await widget.viewModel.loadPet.execute();
    if (!mounted) return;
    await widget.viewModel.loadGuests.execute();
  }

  @override
  void dispose() {
    _emailController.dispose();
    widget.viewModel.dispose();
    super.dispose();
  }

  Future<void> _handleSend() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final command = widget.viewModel.sendInvitation;
    if (command.running) return;

    FocusScope.of(context).unfocus();
    await command.execute(_emailController.text.trim());
    if (!mounted) return;

    if (command.completed) {
      final strings = AppStrings.of(context);
      command.clearResult();
      _emailController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.petInviteSentSuccess)),
      );
    }
  }

  Future<void> _confirmAndRemoveGuest(PetGuestModel guest) async {
    final command = widget.viewModel.removeGuest;
    if (command.running) return;

    final strings = AppStrings.of(context);
    final displayName = guest.name.trim().isNotEmpty ? guest.name : guest.email;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colorScheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: Text(strings.petGuestRemoveDialogTitle),
          content: Text(strings.petGuestRemoveDialogMessage(displayName)),
          actions: [
            TextButton(
              key: const ValueKey('pet_guest_remove_cancel_button'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(strings.cancelButton),
            ),
            FilledButton(
              key: const ValueKey('pet_guest_remove_confirm_button'),
              style: FilledButton.styleFrom(
                backgroundColor: colorScheme.error,
                foregroundColor: colorScheme.onError,
                minimumSize: const Size(0, 40),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(strings.petGuestRemoveConfirmButton),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    await command.execute(guest.id);
    if (!mounted) return;

    if (command.completed) {
      command.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.petGuestRemovedSuccess)),
      );
    }
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year.toString().padLeft(4, '0');
    return '$day/$month/$year';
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
        title: Text(strings.petInviteTitle),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([
            widget.viewModel,
            widget.viewModel.loadPet,
            widget.viewModel.loadGuests,
            widget.viewModel.sendInvitation,
            widget.viewModel.removeGuest,
          ]),
          builder: (context, _) {
            final pet = widget.viewModel.pet;
            final isLoadingPet =
                widget.viewModel.loadPet.running && pet == null;
            final loadError = switch (widget.viewModel.loadPet.result) {
              Error(:final error) => error,
              _ => null,
            };

            if (isLoadingPet) {
              return const Center(child: CircularProgressIndicator());
            }

            if (loadError != null && pet == null) {
              return Center(
                child: Padding(
                  padding: dimens.edgeInsetsScreenSymmetric,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: Dimens.maxFormWidth,
                    ),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              size: 40,
                              color: colorScheme.error,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              loadError,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: _loadInitialData,
                              child: Text(strings.retryButton),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }

            final isOwner = widget.viewModel.isOwner;
            final isSending = widget.viewModel.sendInvitation.running;
            final sendError = switch (widget.viewModel.sendInvitation.result) {
              Error(:final error) => error,
              _ => null,
            };
            final isLoadingGuests = widget.viewModel.loadGuests.running;
            final guestsError = switch (widget.viewModel.loadGuests.result) {
              Error(:final error) => error,
              _ => null,
            };
            final removeError = switch (widget.viewModel.removeGuest.result) {
              Error(:final error) => error,
              _ => null,
            };
            final guests = widget.viewModel.guests;
            final sentInvitations = widget.viewModel.sentInvitations;

            return SingleChildScrollView(
              padding: dimens.edgeInsetsScreenSymmetric,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: Dimens.maxFormWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (pet != null) ...[
                        _PetSummaryCard(pet: pet),
                        const SizedBox(height: 20),
                      ],
                      if (isOwner) ...[
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    strings.petInviteSubtitle,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: dogmeColors.inkMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  if (sendError != null &&
                                      sendError.isNotEmpty) ...[
                                    _ErrorBanner(
                                      key: const ValueKey(
                                        'pet_invite_error_banner',
                                      ),
                                      message: sendError,
                                    ),
                                    const SizedBox(height: 12),
                                  ],
                                  TextFormField(
                                    key: const ValueKey(
                                      'pet_invite_email_field',
                                    ),
                                    controller: _emailController,
                                    enabled: !isSending,
                                    keyboardType: TextInputType.emailAddress,
                                    autocorrect: false,
                                    textInputAction: TextInputAction.done,
                                    onChanged: (_) {
                                      if (widget
                                          .viewModel
                                          .sendInvitation
                                          .error) {
                                        widget.viewModel.sendInvitation
                                            .clearResult();
                                      }
                                    },
                                    onFieldSubmitted: (_) => _handleSend(),
                                    decoration: InputDecoration(
                                      labelText: strings.petInviteEmailLabel,
                                      hintText: strings.petInviteEmailHint,
                                      prefixIcon: const Icon(
                                        Icons.mail_outline_rounded,
                                      ),
                                    ),
                                    validator: (value) {
                                      final trimmed = value?.trim() ?? '';
                                      if (trimmed.isEmpty) {
                                        return strings.emailRequired;
                                      }
                                      if (!_emailRegex.hasMatch(trimmed)) {
                                        return strings.emailInvalid;
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                  FilledButton(
                                    key: const ValueKey(
                                      'pet_invite_send_button',
                                    ),
                                    onPressed: isSending ? null : _handleSend,
                                    child: isSending
                                        ? Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              SizedBox(
                                                width: 18,
                                                height: 18,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2.2,
                                                      color:
                                                          colorScheme.onPrimary,
                                                    ),
                                              ),
                                              const SizedBox(width: 10),
                                              Text(
                                                strings.petInviteSendingButton,
                                              ),
                                            ],
                                          )
                                        : Text(strings.petInviteSendButton),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                      Text(
                        strings.petGuestsSectionTitle,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      if (removeError != null && removeError.isNotEmpty) ...[
                        _ErrorBanner(
                          key: const ValueKey('pet_guest_remove_error_banner'),
                          message: removeError,
                        ),
                        const SizedBox(height: 8),
                      ],
                      if (isLoadingGuests && guests.isEmpty)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        )
                      else if (guestsError != null && guests.isEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Text(
                                  guestsError,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colorScheme.error,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextButton(
                                  onPressed:
                                      widget.viewModel.loadGuests.execute,
                                  child: Text(strings.retryButton),
                                ),
                              ],
                            ),
                          ),
                        )
                      else if (guests.isEmpty)
                        Card(
                          key: const ValueKey('pet_guests_empty'),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                              strings.petGuestsEmpty,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: dogmeColors.inkMuted,
                              ),
                            ),
                          ),
                        )
                      else
                        Card(
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              for (var i = 0; i < guests.length; i++) ...[
                                if (i > 0) const Divider(),
                                _PetGuestTile(
                                  guest: guests[i],
                                  canRemove: isOwner,
                                  isRemoving:
                                      widget.viewModel.removingGuestId ==
                                      guests[i].id,
                                  removeTooltip: strings.petGuestRemoveTooltip,
                                  onRemove: () =>
                                      _confirmAndRemoveGuest(guests[i]),
                                ),
                              ],
                            ],
                          ),
                        ),
                      if (sentInvitations.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Text(
                          strings.petInviteSentListTitle,
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        Card(
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              for (
                                var i = 0;
                                i < sentInvitations.length;
                                i++
                              ) ...[
                                if (i > 0) const Divider(),
                                _SentInvitationTile(
                                  invitation: sentInvitations[i],
                                  statusLabel: strings.petInviteStatusPending,
                                  expiresText:
                                      sentInvitations[i].expiresAt != null
                                      ? strings.petInviteExpiresOn(
                                          _formatDate(
                                            sentInvitations[i].expiresAt!,
                                          ),
                                        )
                                      : null,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({
    super.key,
    required this.message,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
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

class _PetSummaryCard extends StatelessWidget {
  const _PetSummaryCard({required this.pet});

  final PetModel pet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final photoUrl = pet.displayPhotoUrl;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(Dimens.radiusMd),
              ),
              clipBehavior: Clip.antiAlias,
              child: photoUrl != null
                  ? Image.network(
                      photoUrl,
                      fit: BoxFit.cover,
                      width: 48,
                      height: 48,
                      errorBuilder: (_, _, _) => Icon(
                        Icons.pets_rounded,
                        size: 24,
                        color: colorScheme.primary,
                      ),
                    )
                  : Icon(
                      Icons.pets_rounded,
                      size: 24,
                      color: colorScheme.primary,
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                pet.name,
                style: theme.textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PetGuestTile extends StatelessWidget {
  const _PetGuestTile({
    required this.guest,
    required this.canRemove,
    required this.isRemoving,
    required this.removeTooltip,
    required this.onRemove,
  });

  final PetGuestModel guest;
  final bool canRemove;
  final bool isRemoving;
  final String removeTooltip;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;

    final displayName = guest.name.trim().isNotEmpty ? guest.name : guest.email;
    final initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';

    return ListTile(
      key: ValueKey('pet_guest_tile_${guest.id}'),
      leading: CircleAvatar(
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.primary,
        backgroundImage: guest.avatarUrl != null
            ? NetworkImage(guest.avatarUrl!)
            : null,
        child: guest.avatarUrl == null
            ? Text(
                initial,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: colorScheme.primary,
                ),
              )
            : null,
      ),
      title: Text(displayName, style: theme.textTheme.titleSmall),
      subtitle: Text(
        guest.email,
        style: theme.textTheme.bodySmall?.copyWith(
          color: dogmeColors.inkMuted,
        ),
      ),
      trailing: canRemove
          ? isRemoving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : IconButton(
                    key: ValueKey('pet_guest_remove_button_${guest.id}'),
                    tooltip: removeTooltip,
                    onPressed: onRemove,
                    icon: Icon(
                      Icons.person_remove_outlined,
                      size: 20,
                      color: colorScheme.error,
                    ),
                  )
          : null,
    );
  }
}

class _SentInvitationTile extends StatelessWidget {
  const _SentInvitationTile({
    required this.invitation,
    required this.statusLabel,
    this.expiresText,
  });

  final PetInvitationModel invitation;
  final String statusLabel;
  final String? expiresText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;

    return ListTile(
      key: ValueKey('pet_sent_invitation_${invitation.id}'),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(Dimens.radiusMd),
        ),
        child: Icon(
          Icons.mark_email_read_outlined,
          size: 20,
          color: colorScheme.primary,
        ),
      ),
      title: Text(
        invitation.email,
        style: theme.textTheme.titleSmall,
      ),
      subtitle: expiresText != null
          ? Text(
              expiresText!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: dogmeColors.inkMuted,
              ),
            )
          : null,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: dogmeColors.warningSoft,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          statusLabel,
          style: theme.textTheme.labelSmall?.copyWith(
            color: dogmeColors.warning,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
