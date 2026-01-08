import 'package:flutter/material.dart';
import 'package:walleett_app/models/notification_model.dart';

class NotificationItem extends StatelessWidget {
  const NotificationItem({
    super.key,

    this.onTap,
    required this.notificationModel,
  });

  final NotificationModel notificationModel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: notificationModel.isRead
              ? Colors.white
              : Colors.blueGrey.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border(),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: notificationModel.isRead
                  ? Colors.grey.shade200
                  : Colors.orange.shade100,
              child: Icon(
                Icons.notifications,
                color: notificationModel.isRead ? Colors.grey : Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notificationModel.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: notificationModel.isRead
                                ? FontWeight.w500
                                : FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        notificationModel.createdAt.substring(1, 10),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    notificationModel.message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
