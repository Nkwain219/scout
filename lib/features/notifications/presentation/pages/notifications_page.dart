import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/empty_state_widget.dart';

/// A notification entry stored in memory for the session.
class _NotificationItem {
  final String title;
  final String body;
  final String? bookingId;
  final DateTime receivedAt;
  bool isRead = false;

  _NotificationItem({
    required this.title,
    required this.body,
    this.bookingId,
    required this.receivedAt,
  });
}

/// In-memory store for this session's notifications (singleton-style).
/// Populated by [NotificationsPage._subscribe] and the main app's onMessage handler.
class NotificationStore {
  NotificationStore._();
  static final NotificationStore instance = NotificationStore._();

  final List<_NotificationItem> _items = [];
  final List<VoidCallback> _listeners = [];

  List<_NotificationItem> get items => List.unmodifiable(_items);

  int get unreadCount => _items.where((n) => !n.isRead).length;

  void add(RemoteMessage message) {
    final notif = message.notification;
    _items.insert(
      0,
      _NotificationItem(
        title: notif?.title ?? 'New Notification',
        body: notif?.body ?? '',
        bookingId: message.data['bookingId'] as String?,
        receivedAt: DateTime.now(),
      ),
    );
    _notify();
  }

  void markAllRead() {
    for (final item in _items) {
      item.isRead = true;
    }
    _notify();
  }

  void addListener(VoidCallback cb) => _listeners.add(cb);
  void removeListener(VoidCallback cb) => _listeners.remove(cb);
  void _notify() {
    for (final cb in _listeners) {
      cb();
    }
  }
}

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  StreamSubscription? _messageSub;

  @override
  void initState() {
    super.initState();
    // Listen for new messages while this page is open
    _messageSub = FirebaseMessaging.onMessage.listen((message) {
      NotificationStore.instance.add(message);
      if (mounted) setState(() {});
    });
    NotificationStore.instance.addListener(_rebuild);
    // Defer markAllRead until after the frame finishes building —
    // calling it synchronously here triggers _notify() → listener callbacks
    // → setState() on widgets still mid-build, which Flutter disallows.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        NotificationStore.instance.markAllRead();
      }
    });
  }

  @override
  void dispose() {
    _messageSub?.cancel();
    NotificationStore.instance.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final items = NotificationStore.instance.items;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('Notifications', style: AppTextStyles.headingSmall),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: () {
                NotificationStore.instance.markAllRead();
                setState(() {});
              },
              child: Text(
                'Mark all read',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.primaryDark),
              ),
            ),
        ],
      ),
      body: items.isEmpty
          ? EmptyStateWidget(
              icon: Icons.notifications_none_rounded,
              title: 'No Notifications Yet',
              subtitle: 'You\'ll see booking alerts and updates here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = items[index];
                return _NotificationTile(item: item);
              },
            ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final _NotificationItem item;

  const _NotificationTile({required this.item});

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: item.isRead ? Colors.transparent : AppColors.primaryDark.withValues(alpha: 0.05),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primaryDark.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.calendar_today_rounded,
                color: AppColors.primaryDark,
                size: 20,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: item.isRead ? FontWeight.w400 : FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        _timeAgo(item.receivedAt),
                        style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.body,
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (!item.isRead) ...[
                    const SizedBox(height: 6),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryDark,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
