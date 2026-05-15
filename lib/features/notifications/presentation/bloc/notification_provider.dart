import 'dart:async';
import 'package:flutter/material.dart';
import 'package:task_spere/features/notifications/data/repositories/notification_repository.dart';
import 'package:task_spere/features/notifications/domain/entities/app_notification.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationRepository _repository = NotificationRepository();
  
  StreamSubscription? _subscription;
  List<AppNotification> _notifications = [];

  List<AppNotification> get notifications => _notifications;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  NotificationProvider();

  void startListening(String userId) {
    _subscription?.cancel();
    
    _subscription = _repository.watchNotifications(userId).listen((newNotifications) {
      _notifications = newNotifications;
      notifyListeners();
    });
  }

  Future<void> markAsRead(String userId, String notificationId) async {
    await _repository.markAsRead(userId, notificationId);
  }

  Future<void> sendNotification(String targetUserId, AppNotification notification) async {
    await _repository.sendNotification(targetUserId, notification);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
