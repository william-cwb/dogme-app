import 'package:dogme_app/data/services/api/model/auth_models.dart';
import 'package:material_ui/material_ui.dart';

class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, this.user});

  final UserModel? user;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return CircleAvatar(
      radius: 28,
      backgroundColor: colorScheme.primaryContainer,
      backgroundImage:
          user?.thumbnailUrl != null && user!.thumbnailUrl!.isNotEmpty
          ? user?.thumbnailUrl != null
                ? NetworkImage(user!.thumbnailUrl!)
                : null
          : null,
      child: user?.thumbnailUrl == null || user!.thumbnailUrl!.isEmpty
          ? Text(
              _initialsFor(user?.name),
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.primary,
              ),
            )
          : null,
    );
  }

  String _initialsFor(String? name) {
    final trimmed = name?.trim() ?? '';
    if (trimmed.isEmpty) return 'D';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
