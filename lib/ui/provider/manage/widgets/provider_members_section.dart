import 'package:material_ui/material_ui.dart';

import '../../../../data/services/api/model/provider_models.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/themes/colors.dart';
import '../../../core/themes/dimens.dart';

/// Seção de gestão da equipe (somente para estabelecimentos `organization`).
class ProviderMembersSection extends StatelessWidget {
  const ProviderMembersSection({
    super.key,
    required this.members,
    required this.pendingInvitations,
    required this.isUpdating,
    required this.onToggleMemberStatus,
    required this.onEditMember,
    required this.onRevokeInvitation,
  });

  final List<ProviderMemberModel> members;
  final List<ProviderMemberInvitationModel> pendingInvitations;
  final bool isUpdating;
  final void Function(ProviderMemberModel member) onToggleMemberStatus;
  final void Function(ProviderMemberModel member) onEditMember;
  final void Function(ProviderMemberInvitationModel invitation)
  onRevokeInvitation;

  String _roleLabel(AppStrings strings, ProviderMemberRole role) {
    return switch (role) {
      ProviderMemberRole.manager => strings.providerMemberRoleManager,
      ProviderMemberRole.staff => strings.providerMemberRoleStaff,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final strings = AppStrings.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (members.isEmpty)
          Card(
            key: const ValueKey('provider_members_empty_state'),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(Dimens.radiusLg),
                    ),
                    child: Icon(
                      Icons.group_outlined,
                      size: 28,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    strings.providerMemberEmptyTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    strings.providerMemberEmptySubtitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: dogmeColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          for (final member in members) ...[
            Card(
              key: ValueKey('provider_member_card_${member.id}'),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: colorScheme.primaryContainer,
                          backgroundImage: member.userAvatarUrl != null
                              ? NetworkImage(member.userAvatarUrl!)
                              : null,
                          child: member.userAvatarUrl == null
                              ? Text(
                                  member.userName.isNotEmpty
                                      ? member.userName[0].toUpperCase()
                                      : 'M',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: colorScheme.primary,
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                member.userName.isNotEmpty
                                    ? member.userName
                                    : member.userEmail,
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                member.userEmail,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: dogmeColors.inkMuted,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  _MemberBadge(
                                    label: _roleLabel(strings, member.role),
                                    backgroundColor:
                                        colorScheme.primaryContainer,
                                    foregroundColor: colorScheme.primary,
                                  ),
                                  _MemberBadge(
                                    label: member.isActive
                                        ? strings.providerMemberStatusActive
                                        : strings.providerMemberStatusInactive,
                                    backgroundColor: member.isActive
                                        ? dogmeColors.successSoft
                                        : dogmeColors.surfaceSubtle,
                                    foregroundColor: member.isActive
                                        ? dogmeColors.success
                                        : dogmeColors.inkMuted,
                                  ),
                                  if (member.professionalLicense != null)
                                    _MemberBadge(
                                      label: member.professionalLicense!,
                                      backgroundColor:
                                          dogmeColors.surfaceSubtle,
                                      foregroundColor:
                                          colorScheme.onSurfaceVariant,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1),
                    const SizedBox(height: 8),
                    Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        TextButton.icon(
                          key: ValueKey('provider_member_toggle_${member.id}'),
                          onPressed: isUpdating
                              ? null
                              : () => onToggleMemberStatus(member),
                          icon: Icon(
                            member.isActive
                                ? Icons.pause_circle_outline_rounded
                                : Icons.play_circle_outline_rounded,
                            size: 18,
                            color: member.isActive
                                ? colorScheme.error
                                : dogmeColors.success,
                          ),
                          label: Text(
                            member.isActive
                                ? strings.providerMemberDeactivateAction
                                : strings.providerMemberActivateAction,
                            style: TextStyle(
                              color: member.isActive
                                  ? colorScheme.error
                                  : dogmeColors.success,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          key: ValueKey('provider_member_edit_${member.id}'),
                          onPressed: isUpdating
                              ? null
                              : () => onEditMember(member),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: Text(strings.providerMemberEditTitle),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        if (pendingInvitations.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            strings.providerMemberPendingInvitationsTitle,
            style: theme.textTheme.titleSmall?.copyWith(
              color: dogmeColors.inkMuted,
            ),
          ),
          const SizedBox(height: 8),
          for (final inv in pendingInvitations) ...[
            Card(
              key: ValueKey('provider_member_invite_${inv.id}'),
              child: ListTile(
                leading: const Icon(Icons.mail_outline_rounded),
                title: Text(inv.email),
                subtitle: Text(
                  [
                    _roleLabel(strings, inv.role),
                    if (inv.professionalLicense != null)
                      inv.professionalLicense!,
                  ].join(' · '),
                ),
                trailing: inv.canRevoke && inv.token != null
                    ? TextButton(
                        key: ValueKey('provider_member_revoke_${inv.id}'),
                        onPressed: isUpdating
                            ? null
                            : () => onRevokeInvitation(inv),
                        child: Text(
                          strings.providerMemberRevokeInviteAction,
                          style: TextStyle(color: colorScheme.error),
                        ),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ],
    );
  }
}

class _MemberBadge extends StatelessWidget {
  const _MemberBadge({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: foregroundColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Modal para convidar novo membro (`manager` ou `staff`) para o estabelecimento.
class InviteProviderMemberSheet extends StatefulWidget {
  const InviteProviderMemberSheet({super.key});

  @override
  State<InviteProviderMemberSheet> createState() =>
      _InviteProviderMemberSheetState();
}

class _InviteProviderMemberSheetState extends State<InviteProviderMemberSheet> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _licenseController = TextEditingController();
  ProviderMemberRole _role = ProviderMemberRole.staff;

  @override
  void dispose() {
    _emailController.dispose();
    _licenseController.dispose();
    super.dispose();
  }

  void _submit() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    Navigator.of(context).pop(
      InviteProviderMemberRequest(
        email: _emailController.text.trim(),
        role: _role,
        professionalLicense: _licenseController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.providerMemberInviteTitle,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey('invite_member_email_field'),
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: strings.emailLabel,
                  hintText: strings.emailHint,
                  prefixIcon: const Icon(Icons.mail_outline_rounded),
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) return strings.emailRequired;
                  if (!trimmed.contains('@') || !trimmed.contains('.')) {
                    return strings.emailInvalid;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              Text(
                strings.providerMemberRoleLabel,
                style: theme.textTheme.labelMedium,
              ),
              const SizedBox(height: 8),
              SegmentedButton<ProviderMemberRole>(
                key: const ValueKey('invite_member_role_selector'),
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: ProviderMemberRole.manager,
                    label: Text(strings.providerMemberRoleManager),
                  ),
                  ButtonSegment(
                    value: ProviderMemberRole.staff,
                    label: Text(strings.providerMemberRoleStaff),
                  ),
                ],
                selected: {_role},
                onSelectionChanged: (values) {
                  if (values.isNotEmpty) {
                    setState(() => _role = values.first);
                  }
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const ValueKey('invite_member_license_field'),
                controller: _licenseController,
                decoration: InputDecoration(
                  labelText: strings.providerMemberLicenseLabel,
                  prefixIcon: const Icon(Icons.badge_outlined),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                key: const ValueKey('invite_member_submit_button'),
                onPressed: _submit,
                child: Text(strings.providerMemberInviteButton),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Modal para editar papel (`manager`/`staff`), registro profissional e status de um membro.
class EditProviderMemberSheet extends StatefulWidget {
  const EditProviderMemberSheet({
    super.key,
    required this.member,
  });

  final ProviderMemberModel member;

  @override
  State<EditProviderMemberSheet> createState() =>
      _EditProviderMemberSheetState();
}

class _EditProviderMemberSheetState extends State<EditProviderMemberSheet> {
  late final TextEditingController _licenseController;
  late ProviderMemberRole _role;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    _licenseController = TextEditingController(
      text: widget.member.professionalLicense ?? '',
    );
    _role = widget.member.role;
    _isActive = widget.member.isActive;
  }

  @override
  void dispose() {
    _licenseController.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.of(context).pop(
      UpdateProviderMemberRequest(
        role: _role,
        status: _isActive ? 'active' : 'inactive',
        professionalLicense: _licenseController.text.trim(),
        includeProfessionalLicense: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${strings.providerMemberEditTitle} · ${widget.member.userName}',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Text(
              strings.providerMemberRoleLabel,
              style: theme.textTheme.labelMedium,
            ),
            const SizedBox(height: 8),
            SegmentedButton<ProviderMemberRole>(
              key: const ValueKey('edit_member_role_selector'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: ProviderMemberRole.manager,
                  label: Text(strings.providerMemberRoleManager),
                ),
                ButtonSegment(
                  value: ProviderMemberRole.staff,
                  label: Text(strings.providerMemberRoleStaff),
                ),
              ],
              selected: {_role},
              onSelectionChanged: (values) {
                if (values.isNotEmpty) {
                  setState(() => _role = values.first);
                }
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const ValueKey('edit_member_license_field'),
              controller: _licenseController,
              decoration: InputDecoration(
                labelText: strings.providerMemberLicenseLabel,
                prefixIcon: const Icon(Icons.badge_outlined),
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile.adaptive(
              key: const ValueKey('edit_member_active_switch'),
              contentPadding: EdgeInsets.zero,
              value: _isActive,
              onChanged: (v) => setState(() => _isActive = v),
              title: Text(strings.providerMemberStatusActive),
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: const ValueKey('edit_member_save_button'),
              onPressed: _submit,
              child: Text(strings.profileSaveButton),
            ),
          ],
        ),
      ),
    );
  }
}
