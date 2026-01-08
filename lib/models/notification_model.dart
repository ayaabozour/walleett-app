class NotificationModel {
   int id;
   String title;
   String message;
   int vendorId;
   String type;
   bool isRead;
   String? readAt;
   int createdBy;
   String createdAt;
   String updatedAt;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.vendorId,
    required this.type,
    required this.isRead,
    this.readAt,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });


  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      title: json['title'],
      message: json['message'],
      vendorId: json['vendor_id'],
      type: json['type'],
      isRead: json['is_read'],
      readAt: json['read_at'], 
      createdBy: json['created_by'],
      createdAt: json['created_at'], 
      updatedAt: json['updated_at'], 
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'vendor_id': vendorId,
      'type': type,
      'is_read': isRead,
      'read_at': readAt,
      'created_by': createdBy,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
