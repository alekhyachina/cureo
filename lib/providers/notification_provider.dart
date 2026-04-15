import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';

class NotificationProvider with ChangeNotifier {
  final List<Map<String, dynamic>> _notifications = [];
  int _unreadCount = 0;
  final AudioPlayer _audioPlayer = AudioPlayer();

  List<Map<String, dynamic>> get notifications => _notifications;
  int get unreadCount => _unreadCount;

  NotificationProvider() {
    _loadNotificationsFromStorage();
  }

  Future<void> addNotification(
      String id, String title, String description) async {
    _notifications.insert(0, {
      "_id": id,
      "title": title,
      "description": description,
      "icon": "assets/images/report.png",
      "isRead": false,
      "timestamp": DateTime.now().toIso8601String(), 
    });
    _unreadCount++;
    _saveNotificationsToStorage();
    await _playNotificationSound();
    notifyListeners();
  }

  void markAllAsRead() {
    for (var notification in _notifications) {
      notification["isRead"] = true;
    }
    _unreadCount = 0;
    _saveNotificationsToStorage();
    notifyListeners();
  }

  void clearAllNotifications() {
    _notifications.clear();
    _unreadCount = 0;
    _saveNotificationsToStorage();
    notifyListeners();
  }

  void removeNotification(int index) {
    if (!_notifications[index]["isRead"]) {
      _unreadCount--;
    }
    _notifications.removeAt(index);
    _saveNotificationsToStorage();
    notifyListeners();
  }

  Future<void> _playNotificationSound() async {
    try {
      await _audioPlayer.play(AssetSource('sounds/notification.mp3'));
    } catch (e) {
      debugPrint('Error playing notification sound: $e');
    }
  }

  Future<void> _saveNotificationsToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedNotifications = json.encode(_notifications);
    await prefs.setString('notifications', encodedNotifications);
    await prefs.setInt('unreadCount', _unreadCount);
  }

  Future<void> _loadNotificationsFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedNotifications = prefs.getString('notifications');
    final int? savedUnreadCount = prefs.getInt('unreadCount');

    if (savedNotifications != null) {
      final List<Map<String, dynamic>> loadedNotifications =
          List<Map<String, dynamic>>.from(json.decode(savedNotifications));

      for (var notification in loadedNotifications) {
        if (notification['timestamp'] == null) {
          notification['timestamp'] = DateTime.now().toIso8601String();
        }
      }

      _notifications.addAll(loadedNotifications);
    }

    _unreadCount = savedUnreadCount ?? 0;
    notifyListeners();
  }
}
