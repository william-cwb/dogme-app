import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/notifications/notification_repository.dart';
import '../../../data/services/api/model/notification_models.dart';
import '../../../routing/notification_navigator.dart';
import '../../../utils/result.dart';
import '../../core/localization/app_strings.dart';
import '../../core/role/user_role_mode_controller.dart';
import '../../core/themes/colors.dart';
import '../../core/themes/dimens.dart';
import '../view_models/notifications_viewmodel.dart';

/// Tela de listagem de notificações com filtros, marcar como lida e navegação contextual.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.viewModel,
  });

  final NotificationsViewModel viewModel;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String? _markingId;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(
      () => widget.viewModel.load.execute(widget.viewModel.filter),
    );
  }

  Future<void> _handleRefresh() async {
    await widget.viewModel.load.execute(widget.viewModel.filter);
  }

  Future<void> _handleFilterChange(NotificationFilter nextFilter) async {
    if (widget.viewModel.load.running) return;
    await widget.viewModel.load.execute(nextFilter);
  }

  Future<void> _handleMarkAsRead(AppNotification notification) async {
    if (notification.isRead || widget.viewModel.markAsRead.running) return;
    setState(() {
      _markingId = notification.id;
    });
    try {
      await widget.viewModel.markAsRead.execute(notification.id);
    } finally {
      if (mounted) {
        setState(() {
          _markingId = null;
        });
      }
    }
  }

  Future<void> _handleOpenNotification(AppNotification notification) async {
    if (!notification.isRead) {
      await _handleMarkAsRead(notification);
    }
    if (!mounted) return;

    await NotificationRouter.open(
      context,
      notification,
      roleModeController: context.read<UserRoleModeController>(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final dimens = Dimens.of(context);
    final strings = AppStrings.of(context);
    final repository = context.watch<NotificationRepository>();

    final items = repository.items;
    final unreadCount = repository.unreadCount;
    final activeFilter = repository.filter;
    final hasMore = repository.hasMore;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.notificationsTitle),
        actions: [
          ListenableBuilder(
            listenable: widget.viewModel.markAllAsRead,
            builder: (context, _) {
              final isRunning = widget.viewModel.markAllAsRead.running;
              if (unreadCount == 0 && !isRunning) {
                return const SizedBox.shrink();
              }
              return TextButton(
                key: const ValueKey('notifications_mark_all_button'),
                onPressed: isRunning
                    ? null
                    : widget.viewModel.markAllAsRead.execute,
                child: isRunning
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.primary,
                        ),
                      )
                    : Text(strings.notificationsMarkAllRead),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([
            widget.viewModel.load,
            widget.viewModel.loadMore,
            widget.viewModel.markAsRead,
            widget.viewModel.markAllAsRead,
          ]),
          builder: (context, _) {
            final isLoading = widget.viewModel.load.running;
            final isLoadingMore = widget.viewModel.loadMore.running;
            final loadError = switch (widget.viewModel.load.result) {
              Error(:final error) => error,
              _ => null,
            };

            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    dimens.paddingScreenHorizontal,
                    12,
                    dimens.paddingScreenHorizontal,
                    12,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: Dimens.maxFormWidth,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<NotificationFilter>(
                        key: const ValueKey('notifications_filter_selector'),
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(
                            value: NotificationFilter.all,
                            label: Text(strings.notificationsFilterAll),
                          ),
                          ButtonSegment(
                            value: NotificationFilter.unread,
                            label: Text(strings.notificationsFilterUnread),
                          ),
                          ButtonSegment(
                            value: NotificationFilter.read,
                            label: Text(strings.notificationsFilterRead),
                          ),
                        ],
                        selected: {activeFilter},
                        onSelectionChanged: isLoading
                            ? null
                            : (selection) {
                                if (selection.isNotEmpty) {
                                  _handleFilterChange(selection.first);
                                }
                              },
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _buildBody(
                    context: context,
                    theme: theme,
                    colorScheme: colorScheme,
                    dogmeColors: dogmeColors,
                    dimens: dimens,
                    strings: strings,
                    items: items,
                    isLoading: isLoading,
                    isLoadingMore: isLoadingMore,
                    hasMore: hasMore,
                    loadError: loadError,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required ThemeData theme,
    required ColorScheme colorScheme,
    required DogmeColors dogmeColors,
    required Dimens dimens,
    required AppStrings strings,
    required List<AppNotification> items,
    required bool isLoading,
    required bool isLoadingMore,
    required bool hasMore,
    required String? loadError,
  }) {
    if (isLoading && items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (loadError != null && items.isEmpty) {
      return Center(
        child: Padding(
          padding: dimens.edgeInsetsScreenSymmetric,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cloud_off_rounded,
                size: 40,
                color: dogmeColors.inkMuted,
              ),
              const SizedBox(height: 12),
              Text(
                loadError,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: dogmeColors.inkMuted,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _handleRefresh,
                child: Text(strings.retryButton),
              ),
            ],
          ),
        ),
      );
    }

    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: _handleRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: dimens.edgeInsetsScreenSymmetric,
          children: [
            const SizedBox(height: 64),
            Icon(
              Icons.notifications_none_rounded,
              size: 48,
              color: dogmeColors.inkMuted,
            ),
            const SizedBox(height: 12),
            Text(
              strings.notificationsEmptyTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              strings.notificationsEmptySubtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: dogmeColors.inkMuted,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: ListView.separated(
        padding: EdgeInsets.fromLTRB(
          dimens.paddingScreenHorizontal,
          4,
          dimens.paddingScreenHorizontal,
          24,
        ),
        itemCount: items.length + (hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index >= items.length) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: OutlinedButton(
                  key: const ValueKey('notifications_load_more_button'),
                  onPressed: isLoadingMore
                      ? null
                      : widget.viewModel.loadMore.execute,
                  child: isLoadingMore
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colorScheme.primary,
                          ),
                        )
                      : Text(strings.notificationsLoadMore),
                ),
              ),
            );
          }

          final notification = items[index];
          final hasTarget = NotificationRouter.resolve(notification) != null;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: Dimens.maxFormWidth),
              child: _NotificationCard(
                notification: notification,
                hasTarget: hasTarget,
                isMarking: _markingId == notification.id,
                timestampLabel: _formatTimestamp(
                  notification.createdAt,
                  strings,
                ),
                markAsReadTooltip: strings.notificationsMarkAsRead,
                onTap: () => _handleOpenNotification(notification),
                onMarkAsRead: notification.isRead
                    ? null
                    : () => _handleMarkAsRead(notification),
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatTimestamp(DateTime? createdAt, AppStrings strings) {
    if (createdAt == null) return '';
    final local = createdAt.toLocal();
    final diff = DateTime.now().difference(local);

    if (diff.inMinutes < 1) return strings.timeJustNow;
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';

    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    return '$day/$month/${local.year}';
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.hasTarget,
    required this.isMarking,
    required this.timestampLabel,
    required this.markAsReadTooltip,
    required this.onTap,
    required this.onMarkAsRead,
  });

  final AppNotification notification;
  final bool hasTarget;
  final bool isMarking;
  final String timestampLabel;
  final String markAsReadTooltip;
  final VoidCallback onTap;
  final VoidCallback? onMarkAsRead;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final isUnread = !notification.isRead;

    return Card(
      key: ValueKey('notification_item_${notification.id}'),
      color: isUnread
          ? colorScheme.primaryContainer.withValues(alpha: 0.35)
          : dogmeColors.surfaceCard,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isUnread
                      ? colorScheme.primary.withValues(alpha: 0.14)
                      : dogmeColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(Dimens.radiusMd),
                ),
                child: Icon(
                  _iconFor(notification),
                  size: 20,
                  color: isUnread ? colorScheme.primary : dogmeColors.inkMuted,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (isUnread) ...[
                          Container(
                            key: ValueKey('notification_unread_dot_${notification.id}'),
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: colorScheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Expanded(
                          child: Text(
                            notification.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: isUnread
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                        if (timestampLabel.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Text(
                            timestampLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: dogmeColors.inkMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (notification.body.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        notification.body,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (onMarkAsRead != null)
                IconButton(
                  key: ValueKey('notification_mark_read_${notification.id}'),
                  tooltip: markAsReadTooltip,
                  visualDensity: VisualDensity.compact,
                  onPressed: isMarking ? null : onMarkAsRead,
                  icon: isMarking
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colorScheme.primary,
                          ),
                        )
                      : Icon(
                          Icons.done_rounded,
                          size: 18,
                          color: colorScheme.primary,
                        ),
                )
              else if (hasTarget)
                Padding(
                  padding: const EdgeInsets.only(left: 4, top: 8),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: dogmeColors.inkMuted,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconFor(AppNotification notification) {
    final typeLower = notification.type.toLowerCase();
    final data = notification.data;
    if (data.containsKey('service_request_id') ||
        typeLower.contains('servicerequest')) {
      return Icons.inbox_rounded;
    }
    if (data.containsKey('booking_id') ||
        typeLower.contains('booking') ||
        typeLower.contains('appointment')) {
      return Icons.calendar_today_rounded;
    }
    if (data.containsKey('pet_id') ||
        data.containsKey('vaccine_id') ||
        typeLower.contains('pet') ||
        typeLower.contains('vaccine')) {
      return Icons.pets_rounded;
    }
    if (data.containsKey('provider_id') ||
        data.containsKey('service_id') ||
        typeLower.contains('provider') ||
        typeLower.contains('invitation')) {
      return Icons.storefront_rounded;
    }
    return Icons.notifications_outlined;
  }
}
