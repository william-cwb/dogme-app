import 'package:material_ui/material_ui.dart';

import '../../../../data/services/api/model/provider_models.dart';
import '../../../../utils/result.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/themes/dimens.dart';
import '../view_models/provider_manage_viewmodel.dart';
import 'provider_members_section.dart';

/// Tela dedicada para gerenciar a equipe (membros e convites) de um estabelecimento.
class ProviderMembersScreen extends StatefulWidget {
  const ProviderMembersScreen({
    super.key,
    required this.viewModel,
  });

  final ProviderManageViewModel viewModel;

  @override
  State<ProviderMembersScreen> createState() => _ProviderMembersScreenState();
}

class _ProviderMembersScreenState extends State<ProviderMembersScreen> {
  Future<void> _openInviteMemberSheet() async {
    final strings = AppStrings.of(context);
    final payload = await showModalBottomSheet<InviteProviderMemberRequest>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const InviteProviderMemberSheet(),
    );

    if (!mounted || payload == null) return;

    await widget.viewModel.inviteMember.execute(payload);
    if (!mounted) return;

    switch (widget.viewModel.inviteMember.result) {
      case Ok():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.providerMemberInviteSentSuccess)),
        );
      case Error(:final error):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error)),
        );
      case null:
        break;
    }
  }

  Future<void> _handleToggleMemberStatus(ProviderMemberModel member) async {
    final strings = AppStrings.of(context);
    await widget.viewModel.updateMember.execute((
      memberId: member.id,
      request: UpdateProviderMemberRequest(
        status: member.isActive ? 'inactive' : 'active',
      ),
    ));
    if (!mounted) return;

    switch (widget.viewModel.updateMember.result) {
      case Ok():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.providerMemberUpdatedSuccess)),
        );
      case Error(:final error):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error)),
        );
      case null:
        break;
    }
  }

  Future<void> _openEditMemberSheet(ProviderMemberModel member) async {
    final strings = AppStrings.of(context);
    final payload = await showModalBottomSheet<UpdateProviderMemberRequest>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => EditProviderMemberSheet(member: member),
    );

    if (!mounted || payload == null) return;

    await widget.viewModel.updateMember.execute((
      memberId: member.id,
      request: payload,
    ));
    if (!mounted) return;

    switch (widget.viewModel.updateMember.result) {
      case Ok():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.providerMemberUpdatedSuccess)),
        );
      case Error(:final error):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error)),
        );
      case null:
        break;
    }
  }

  Future<void> _handleRevokeMemberInvitation(
    ProviderMemberInvitationModel invitation,
  ) async {
    final token = invitation.token;
    if (token == null || token.isEmpty) return;

    final strings = AppStrings.of(context);
    await widget.viewModel.revokeMemberInvitation.execute(token);
    if (!mounted) return;

    switch (widget.viewModel.revokeMemberInvitation.result) {
      case Ok():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(strings.providerMemberInvitationRevokedSuccess),
          ),
        );
      case Error(:final error):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error)),
        );
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dimens = Dimens.of(context);
    final strings = AppStrings.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.viewModel,
        widget.viewModel.inviteMember,
        widget.viewModel.updateMember,
        widget.viewModel.revokeMemberInvitation,
      ]),
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(strings.providerManageTabMembers),
          ),
          floatingActionButton: FloatingActionButton.extended(
            key: const ValueKey('provider_manage_invite_member_fab'),
            onPressed: widget.viewModel.inviteMember.running
                ? null
                : _openInviteMemberSheet,
            icon: const Icon(Icons.person_add_alt_1_outlined),
            label: Text(strings.providerMemberInviteButton),
          ),
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: widget.viewModel.loadAll.execute,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: dimens.edgeInsetsScreenSymmetric,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: Dimens.maxFormWidth,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 72),
                      child: ProviderMembersSection(
                        members: widget.viewModel.members,
                        pendingInvitations: widget.viewModel.memberInvitations,
                        isUpdating:
                            widget.viewModel.updateMember.running ||
                            widget.viewModel.revokeMemberInvitation.running,
                        onToggleMemberStatus: _handleToggleMemberStatus,
                        onEditMember: _openEditMemberSheet,
                        onRevokeInvitation: _handleRevokeMemberInvitation,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
