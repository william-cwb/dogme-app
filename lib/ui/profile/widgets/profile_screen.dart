import 'dart:typed_data';

import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/auth/auth_repository.dart';
import '../../../data/services/api/model/auth_models.dart';
import '../../../routing/routes.dart';
import '../../../utils/result.dart';
import '../../core/localization/app_strings.dart';
import '../../core/localization/locale_controller.dart';
import '../../core/role/user_role_mode_controller.dart';
import '../../core/themes/colors.dart';
import '../../core/themes/dimens.dart';
import '../../core/ui/notifications_bell_button.dart';
import '../view_models/profile_viewmodel.dart';

/// Tela de perfil com alternância de modo, seleção de parceiro e idioma.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.viewModel,
  });

  final ProfileViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final dimens = Dimens.of(context);
    final strings = AppStrings.of(context);
    final roleController = context.watch<UserRoleModeController>();
    final localeController = context.watch<LocaleController>();
    final authRepository = context.watch<AuthRepository>();

    final user = authRepository.currentUser ?? viewModel.user;
    final tenant = authRepository.currentTenant ?? viewModel.tenant;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.navProfile),
        actions: const [
          NotificationsBellButton(),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: dimens.edgeInsetsScreenSymmetric,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: Dimens.maxFormWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 28,
                                backgroundColor: colorScheme.primaryContainer,
                                backgroundImage:
                                    user?.avatarUrl != null &&
                                        user!.avatarUrl!.isNotEmpty
                                    ? NetworkImage(user.avatarUrl!)
                                    : null,
                                child:
                                    user?.avatarUrl == null ||
                                        user!.avatarUrl!.isEmpty
                                    ? Text(
                                        _initialsFor(user?.name),
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                              color: colorScheme.primary,
                                            ),
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user?.name ?? '',
                                      style: theme.textTheme.titleMedium,
                                    ),
                                    if (user != null) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        user.email,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: dogmeColors.inkMuted,
                                            ),
                                      ),
                                    ],
                                    if (user?.phone != null &&
                                        user!.phone!.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        user.phone!,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: dogmeColors.inkMuted,
                                            ),
                                      ),
                                    ],
                                    if (tenant != null) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        '${strings.activeBrandLabel}: ${tenant.name}',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: colorScheme.primary,
                                            ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (user != null) ...[
                            const SizedBox(height: 14),
                            Align(
                              alignment: Alignment.centerRight,
                              child: OutlinedButton.icon(
                                key: const ValueKey('profile_edit_button'),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 40),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                ),
                                onPressed: () =>
                                    _openEditProfileSheet(context, user),
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  size: 16,
                                ),
                                label: Text(strings.profileEditAction),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      key: const ValueKey('profile_partner_tile'),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(Dimens.radiusMd),
                        ),
                        child: Icon(
                          Icons.handshake_outlined,
                          size: 20,
                          color: colorScheme.primary,
                        ),
                      ),
                      title: Text(
                        strings.partnerSectionTitle,
                        style: theme.textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        tenant?.name ?? strings.partnerEmpty,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: dogmeColors.inkMuted,
                        ),
                      ),
                      trailing: Icon(
                        Icons.chevron_right_rounded,
                        color: dogmeColors.inkMuted,
                      ),
                      onTap: () => context.go(Routes.profilePartners),
                    ),
                  ),
                  if (user?.canUseProviderMode == true) ...[
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.roleModeSectionTitle,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              strings.roleModeSectionSubtitle,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: dogmeColors.inkMuted,
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: SegmentedButton<AppRoleMode>(
                                key: const ValueKey(
                                  'profile_role_mode_selector',
                                ),
                                showSelectedIcon: false,
                                segments: [
                                  ButtonSegment<AppRoleMode>(
                                    value: AppRoleMode.petOwner,
                                    icon: const Icon(
                                      Icons.pets_rounded,
                                      size: 18,
                                    ),
                                    label: Text(strings.rolePetOwnerLabel),
                                  ),
                                  ButtonSegment<AppRoleMode>(
                                    value: AppRoleMode.provider,
                                    icon: const Icon(
                                      Icons.storefront_rounded,
                                      size: 18,
                                    ),
                                    label: Text(strings.roleProviderLabel),
                                  ),
                                ],
                                selected: {roleController.mode},
                                onSelectionChanged: (selection) {
                                  if (selection.isNotEmpty) {
                                    roleController.setMode(selection.first);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else if (user?.canBecomeProvider == true) ...[
                    const SizedBox(height: 16),
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        key: const ValueKey('profile_become_provider_tile'),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: colorScheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(
                              Dimens.radiusMd,
                            ),
                          ),
                          child: Icon(
                            Icons.storefront_outlined,
                            size: 20,
                            color: colorScheme.secondary,
                          ),
                        ),
                        title: Text(
                          strings.becomeProviderTitle,
                          style: theme.textTheme.titleSmall,
                        ),
                        subtitle: Text(
                          strings.becomeProviderSubtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: dogmeColors.inkMuted,
                          ),
                        ),
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: dogmeColors.inkMuted,
                        ),
                        onTap: () => context.push(Routes.providerRegister),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: ListenableBuilder(
                        listenable: viewModel.updateLocale,
                        builder: (context, _) {
                          final isUpdating = viewModel.updateLocale.running;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      strings.languageSectionTitle,
                                      style: theme.textTheme.titleMedium,
                                    ),
                                  ),
                                  if (isUpdating)
                                    SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                strings.languageSectionSubtitle,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: dogmeColors.inkMuted,
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: SegmentedButton<AppLocale>(
                                  key: const ValueKey(
                                    'profile_locale_selector',
                                  ),
                                  showSelectedIcon: false,
                                  segments: [
                                    for (final appLocale in AppLocale.values)
                                      ButtonSegment<AppLocale>(
                                        value: appLocale,
                                        label: Text(appLocale.shortLabel),
                                        tooltip: appLocale.nativeName,
                                      ),
                                  ],
                                  selected: {localeController.appLocale},
                                  onSelectionChanged: isUpdating
                                      ? null
                                      : (selection) {
                                          if (selection.isNotEmpty) {
                                            viewModel.updateLocale.execute(
                                              selection.first,
                                            );
                                          }
                                        },
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                localeController.appLocale.nativeName,
                                key: const ValueKey('profile_locale_name'),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: dogmeColors.inkMuted,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ListenableBuilder(
                    listenable: viewModel.logout,
                    builder: (context, _) {
                      final isRunning = viewModel.logout.running;
                      return OutlinedButton.icon(
                        key: const ValueKey('profile_logout_button'),
                        onPressed: isRunning ? null : viewModel.logout.execute,
                        icon: isRunning
                            ? SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: colorScheme.error,
                                ),
                              )
                            : Icon(
                                Icons.logout_rounded,
                                color: colorScheme.error,
                              ),
                        label: Text(
                          strings.logoutButton,
                          style: TextStyle(color: colorScheme.error),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openEditProfileSheet(
    BuildContext context,
    UserModel user,
  ) async {
    final strings = AppStrings.of(context);
    final payload = await showModalBottomSheet<UpdateProfileRequest>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _EditProfileSheet(user: user),
    );

    if (payload == null || !context.mounted) return;

    await viewModel.updateProfile.execute(payload);
    if (!context.mounted) return;

    switch (viewModel.updateProfile.result) {
      case Ok():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.profileUpdatedSuccess)),
        );
      case Error(:final error):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error)),
        );
      case null:
        break;
    }
  }

  String _initialsFor(String? name) {
    final trimmed = name?.trim() ?? '';
    if (trimmed.isEmpty) return 'D';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.user});

  final UserModel user;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  static final _e164Regex = RegExp(r'^\+[1-9]\d{7,14}$');

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  final _imagePicker = ImagePicker();

  Uint8List? _pickedBytes;
  String? _pickedFilename;
  String? _pickedMimeType;
  bool _removeAvatar = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _phoneController = TextEditingController(text: widget.user.phone ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final file = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (file == null || !mounted) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;

    final lower = file.name.toLowerCase();
    final mime = lower.endsWith('.png')
        ? 'image/png'
        : lower.endsWith('.webp')
        ? 'image/webp'
        : 'image/jpeg';

    setState(() {
      _pickedBytes = bytes;
      _pickedFilename = file.name;
      _pickedMimeType = mime;
      _removeAvatar = false;
    });
  }

  void _submit() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    Navigator.of(context).pop(
      UpdateProfileRequest(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        avatarBytes: _pickedBytes,
        avatarFilename: _pickedFilename,
        avatarMimeType: _pickedMimeType,
        removeAvatar: _removeAvatar,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    final hasExistingAvatar =
        !_removeAvatar &&
        widget.user.avatarUrl != null &&
        widget.user.avatarUrl!.isNotEmpty;
    final hasAnyPhoto = _pickedBytes != null || hasExistingAvatar;

    ImageProvider? avatarProvider;
    if (_pickedBytes != null) {
      avatarProvider = MemoryImage(_pickedBytes!);
    } else if (hasExistingAvatar) {
      avatarProvider = NetworkImage(widget.user.avatarUrl!);
    }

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
                strings.profileEditTitle,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: colorScheme.primaryContainer,
                    backgroundImage: avatarProvider,
                    child: avatarProvider == null
                        ? Icon(
                            Icons.person_outline_rounded,
                            color: colorScheme.primary,
                            size: 28,
                          )
                        : null,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          key: const ValueKey('profile_change_photo_button'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 40),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                          ),
                          onPressed: _pickPhoto,
                          icon: const Icon(
                            Icons.photo_camera_outlined,
                            size: 16,
                          ),
                          label: Text(strings.profileChangePhoto),
                        ),
                        if (hasAnyPhoto)
                          TextButton.icon(
                            key: const ValueKey('profile_remove_photo_button'),
                            onPressed: () {
                              setState(() {
                                _pickedBytes = null;
                                _pickedFilename = null;
                                _pickedMimeType = null;
                                _removeAvatar = true;
                              });
                            },
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: 16,
                              color: colorScheme.error,
                            ),
                            label: Text(
                              strings.profileRemovePhoto,
                              style: TextStyle(color: colorScheme.error),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey('profile_edit_name_field'),
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: strings.fullNameLabel,
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return strings.fullNameRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const ValueKey('profile_edit_phone_field'),
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: strings.profilePhoneLabel,
                  hintText: strings.profilePhoneHint,
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) return null;
                  if (!_e164Regex.hasMatch(trimmed)) {
                    return strings.profilePhoneInvalid;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              FilledButton(
                key: const ValueKey('profile_edit_save_button'),
                onPressed: _submit,
                child: Text(strings.profileSaveButton),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
