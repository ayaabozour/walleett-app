import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:walleett_app/models/notification_model.dart';
import 'package:walleett_app/providers/paginated_provider.dart';

class NotificationProvider extends PaginatedProvider<NotificationModel> {
  Future<NotificationModel?> getNotificationDetails(String id) async {
    setBusy(true);
    try {
      final response = await api.get("/vendor/notifications/$id");
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        return NotificationModel.fromJson(decoded);
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching notification details: $e");
      }
    } finally {
      setBusy(false);
    }
    return null;
  }

  void markAsRead(NotificationModel notification) {
    notification.isRead = true;
    notifyListeners();
  }

  @override
  String get endpoint => "/vendor/notifications";

  @override
  NotificationModel fromJson(Map<String, dynamic> json) {
    return NotificationModel.fromJson(json);
  }
}
