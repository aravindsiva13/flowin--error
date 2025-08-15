import 'dart:convert';
import 'dart:typed_data';

enum FieldType { text, number, dropdown, date }
enum Priority { low, medium, high, urgent }
enum NotificationType { inApp, email, push }

class CustomField {
  final String id;
  final String name;
  final FieldType type;
  final List<String> options;
  final bool required;

  CustomField({
    required this.id,
    required this.name,
    required this.type,
    this.options = const [],
    this.required = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.toString().split('.').last,
      'options': options,
      'required': required,
    };
  }

  static CustomField fromJson(Map<String, dynamic> json) {
    return CustomField(
      id: json['id'],
      name: json['name'],
      type: FieldType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
      ),
      options: List<String>.from(json['options']),
      required: json['required'],
    );
  }
}

class FileAttachment {
  final String id;
  final String name;
  final String type;
  final int size;
  final String url;
  final DateTime uploadedAt;
  final String uploadedBy;

  FileAttachment({
    required this.id,
    required this.name,
    required this.type,
    required this.size,
    required this.url,
    required this.uploadedAt,
    required this.uploadedBy,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'size': size,
      'url': url,
      'uploadedAt': uploadedAt.toIso8601String(),
      'uploadedBy': uploadedBy,
    };
  }

  static FileAttachment fromJson(Map<String, dynamic> json) {
    return FileAttachment(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      size: json['size'],
      url: json['url'],
      uploadedAt: DateTime.parse(json['uploadedAt']),
      uploadedBy: json['uploadedBy'],
    );
  }
}

class RequestTemplate {
  final String id;
  final String name;
  final String description;
  final String typeId;
  final Map<String, dynamic> predefinedValues;
  final String createdBy;
  final DateTime createdAt;

  RequestTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.typeId,
    required this.predefinedValues,
    required this.createdBy,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'typeId': typeId,
      'predefinedValues': predefinedValues,
      'createdBy': createdBy,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  static RequestTemplate fromJson(Map<String, dynamic> json) {
    return RequestTemplate(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      typeId: json['typeId'],
      predefinedValues: json['predefinedValues'],
      createdBy: json['createdBy'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

class RequestComment {
  final String id;
  final String requestId;
  final String authorId;
  final String authorName;
  final String content;
  final DateTime createdAt;
  final bool isPrivate;
  final List<String> mentions;
  final String? parentCommentId;

  RequestComment({
    required this.id,
    required this.requestId,
    required this.authorId,
    required this.authorName,
    required this.content,
    required this.createdAt,
    this.isPrivate = false,
    this.mentions = const [],
    this.parentCommentId,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'requestId': requestId,
      'authorId': authorId,
      'authorName': authorName,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'isPrivate': isPrivate,
      'mentions': mentions,
      'parentCommentId': parentCommentId,
    };
  }

  static RequestComment fromJson(Map<String, dynamic> json) {
    return RequestComment(
      id: json['id'],
      requestId: json['requestId'],
      authorId: json['authorId'],
      authorName: json['authorName'],
      content: json['content'],
      createdAt: DateTime.parse(json['createdAt']),
      isPrivate: json['isPrivate'] ?? false,
      mentions: List<String>.from(json['mentions'] ?? []),
      parentCommentId: json['parentCommentId'],
    );
  }
}

class StatusWorkflowStep {
  final String id;
  final String name;
  final String color;
  final int order;
  final bool autoTransition;
  final int? autoTransitionDays;

  StatusWorkflowStep({
    required this.id,
    required this.name,
    required this.color,
    required this.order,
    this.autoTransition = false,
    this.autoTransitionDays,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'color': color,
      'order': order,
      'autoTransition': autoTransition,
      'autoTransitionDays': autoTransitionDays,
    };
  }

  static StatusWorkflowStep fromJson(Map<String, dynamic> json) {
    return StatusWorkflowStep(
      id: json['id'],
      name: json['name'],
      color: json['color'],
      order: json['order'],
      autoTransition: json['autoTransition'] ?? false,
      autoTransitionDays: json['autoTransitionDays'],
    );
  }
}

class RequestType {
  final String id;
  final String name;
  final String description;
  final String category;
  final List<CustomField> fields;
  final List<StatusWorkflowStep> statusWorkflow;
  final String? assignedAdminId;
  final bool autoAssignment;

  RequestType({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.fields,
    required this.statusWorkflow,
    this.assignedAdminId,
    this.autoAssignment = false,
  });

  List<String> get statusNames => statusWorkflow.map((s) => s.name).toList();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'fields': fields.map((f) => f.toJson()).toList(),
      'statusWorkflow': statusWorkflow.map((s) => s.toJson()).toList(),
      'assignedAdminId': assignedAdminId,
      'autoAssignment': autoAssignment,
    };
  }

  static RequestType fromJson(Map<String, dynamic> json) {
    return RequestType(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      category: json['category'] ?? 'General',
      fields: (json['fields'] as List)
          .map((f) => CustomField.fromJson(f))
          .toList(),
      statusWorkflow: (json['statusWorkflow'] as List)
          .map((s) => StatusWorkflowStep.fromJson(s))
          .toList(),
      assignedAdminId: json['assignedAdminId'],
      autoAssignment: json['autoAssignment'] ?? false,
    );
  }
}

class StatusChangeHistory {
  final String id;
  final String adminName;
  final String fromStatus;
  final String toStatus;
  final String comment;
  final DateTime timestamp;

  StatusChangeHistory({
    required this.id,
    required this.adminName,
    required this.fromStatus,
    required this.toStatus,
    required this.comment,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'adminName': adminName,
      'fromStatus': fromStatus,
      'toStatus': toStatus,
      'comment': comment,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  static StatusChangeHistory fromJson(Map<String, dynamic> json) {
    return StatusChangeHistory(
      id: json['id'],
      adminName: json['adminName'],
      fromStatus: json['fromStatus'],
      toStatus: json['toStatus'],
      comment: json['comment'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}

class Request {
  final String id;
  final String typeId;
  final String typeName;
  final String category;
  final Map<String, dynamic> fieldValues;
  final String status;
  final Priority priority;
  final String submittedBy;
  final DateTime submittedAt;
  final DateTime? updatedAt;
  final DateTime? dueDate;
  final String? adminComments;
  final String? assignedAdminId;
  final String? assignedAdminName;
  final List<String> tags;
  final List<StatusChangeHistory> statusHistory;
  final List<FileAttachment> attachments;

  Request({
    required this.id,
    required this.typeId,
    required this.typeName,
    required this.category,
    required this.fieldValues,
    required this.status,
    this.priority = Priority.medium,
    required this.submittedBy,
    required this.submittedAt,
    this.updatedAt,
    this.dueDate,
    this.adminComments,
    this.assignedAdminId,
    this.assignedAdminName,
    this.tags = const [],
    this.statusHistory = const [],
    this.attachments = const [],
  });

  bool get isOverdue => dueDate != null && 
      DateTime.now().isAfter(dueDate!) && 
      !['Completed', 'Approved', 'Delivered', 'Rejected'].contains(status);

  Request copyWith({
    String? status,
    Priority? priority,
    DateTime? updatedAt,
    DateTime? dueDate,
    String? adminComments,
    String? assignedAdminId,
    String? assignedAdminName,
    List<String>? tags,
    List<StatusChangeHistory>? statusHistory,
    List<FileAttachment>? attachments,
  }) {
    return Request(
      id: this.id,
      typeId: this.typeId,
      typeName: this.typeName,
      category: this.category,
      fieldValues: this.fieldValues,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      submittedBy: this.submittedBy,
      submittedAt: this.submittedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      dueDate: dueDate ?? this.dueDate,
      adminComments: adminComments ?? this.adminComments,
      assignedAdminId: assignedAdminId ?? this.assignedAdminId,
      assignedAdminName: assignedAdminName ?? this.assignedAdminName,
      tags: tags ?? this.tags,
      statusHistory: statusHistory ?? this.statusHistory,
      attachments: attachments ?? this.attachments,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'typeId': typeId,
      'typeName': typeName,
      'category': category,
      'fieldValues': fieldValues,
      'status': status,
      'priority': priority.toString().split('.').last,
      'submittedBy': submittedBy,
      'submittedAt': submittedAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'adminComments': adminComments,
      'assignedAdminId': assignedAdminId,
      'assignedAdminName': assignedAdminName,
      'tags': tags,
      'statusHistory': statusHistory.map((h) => h.toJson()).toList(),
      'attachments': attachments.map((a) => a.toJson()).toList(),
    };
  }

  static Request fromJson(Map<String, dynamic> json) {
    return Request(
      id: json['id'],
      typeId: json['typeId'],
      typeName: json['typeName'],
      category: json['category'] ?? 'General',
      fieldValues: json['fieldValues'],
      status: json['status'],
      priority: Priority.values.firstWhere(
        (p) => p.toString().split('.').last == (json['priority'] ?? 'medium'),
        orElse: () => Priority.medium,
      ),
      submittedBy: json['submittedBy'],
      submittedAt: DateTime.parse(json['submittedAt']),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
      dueDate: json['dueDate'] != null
          ? DateTime.parse(json['dueDate'])
          : null,
      adminComments: json['adminComments'],
      assignedAdminId: json['assignedAdminId'],
      assignedAdminName: json['assignedAdminName'],
      tags: List<String>.from(json['tags'] ?? []),
      statusHistory: json['statusHistory'] != null
          ? (json['statusHistory'] as List)
              .map((h) => StatusChangeHistory.fromJson(h))
              .toList()
          : [],
      attachments: json['attachments'] != null
          ? (json['attachments'] as List)
              .map((a) => FileAttachment.fromJson(a))
              .toList()
          : [],
    );
  }
}

// User Management Models
enum UserRole { user, admin }
enum UserStatus { active, inactive }

class Permission {
  final String id;
  final String name;
  final String description;

  Permission({
    required this.id,
    required this.name,
    required this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
    };
  }

  static Permission fromJson(Map<String, dynamic> json) {
    return Permission(
      id: json['id'],
      name: json['name'],
      description: json['description'],
    );
  }
}

class UserProfileField {
  final String id;
  final String name;
  final String type;
  final List<String> options;
  final bool required;

  UserProfileField({
    required this.id,
    required this.name,
    required this.type,
    this.options = const [],
    this.required = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'options': options,
      'required': required,
    };
  }

  static UserProfileField fromJson(Map<String, dynamic> json) {
    return UserProfileField(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      options: List<String>.from(json['options'] ?? []),
      required: json['required'] ?? false,
    );
  }
}

class ActivityLog {
  final String id;
  final String userId;
  final String userName;
  final String action;
  final String description;
  final DateTime timestamp;
  final String? ipAddress;
  final String? requestId;

  ActivityLog({
    required this.id,
    required this.userId,
    required this.userName,
    required this.action,
    required this.description,
    required this.timestamp,
    this.ipAddress,
    this.requestId,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'action': action,
      'description': description,
      'timestamp': timestamp.toIso8601String(),
      'ipAddress': ipAddress,
      'requestId': requestId,
    };
  }

  static ActivityLog fromJson(Map<String, dynamic> json) {
    return ActivityLog(
      id: json['id'],
      userId: json['userId'],
      userName: json['userName'],
      action: json['action'],
      description: json['description'],
      timestamp: DateTime.parse(json['timestamp']),
      ipAddress: json['ipAddress'],
      requestId: json['requestId'],
    );
  }
}

class User {
  final String id;
  final String name;
  final String email;
  final String password;
  final UserRole role;
  final UserStatus status;
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final Map<String, dynamic> profileData;
  final List<String> permissions;
  final String? profileImageUrl;
  final bool emailNotifications;
  final bool pushNotifications;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    required this.status,
    required this.createdAt,
    this.lastLoginAt,
    this.profileData = const {},
    this.permissions = const [],
    this.profileImageUrl,
    this.emailNotifications = true,
    this.pushNotifications = true,
  });

  User copyWith({
    String? name,
    String? email,
    String? password,
    UserRole? role,
    UserStatus? status,
    DateTime? lastLoginAt,
    Map<String, dynamic>? profileData,
    List<String>? permissions,
    String? profileImageUrl,
    bool? emailNotifications,
    bool? pushNotifications,
  }) {
    return User(
      id: this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      status: status ?? this.status,
      createdAt: this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      profileData: profileData ?? this.profileData,
      permissions: permissions ?? this.permissions,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      emailNotifications: emailNotifications ?? this.emailNotifications,
      pushNotifications: pushNotifications ?? this.pushNotifications,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'role': role.toString().split('.').last,
      'status': status.toString().split('.').last,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
      'profileData': profileData,
      'permissions': permissions,
      'profileImageUrl': profileImageUrl,
      'emailNotifications': emailNotifications,
      'pushNotifications': pushNotifications,
    };
  }

  static User fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      password: json['password'],
      role: UserRole.values.firstWhere(
        (e) => e.toString().split('.').last == json['role'],
      ),
      status: UserStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
      ),
      createdAt: DateTime.parse(json['createdAt']),
      lastLoginAt: json['lastLoginAt'] != null
          ? DateTime.parse(json['lastLoginAt'])
          : null,
      profileData: json['profileData'] ?? {},
      permissions: List<String>.from(json['permissions'] ?? []),
      profileImageUrl: json['profileImageUrl'],
      emailNotifications: json['emailNotifications'] ?? true,
      pushNotifications: json['pushNotifications'] ?? true,
    );
  }
}

class AppNotification {
  final String id;
  final String userId;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime createdAt;
  final bool isRead;
  final String? requestId;
  final String? actionUrl;

  AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    required this.createdAt,
    this.isRead = false,
    this.requestId,
    this.actionUrl,
  });

  AppNotification copyWith({
    bool? isRead,
  }) {
    return AppNotification(
      id: this.id,
      userId: this.userId,
      title: this.title,
      message: this.message,
      type: this.type,
      createdAt: this.createdAt,
      isRead: isRead ?? this.isRead,
      requestId: this.requestId,
      actionUrl: this.actionUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'message': message,
      'type': type.toString().split('.').last,
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead,
      'requestId': requestId,
      'actionUrl': actionUrl,
    };
  }

  static AppNotification fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'],
      userId: json['userId'],
      title: json['title'],
      message: json['message'],
      type: NotificationType.values.firstWhere(
        (t) => t.toString().split('.').last == json['type'],
      ),
      createdAt: DateTime.parse(json['createdAt']),
      isRead: json['isRead'] ?? false,
      requestId: json['requestId'],
      actionUrl: json['actionUrl'],
    );
  }
}

class UserNotification {
  final String id;
  final String title;
  final String message;
  final DateTime createdAt;
  final List<String> targetUserIds;
  final String senderName;

  UserNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.targetUserIds,
    required this.senderName,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'createdAt': createdAt.toIso8601String(),
      'targetUserIds': targetUserIds,
      'senderName': senderName,
    };
  }

  static UserNotification fromJson(Map<String, dynamic> json) {
    return UserNotification(
      id: json['id'],
      title: json['title'],
      message: json['message'],
      createdAt: DateTime.parse(json['createdAt']),
      targetUserIds: List<String>.from(json['targetUserIds']),
      senderName: json['senderName'],
    );
  }
}

class DashboardStats {
  final int totalRequests;
  final int pendingRequests;
  final int inProgressRequests;
  final int completedRequests;
  final int overdueRequests;
  final Map<String, int> requestsByCategory;
  final Map<String, int> requestsByStatus;
  final Map<String, int> requestsByPriority;
  final List<Map<String, dynamic>> topPerformers;
  final List<Map<String, dynamic>> requestTrends;

  DashboardStats({
    required this.totalRequests,
    required this.pendingRequests,
    required this.inProgressRequests,
    required this.completedRequests,
    required this.overdueRequests,
    required this.requestsByCategory,
    required this.requestsByStatus,
    required this.requestsByPriority,
    required this.topPerformers,
    required this.requestTrends,
  });
}


class MockApiService {
  static final MockApiService _instance = MockApiService._internal();
  factory MockApiService() => _instance;
  MockApiService._internal() {
    _initializeSampleData();
  }

  // Mock admin names for demonstration
  final List<String> _adminNames = ['Admin Smith', 'Admin Johnson', 'Admin Davis', 'Admin Wilson'];
  final List<String> _categories = ['IT', 'HR', 'Finance', 'Operations', 'Maintenance', 'General'];

  // In-memory storage
  final List<RequestType> _requestTypes = [];
  final List<Request> _requests = [];
  final List<RequestTemplate> _templates = [];
  final List<RequestComment> _comments = [];
  final List<FileAttachment> _attachments = [];
  final List<AppNotification> _appNotifications = [];

  int _requestCounter = 0;
  int _typeCounter = 0;
  int _historyCounter = 0;
  int _templateCounter = 0;
  int _commentCounter = 0;
  int _attachmentCounter = 0;
  int _notificationCounter = 0;

  // User Management Storage
  final List<User> _users = [];
  final List<UserProfileField> _profileFields = [];
  final List<Permission> _permissions = [];
  final List<ActivityLog> _activityLogs = [];
  final List<UserNotification> _notifications = [];

  int _userCounter = 4;
  int _profileFieldCounter = 4;
  int _activityCounter = 0;
  int _userNotificationCounter = 0;

  void _initializeSampleData() {
    // Initialize users
    _users.addAll([
      User(
        id: '1',
        name: 'John Admin',
        email: 'admin@example.com',
        password: 'password123',
        role: UserRole.admin,
        status: UserStatus.active,
        createdAt: DateTime.now().subtract(Duration(days: 30)),
        lastLoginAt: DateTime.now().subtract(Duration(hours: 2)),
        profileData: {
          'department': 'IT',
          'designation': 'System Administrator',
          'phone': '+1234567890',
        },
        permissions: ['manage_users', 'create_request_types', 'update_status', 'view_analytics'],
      ),
      User(
        id: '2',
        name: 'Jane User',
        email: 'user@example.com',
        password: 'password123',
        role: UserRole.user,
        status: UserStatus.active,
        createdAt: DateTime.now().subtract(Duration(days: 15)),
        lastLoginAt: DateTime.now().subtract(Duration(days: 1)),
        profileData: {
          'department': 'HR',
          'designation': 'HR Assistant',
          'phone': '+1234567891',
        },
      ),
      User(
        id: '3',
        name: 'Mike Manager',
        email: 'manager@example.com',
        password: 'password123',
        role: UserRole.admin,
        status: UserStatus.active,
        createdAt: DateTime.now().subtract(Duration(days: 45)),
        lastLoginAt: DateTime.now().subtract(Duration(hours: 5)),
        profileData: {
          'department': 'Operations',
          'designation': 'Operations Manager',
          'phone': '+1234567892',
        },
        permissions: ['update_status', 'view_analytics'],
      ),
      User(
        id: '4',
        name: 'Sarah Inactive',
        email: 'inactive@example.com',
        password: 'password123',
        role: UserRole.user,
        status: UserStatus.inactive,
        createdAt: DateTime.now().subtract(Duration(days: 60)),
        profileData: {
          'department': 'Finance',
          'designation': 'Accountant',
          'phone': '+1234567893',
        },
      ),
    ]);

    // Initialize request types with new features
    _requestTypes.addAll([
      RequestType(
        id: '1',
        name: 'Leave Request',
        description: 'Request for time off',
        category: 'HR',
        fields: [
          CustomField(
            id: 'start_date',
            name: 'Start Date',
            type: FieldType.date,
          ),
          CustomField(
            id: 'end_date',
            name: 'End Date',
            type: FieldType.date,
          ),
          CustomField(
            id: 'leave_type',
            name: 'Leave Type',
            type: FieldType.dropdown,
            options: ['Annual Leave', 'Sick Leave', 'Personal Leave'],
          ),
          CustomField(
            id: 'reason',
            name: 'Reason',
            type: FieldType.text,
          ),
        ],
        statusWorkflow: [
          StatusWorkflowStep(id: '1', name: 'Pending', color: 'FF9800', order: 1),
          StatusWorkflowStep(id: '2', name: 'Manager Review', color: '2196F3', order: 2),
          StatusWorkflowStep(id: '3', name: 'HR Review', color: '9C27B0', order: 3),
          StatusWorkflowStep(id: '4', name: 'Approved', color: '4CAF50', order: 4),
          StatusWorkflowStep(id: '5', name: 'Rejected', color: 'F44336', order: 5),
        ],
        assignedAdminId: '1',
        autoAssignment: true,
      ),
      RequestType(
        id: '2',
        name: 'Asset Request',
        description: 'Request for office equipment or supplies',
        category: 'IT',
        fields: [
          CustomField(
            id: 'asset_type',
            name: 'Asset Type',
            type: FieldType.dropdown,
            options: ['Laptop', 'Monitor', 'Desk', 'Chair', 'Phone'],
          ),
          CustomField(
            id: 'quantity',
            name: 'Quantity',
            type: FieldType.number,
          ),
          CustomField(
            id: 'justification',
            name: 'Justification',
            type: FieldType.text,
          ),
        ],
        statusWorkflow: [
          StatusWorkflowStep(id: '1', name: 'Pending', color: 'FF9800', order: 1),
          StatusWorkflowStep(id: '2', name: 'Budget Review', color: '2196F3', order: 2),
          StatusWorkflowStep(id: '3', name: 'Procurement', color: '9C27B0', order: 3),
          StatusWorkflowStep(id: '4', name: 'Delivered', color: '4CAF50', order: 4),
          StatusWorkflowStep(id: '5', name: 'Rejected', color: 'F44336', order: 5),
        ],
        assignedAdminId: '3',
        autoAssignment: true,
      ),
    ]);
    _typeCounter = 2;

    // Initialize profile fields
    _profileFields.addAll([
      UserProfileField(
        id: 'department',
        name: 'Department',
        type: 'dropdown',
        options: ['IT', 'HR', 'Finance', 'Operations', 'Marketing'],
        required: true,
      ),
      UserProfileField(
        id: 'designation',
        name: 'Designation',
        type: 'text',
        required: true,
      ),
      UserProfileField(
        id: 'phone',
        name: 'Phone Number',
        type: 'text',
        required: false,
      ),
      UserProfileField(
        id: 'join_date',
        name: 'Join Date',
        type: 'date',
        required: false,
      ),
    ]);

    // Initialize permissions
    _permissions.addAll([
      Permission(
        id: 'manage_users',
        name: 'Manage Users',
        description: 'Create, edit, and delete users',
      ),
      Permission(
        id: 'create_request_types',
        name: 'Create Request Types',
        description: 'Create and edit request types',
      ),
      Permission(
        id: 'update_status',
        name: 'Update Status',
        description: 'Update request status',
      ),
      Permission(
        id: 'view_analytics',
        name: 'View Analytics',
        description: 'Access analytics and reports',
      ),
      Permission(
        id: 'send_notifications',
        name: 'Send Notifications',
        description: 'Send notifications to users',
      ),
      Permission(
        id: 'manage_assignments',
        name: 'Manage Assignments',
        description: 'Assign and reassign requests',
      ),
    ]);

    // Initialize sample activity logs
    _activityLogs.addAll([
      ActivityLog(
        id: '1',
        userId: '1',
        userName: 'John Admin',
        action: 'login',
        description: 'Admin logged in',
        timestamp: DateTime.now().subtract(Duration(hours: 2)),
        ipAddress: '192.168.1.100',
      ),
      ActivityLog(
        id: '2',
        userId: '2',
        userName: 'Jane User',
        action: 'request_created',
        description: 'Created a new leave request',
        timestamp: DateTime.now().subtract(Duration(hours: 5)),
        ipAddress: '192.168.1.101',
      ),
      ActivityLog(
        id: '3',
        userId: '3',
        userName: 'Mike Manager',
        action: 'status_changed',
        description: 'Changed request status from Pending to Approved',
        timestamp: DateTime.now().subtract(Duration(hours: 8)),
        ipAddress: '192.168.1.102',
      ),
    ]);
    _activityCounter = 3;

    // Initialize sample notifications
    _notifications.addAll([
      UserNotification(
        id: '1',
        title: 'System Maintenance',
        message: 'The system will be down for maintenance on Sunday from 2 AM to 4 AM.',
        createdAt: DateTime.now().subtract(Duration(days: 1)),
        targetUserIds: _users.map((u) => u.id).toList(),
        senderName: 'John Admin',
      ),
      UserNotification(
        id: '2',
        title: 'New Request Type Available',
        message: 'A new request type "Equipment Maintenance" has been added.',
        createdAt: DateTime.now().subtract(Duration(hours: 12)),
        targetUserIds: _users.where((u) => u.role == UserRole.user).map((u) => u.id).toList(),
        senderName: 'John Admin',
      ),
    ]);
    _userNotificationCounter = 2;

    // Initialize sample templates
    _templates.addAll([
      RequestTemplate(
        id: '1',
        name: 'Annual Leave Template',
        description: 'Pre-filled template for annual leave requests',
        typeId: '1',
        predefinedValues: {
          'leave_type': 'Annual Leave',
          'reason': 'Annual vacation'
        },
        createdBy: '1',
        createdAt: DateTime.now().subtract(Duration(days: 5)),
      ),
      RequestTemplate(
        id: '2',
        name: 'Laptop Request Template',
        description: 'Standard laptop request template',
        typeId: '2',
        predefinedValues: {
          'asset_type': 'Laptop',
          'quantity': 1,
          'justification': 'New employee laptop requirement'
        },
        createdBy: '1',
        createdAt: DateTime.now().subtract(Duration(days: 3)),
      ),
    ]);
    _templateCounter = 2;

    // Generate sample requests with new features
    _generateSampleRequests();
  }

  void _generateSampleRequests() {
    final priorities = Priority.values;
    final tags = ['urgent', 'equipment', 'employee', 'office', 'maintenance', 'upgrade'];
    
    for (int i = 1; i <= 15; i++) {
      final requestType = _requestTypes[i % _requestTypes.length];
      final submitter = _users.where((u) => u.role == UserRole.user).toList()[i % 2];
      final priority = priorities[i % priorities.length];
      final requestTags = tags.take(2).toList();
      
      final request = Request(
        id: (++_requestCounter).toString(),
        typeId: requestType.id,
        typeName: requestType.name,
        category: requestType.category,
        fieldValues: _generateSampleFieldValues(requestType),
        status: requestType.statusWorkflow.first.name,
        priority: priority,
        submittedBy: submitter.id,
        submittedAt: DateTime.now().subtract(Duration(days: i, hours: i)),
        dueDate: DateTime.now().add(Duration(days: 7 + i)),
        assignedAdminId: requestType.assignedAdminId,
        assignedAdminName: _users.firstWhere((u) => u.id == requestType.assignedAdminId!).name,
        tags: requestTags,
      );
      
      _requests.add(request);
    }
  }

  Map<String, dynamic> _generateSampleFieldValues(RequestType type) {
    Map<String, dynamic> values = {};
    
    for (final field in type.fields) {
      switch (field.type) {
        case FieldType.text:
          values[field.id] = 'Sample ${field.name}';
          break;
        case FieldType.number:
          values[field.id] = 1;
          break;
        case FieldType.dropdown:
          if (field.options.isNotEmpty) {
            values[field.id] = field.options.first;
          }
          break;
        case FieldType.date:
          values[field.id] = DateTime.now().add(Duration(days: 1));
          break;
      }
    }
    
    return values;
  }

  void _logActivity(String userId, String action, String description, {String? ipAddress, String? requestId}) {
    final user = _users.where((u) => u.id == userId).firstOrNull;
    if (user != null) {
      _activityLogs.add(ActivityLog(
        id: (++_activityCounter).toString(),
        userId: userId,
        userName: user.name,
        action: action,
        description: description,
        timestamp: DateTime.now(),
        ipAddress: ipAddress ?? '192.168.1.${100 + _activityCounter % 50}',
        requestId: requestId,
      ));
    }
  }

  void _sendNotificationToUsers(List<String> userIds, String title, String message, {String? requestId}) {
    for (final userId in userIds) {
      _appNotifications.add(AppNotification(
        id: (++_notificationCounter).toString(),
        userId: userId,
        title: title,
        message: message,
        type: NotificationType.inApp,
        createdAt: DateTime.now(),
        requestId: requestId,
      ));
    }
  }

  // Login validation method
  Future<User?> validateLogin(String email, String password, UserRole role) async {
    await Future.delayed(Duration(milliseconds: 800));
    
    try {
      final user = _users.firstWhere((u) => 
        u.email.toLowerCase() == email.toLowerCase() &&
        u.password == password &&
        u.role == role &&
        u.status == UserStatus.active
      );
      
      final index = _users.indexWhere((u) => u.id == user.id);
      _users[index] = user.copyWith(lastLoginAt: DateTime.now());
      
      _logActivity(user.id, 'login', 'User logged in successfully');
      
      return _users[index];
    } catch (e) {
      return null;
    }
  }

  // Request Types CRUD
  Future<List<RequestType>> getRequestTypes() async {
    await Future.delayed(Duration(milliseconds: 500));
    return List.from(_requestTypes);
  }

  Future<RequestType> createRequestType(RequestType requestType) async {
    await Future.delayed(Duration(milliseconds: 500));
    final newType = RequestType(
      id: (++_typeCounter).toString(),
      name: requestType.name,
      description: requestType.description,
      category: requestType.category,
      fields: requestType.fields,
      statusWorkflow: requestType.statusWorkflow,
      assignedAdminId: requestType.assignedAdminId,
      autoAssignment: requestType.autoAssignment,
    );
    _requestTypes.add(newType);
    
    _logActivity('1', 'request_type_created', 'Created request type: ${requestType.name}');
    
    return newType;
  }

  Future<RequestType> updateRequestType(RequestType requestType) async {
    await Future.delayed(Duration(milliseconds: 500));
    final index = _requestTypes.indexWhere((t) => t.id == requestType.id);
    if (index != -1) {
      _requestTypes[index] = requestType;
      _logActivity('1', 'request_type_updated', 'Updated request type: ${requestType.name}');
      return requestType;
    }
    throw Exception('Request type not found');
  }

  Future<void> deleteRequestType(String typeId) async {
    await Future.delayed(Duration(milliseconds: 500));
    final type = _requestTypes.where((t) => t.id == typeId).firstOrNull;
    if (type != null) {
      _requestTypes.removeWhere((t) => t.id == typeId);
      _requests.removeWhere((r) => r.typeId == typeId);
      _logActivity('1', 'request_type_deleted', 'Deleted request type: ${type.name}');
    }
  }

  // Categories
  Future<List<String>> getCategories() async {
    await Future.delayed(Duration(milliseconds: 200));
    return List.from(_categories);
  }

  // Requests CRUD with enhanced features
  Future<List<Request>> getRequests({
    String? userId,
    String? category,
    String? status,
    Priority? priority,
    String? assignedAdminId,
    DateTime? startDate,
    DateTime? endDate,
    List<String>? tags,
    String? searchQuery,
  }) async {
    await Future.delayed(Duration(milliseconds: 500));
    
    var filteredRequests = _requests.where((r) {
      bool matches = true;
      
      if (userId != null && r.submittedBy != userId) matches = false;
      if (category != null && r.category != category) matches = false;
      if (status != null && r.status != status) matches = false;
      if (priority != null && r.priority != priority) matches = false;
      if (assignedAdminId != null && r.assignedAdminId != assignedAdminId) matches = false;
      
      if (startDate != null && r.submittedAt.isBefore(startDate)) matches = false;
      if (endDate != null && r.submittedAt.isAfter(endDate)) matches = false;
      
      if (tags != null && tags.isNotEmpty) {
        bool hasAnyTag = tags.any((tag) => r.tags.contains(tag));
        if (!hasAnyTag) matches = false;
      }
      
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final query = searchQuery.toLowerCase();
        bool searchMatches = r.typeName.toLowerCase().contains(query) ||
                           r.status.toLowerCase().contains(query) ||
                           r.tags.any((tag) => tag.toLowerCase().contains(query)) ||
                           r.fieldValues.values.any((value) => 
                             value.toString().toLowerCase().contains(query));
        if (!searchMatches) matches = false;
      }
      
      return matches;
    }).toList();
    
    // Sort by submission date (newest first)
    filteredRequests.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    
    return filteredRequests;
  }

  Future<Request> createRequest(Request request) async {
    await Future.delayed(Duration(milliseconds: 500));
    
    final requestType = _requestTypes.firstWhere((t) => t.id == request.typeId);
    String? assignedAdminId;
    String? assignedAdminName;
    
    // Auto-assignment logic
    if (requestType.autoAssignment && requestType.assignedAdminId != null) {
      assignedAdminId = requestType.assignedAdminId;
      final admin = _users.firstWhere((u) => u.id == assignedAdminId!);
      assignedAdminName = admin.name;
    }
    
    final newRequest = Request(
      id: (++_requestCounter).toString(),
      typeId: request.typeId,
      typeName: request.typeName,
      category: request.category,
      fieldValues: request.fieldValues,
      status: requestType.statusWorkflow.first.name,
      priority: request.priority,
      submittedBy: request.submittedBy,
      submittedAt: DateTime.now(),
      dueDate: request.dueDate,
      assignedAdminId: assignedAdminId,
      assignedAdminName: assignedAdminName,
      tags: request.tags,
      attachments: request.attachments,
    );
    
    _requests.add(newRequest);
    
    _logActivity(request.submittedBy, 'request_created', 
      'Created a new ${request.typeName}', requestId: newRequest.id);
    
    // Send notification to assigned admin
    if (assignedAdminId != null) {
      _sendNotificationToUsers(
        [assignedAdminId],
        'New Request Assigned',
        'A new ${request.typeName} request has been assigned to you.',
        requestId: newRequest.id,
      );
    }
    
    return newRequest;
  }

  Future<Request> updateRequestStatus(
    String requestId,
    String newStatus, {
    String? adminComments,
    String? adminName,
  }) async {
    await Future.delayed(Duration(milliseconds: 500));
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      final currentRequest = _requests[index];
      final currentTime = DateTime.now();
      
      final selectedAdminName = adminName ?? _adminNames[DateTime.now().millisecond % _adminNames.length];
      
      final historyEntry = StatusChangeHistory(
        id: (++_historyCounter).toString(),
        adminName: selectedAdminName,
        fromStatus: currentRequest.status,
        toStatus: newStatus,
        comment: adminComments ?? 'Status updated',
        timestamp: currentTime,
      );
      
      final newStatusHistory = List<StatusChangeHistory>.from(currentRequest.statusHistory);
      newStatusHistory.add(historyEntry);
      
      _requests[index] = currentRequest.copyWith(
        status: newStatus,
        updatedAt: currentTime,
        adminComments: adminComments,
        statusHistory: newStatusHistory,
      );

      final admin = _users.where((u) => u.name == selectedAdminName).firstOrNull;
      if (admin != null) {
        _logActivity(admin.id, 'status_changed', 
          'Changed ${currentRequest.typeName} status from ${currentRequest.status} to $newStatus',
          requestId: requestId);
      }
      
      // Send notification to request submitter
      _sendNotificationToUsers(
        [currentRequest.submittedBy],
        'Request Status Updated',
        'Your ${currentRequest.typeName} request status has been changed to $newStatus.',
        requestId: requestId,
      );
      
      return _requests[index];
    }
    throw Exception('Request not found');
  }

  Future<Request> assignRequest(String requestId, String adminId) async {
    await Future.delayed(Duration(milliseconds: 300));
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      final admin = _users.firstWhere((u) => u.id == adminId);
      _requests[index] = _requests[index].copyWith(
        assignedAdminId: adminId,
        assignedAdminName: admin.name,
        updatedAt: DateTime.now(),
      );
      
      _logActivity('1', 'request_assigned', 
        'Assigned ${_requests[index].typeName} to ${admin.name}',
        requestId: requestId);
      
      // Send notification to assigned admin
      _sendNotificationToUsers(
        [adminId],
        'Request Assigned',
        'A ${_requests[index].typeName} request has been assigned to you.',
        requestId: requestId,
      );
      
      return _requests[index];
    }
    throw Exception('Request not found');
  }

  Future<Request> updateRequestPriority(String requestId, Priority priority) async {
    await Future.delayed(Duration(milliseconds: 300));
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      _requests[index] = _requests[index].copyWith(
        priority: priority,
        updatedAt: DateTime.now(),
      );
      
      _logActivity('1', 'priority_changed', 
        'Changed ${_requests[index].typeName} priority to ${priority.toString().split('.').last}',
        requestId: requestId);
      
      return _requests[index];
    }
    throw Exception('Request not found');
  }

  Future<Request> updateRequestTags(String requestId, List<String> tags) async {
    await Future.delayed(Duration(milliseconds: 300));
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      _requests[index] = _requests[index].copyWith(
        tags: tags,
        updatedAt: DateTime.now(),
      );
      
      _logActivity('1', 'tags_updated', 
        'Updated tags for ${_requests[index].typeName}',
        requestId: requestId);
      
      return _requests[index];
    }
    throw Exception('Request not found');
  }

  Future<Request> updateRequestDueDate(String requestId, DateTime? dueDate) async {
    await Future.delayed(Duration(milliseconds: 300));
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      _requests[index] = _requests[index].copyWith(
        dueDate: dueDate,
        updatedAt: DateTime.now(),
      );
      
      _logActivity('1', 'due_date_updated', 
        'Updated due date for ${_requests[index].typeName}',
        requestId: requestId);
      
      return _requests[index];
    }
    throw Exception('Request not found');
  }


  // Templates
  Future<List<RequestTemplate>> getTemplates() async {
    await Future.delayed(Duration(milliseconds: 300));
    return List.from(_templates);
  }

  Future<RequestTemplate> createTemplate(RequestTemplate template) async {
    await Future.delayed(Duration(milliseconds: 300));
    final newTemplate = RequestTemplate(
      id: (++_templateCounter).toString(),
      name: template.name,
      description: template.description,
      typeId: template.typeId,
      predefinedValues: template.predefinedValues,
      createdBy: template.createdBy,
      createdAt: DateTime.now(),
    );
    _templates.add(newTemplate);
    
    _logActivity(template.createdBy, 'template_created', 'Created template: ${template.name}');
    
    return newTemplate;
  }

  Future<void> deleteTemplate(String templateId) async {
    await Future.delayed(Duration(milliseconds: 300));
    final template = _templates.where((t) => t.id == templateId).firstOrNull;
    if (template != null) {
      _templates.removeWhere((t) => t.id == templateId);
      _logActivity('1', 'template_deleted', 'Deleted template: ${template.name}');
    }
  }

  // Comments
  Future<List<RequestComment>> getRequestComments(String requestId) async {
    await Future.delayed(Duration(milliseconds: 300));
    return _comments.where((c) => c.requestId == requestId).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  Future<RequestComment> addComment(RequestComment comment) async {
    await Future.delayed(Duration(milliseconds: 300));
    final newComment = RequestComment(
      id: (++_commentCounter).toString(),
      requestId: comment.requestId,
      authorId: comment.authorId,
      authorName: comment.authorName,
      content: comment.content,
      createdAt: DateTime.now(),
      isPrivate: comment.isPrivate,
      mentions: comment.mentions,
      parentCommentId: comment.parentCommentId,
    );
    _comments.add(newComment);
    
    _logActivity(comment.authorId, 'comment_added', 
      'Added comment to request', requestId: comment.requestId);
    
    // Send notifications for mentions
    if (comment.mentions.isNotEmpty) {
      final mentionedUsers = _users.where((u) => 
        comment.mentions.contains(u.name) || comment.mentions.contains('@${u.name}')).toList();
      
      for (final user in mentionedUsers) {
        _sendNotificationToUsers(
          [user.id],
          'You were mentioned',
          '${comment.authorName} mentioned you in a comment.',
          requestId: comment.requestId,
        );
      }
    }
    
    // Notify request owner of new comment (if not private and not the commenter)
    final request = _requests.firstWhere((r) => r.id == comment.requestId);
    if (!comment.isPrivate && request.submittedBy != comment.authorId) {
      _sendNotificationToUsers(
        [request.submittedBy],
        'New Comment',
        '${comment.authorName} added a comment to your request.',
        requestId: comment.requestId,
      );
    }
    
    return newComment;
  }

  Future<void> deleteComment(String commentId) async {
    await Future.delayed(Duration(milliseconds: 300));
    final comment = _comments.where((c) => c.id == commentId).firstOrNull;
    if (comment != null) {
      _comments.removeWhere((c) => c.id == commentId);
      _logActivity(comment.authorId, 'comment_deleted', 
        'Deleted comment', requestId: comment.requestId);
    }
  }

  // File Attachments
  Future<FileAttachment> uploadFile(String requestId, String fileName, String fileType, 
      Uint8List fileData, String uploadedBy) async {
    await Future.delayed(Duration(milliseconds: 800)); // Simulate upload time
    
    final attachment = FileAttachment(
      id: (++_attachmentCounter).toString(),
      name: fileName,
      type: fileType,
      size: fileData.length,
      url: 'mock://files/${_attachmentCounter}/$fileName',
      uploadedAt: DateTime.now(),
      uploadedBy: uploadedBy,
    );
    
    _attachments.add(attachment);
    
    // Add to request
    final requestIndex = _requests.indexWhere((r) => r.id == requestId);
    if (requestIndex != -1) {
      final currentAttachments = List<FileAttachment>.from(_requests[requestIndex].attachments);
      currentAttachments.add(attachment);
      _requests[requestIndex] = _requests[requestIndex].copyWith(attachments: currentAttachments);
    }
    
    _logActivity(uploadedBy, 'file_uploaded', 
      'Uploaded file: $fileName', requestId: requestId);
    
    return attachment;
  }

  Future<void> deleteAttachment(String requestId, String attachmentId) async {
    await Future.delayed(Duration(milliseconds: 300));
    
    final attachment = _attachments.where((a) => a.id == attachmentId).firstOrNull;
    if (attachment != null) {
      _attachments.removeWhere((a) => a.id == attachmentId);
      
      // Remove from request
      final requestIndex = _requests.indexWhere((r) => r.id == requestId);
      if (requestIndex != -1) {
        final currentAttachments = _requests[requestIndex].attachments
            .where((a) => a.id != attachmentId).toList();
        _requests[requestIndex] = _requests[requestIndex].copyWith(attachments: currentAttachments);
      }
      
      _logActivity(attachment.uploadedBy, 'file_deleted', 
        'Deleted file: ${attachment.name}', requestId: requestId);
    }
  }

  // Dashboard Analytics
  Future<DashboardStats> getDashboardStats() async {
    await Future.delayed(Duration(milliseconds: 500));
    
    final totalRequests = _requests.length;
    final pendingRequests = _requests.where((r) => 
      r.status.toLowerCase().contains('pending')).length;
    final inProgressRequests = _requests.where((r) => 
      r.status.toLowerCase().contains('review') || 
      r.status.toLowerCase().contains('progress')).length;
    final completedRequests = _requests.where((r) => 
      ['approved', 'completed', 'delivered'].any((s) => r.status.toLowerCase().contains(s))).length;
    final overdueRequests = _requests.where((r) => r.isOverdue).length;
    
    // Group by category
    final requestsByCategory = <String, int>{};
    for (final request in _requests) {
      requestsByCategory[request.category] = 
        (requestsByCategory[request.category] ?? 0) + 1;
    }
    
    // Group by status
    final requestsByStatus = <String, int>{};
    for (final request in _requests) {
      requestsByStatus[request.status] = 
        (requestsByStatus[request.status] ?? 0) + 1;
    }
    
    // Group by priority
    final requestsByPriority = <String, int>{};
    for (final request in _requests) {
      final priority = request.priority.toString().split('.').last;
      requestsByPriority[priority] = 
        (requestsByPriority[priority] ?? 0) + 1;
    }
    
    // Top performers (admins who completed most requests)
    final adminPerformance = <String, int>{};
    for (final request in _requests) {
      if (request.assignedAdminName != null && 
          ['approved', 'completed', 'delivered'].any((s) => 
            request.status.toLowerCase().contains(s))) {
        adminPerformance[request.assignedAdminName!] = 
          (adminPerformance[request.assignedAdminName!] ?? 0) + 1;
      }
    }
    
    final topPerformers = adminPerformance.entries
        .map((e) => {'name': e.key, 'completed': e.value})
        .toList()
      ..sort((a, b) => (b['completed'] as int).compareTo(a['completed'] as int))
      ..take(5).toList();
    
    // Request trends (last 7 days)
    final requestTrends = <Map<String, dynamic>>[];
    for (int i = 6; i >= 0; i--) {
      final date = DateTime.now().subtract(Duration(days: i));
      final dayRequests = _requests.where((r) => 
        r.submittedAt.year == date.year &&
        r.submittedAt.month == date.month &&
        r.submittedAt.day == date.day).length;
      
      requestTrends.add({
        'date': '${date.day}/${date.month}',
        'requests': dayRequests,
      });
    }

    return DashboardStats(
      totalRequests: totalRequests,
      pendingRequests: pendingRequests,
      inProgressRequests: inProgressRequests,
      completedRequests: completedRequests,
      overdueRequests: overdueRequests,
      requestsByCategory: requestsByCategory,
      requestsByStatus: requestsByStatus,
      requestsByPriority: requestsByPriority,
      topPerformers: topPerformers,
      requestTrends: requestTrends,
    );
  }

  // Export functionality
  Future<String> exportRequestsToExcel({
    DateTime? startDate,
    DateTime? endDate,
    String? status,
    String? category,
  }) async {
    await Future.delayed(Duration(milliseconds: 1000)); // Simulate export time
    
    var requestsToExport = _requests.where((r) {
      bool matches = true;
      if (startDate != null && r.submittedAt.isBefore(startDate)) matches = false;
      if (endDate != null && r.submittedAt.isAfter(endDate)) matches = false;
      if (status != null && r.status != status) matches = false;
      if (category != null && r.category != category) matches = false;
      return matches;
    }).toList();
    
    // In a real app, this would generate an actual Excel file
    _logActivity('1', 'export_excel', 'Exported ${requestsToExport.length} requests to Excel');
    
    return 'mock://exports/requests_${DateTime.now().millisecondsSinceEpoch}.xlsx';
  }

  Future<String> exportRequestsToPDF({
    DateTime? startDate,
    DateTime? endDate,
    String? status,
    String? category,
  }) async {
    await Future.delayed(Duration(milliseconds: 800)); // Simulate export time
    
    var requestsToExport = _requests.where((r) {
      bool matches = true;
      if (startDate != null && r.submittedAt.isBefore(startDate)) matches = false;
      if (endDate != null && r.submittedAt.isAfter(endDate)) matches = false;
      if (status != null && r.status != status) matches = false;
      if (category != null && r.category != category) matches = false;
      return matches;
    }).toList();
    
    // In a real app, this would generate an actual PDF file
    _logActivity('1', 'export_pdf', 'Exported ${requestsToExport.length} requests to PDF');
    
    return 'mock://exports/requests_${DateTime.now().millisecondsSinceEpoch}.pdf';
  }

  // Get admin names for UI dropdown
  Future<List<String>> getAdminNames() async {
    await Future.delayed(Duration(milliseconds: 200));
    return List.from(_adminNames);
  }

  Future<List<User>> getAdminUsers() async {
    await Future.delayed(Duration(milliseconds: 300));
    return _users.where((u) => u.role == UserRole.admin && u.status == UserStatus.active).toList();
  }

  Future<RequestType?> getRequestTypeById(String typeId) async {
    await Future.delayed(Duration(milliseconds: 200));
    try {
      return _requestTypes.firstWhere((t) => t.id == typeId);
    } catch (e) {
      return null;
    }
  }

  // Notifications
  Future<List<AppNotification>> getUserNotifications(String userId) async {
    await Future.delayed(Duration(milliseconds: 300));
    return _appNotifications.where((n) => n.userId == userId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<int> getUnreadNotificationCount(String userId) async {
    await Future.delayed(Duration(milliseconds: 200));
    return _appNotifications.where((n) => n.userId == userId && !n.isRead).length;
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    await Future.delayed(Duration(milliseconds: 200));
    final index = _appNotifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _appNotifications[index] = _appNotifications[index].copyWith(isRead: true);
    }
  }

  Future<void> markAllNotificationsAsRead(String userId) async {
    await Future.delayed(Duration(milliseconds: 300));
    for (int i = 0; i < _appNotifications.length; i++) {
      if (_appNotifications[i].userId == userId && !_appNotifications[i].isRead) {
        _appNotifications[i] = _appNotifications[i].copyWith(isRead: true);
      }
    }
  }

  // Overdue request reminders
  Future<List<Request>> getOverdueRequests() async {
    await Future.delayed(Duration(milliseconds: 300));
    return _requests.where((r) => r.isOverdue).toList();
  }

  Future<List<Request>> getRequestsDueSoon({int days = 3}) async {
    await Future.delayed(Duration(milliseconds: 300));
    final cutoffDate = DateTime.now().add(Duration(days: days));
    return _requests.where((r) => 
      r.dueDate != null && 
      r.dueDate!.isBefore(cutoffDate) && 
      r.dueDate!.isAfter(DateTime.now()) &&
      !['Completed', 'Approved', 'Delivered', 'Rejected'].contains(r.status)
    ).toList();
  }

  // User Management Methods
  Future<List<User>> getUsers() async {
    await Future.delayed(Duration(milliseconds: 500));
    return List.from(_users);
  }

  Future<User> createUser(User user) async {
    await Future.delayed(Duration(milliseconds: 500));
    final newUser = User(
      id: (++_userCounter).toString(),
      name: user.name,
      email: user.email,
      password: user.password.isNotEmpty ? user.password : 'password123',
      role: user.role,
      status: user.status,
      createdAt: DateTime.now(),
      profileData: user.profileData,
      permissions: user.permissions,
      emailNotifications: user.emailNotifications,
      pushNotifications: user.pushNotifications,
    );
    _users.add(newUser);
    
    _logActivity('1', 'user_created', 'Created new user: ${user.name}');
    
    return newUser;
  }

  Future<User> updateUser(User user) async {
    await Future.delayed(Duration(milliseconds: 500));
    final index = _users.indexWhere((u) => u.id == user.id);
    if (index != -1) {
      _users[index] = user;
      _logActivity('1', 'user_updated', 'Updated user: ${user.name}');
      return user;
    }
    throw Exception('User not found');
  }

  Future<void> deleteUser(String userId) async {
    await Future.delayed(Duration(milliseconds: 500));
    final user = _users.where((u) => u.id == userId).firstOrNull;
    if (user != null) {
      _users.removeWhere((u) => u.id == userId);
      _logActivity('1', 'user_deleted', 'Deleted user: ${user.name}');
    }
  }

  Future<User> updateUserStatus(String userId, UserStatus status) async {
    await Future.delayed(Duration(milliseconds: 300));
    final index = _users.indexWhere((u) => u.id == userId);
    if (index != -1) {
      _users[index] = _users[index].copyWith(status: status);
      _logActivity('1', 'user_status_changed', 
        'Changed user status to ${status.toString().split('.').last}: ${_users[index].name}');
      return _users[index];
    }
    throw Exception('User not found');
  }

  Future<User> updateUserPermissions(String userId, List<String> permissions) async {
    await Future.delayed(Duration(milliseconds: 300));
    final index = _users.indexWhere((u) => u.id == userId);
    if (index != -1) {
      _users[index] = _users[index].copyWith(permissions: permissions);
      _logActivity('1', 'permissions_updated', 'Updated permissions for: ${_users[index].name}');
      return _users[index];
    }
    throw Exception('User not found');
  }

  // Profile Fields Management
  Future<List<UserProfileField>> getProfileFields() async {
    await Future.delayed(Duration(milliseconds: 300));
    return List.from(_profileFields);
  }

  Future<UserProfileField> createProfileField(UserProfileField field) async {
    await Future.delayed(Duration(milliseconds: 300));
    final newField = UserProfileField(
      id: (++_profileFieldCounter).toString(),
      name: field.name,
      type: field.type,
      options: field.options,
      required: field.required,
    );
    _profileFields.add(newField);
    _logActivity('1', 'profile_field_created', 'Created profile field: ${field.name}');
    return newField;
  }

  Future<UserProfileField> updateProfileField(UserProfileField field) async {
    await Future.delayed(Duration(milliseconds: 300));
    final index = _profileFields.indexWhere((f) => f.id == field.id);
    if (index != -1) {
      _profileFields[index] = field;
      _logActivity('1', 'profile_field_updated', 'Updated profile field: ${field.name}');
      return field;
    }
    throw Exception('Profile field not found');
  }

  Future<void> deleteProfileField(String fieldId) async {
    await Future.delayed(Duration(milliseconds: 300));
    final field = _profileFields.where((f) => f.id == fieldId).firstOrNull;
    if (field != null) {
      _profileFields.removeWhere((f) => f.id == fieldId);
      _logActivity('1', 'profile_field_deleted', 'Deleted profile field: ${field.name}');
    }
  }

  // Permissions Management
  Future<List<Permission>> getPermissions() async {
    await Future.delayed(Duration(milliseconds: 300));
    return List.from(_permissions);
  }

  // Activity Logs
  Future<List<ActivityLog>> getAllActivityLogs() async {
    await Future.delayed(Duration(milliseconds: 300));
    return List.from(_activityLogs.reversed);
  }

  Future<List<ActivityLog>> getUserActivityLogs(String userId) async {
    await Future.delayed(Duration(milliseconds: 300));
    return _activityLogs.where((log) => log.userId == userId).toList().reversed.toList();
  }

  // User Notifications (Broadcast)
  Future<List<UserNotification>> getNotifications() async {
    await Future.delayed(Duration(milliseconds: 300));
    return List.from(_notifications.reversed);
  }

  Future<UserNotification> sendNotification(UserNotification notification) async {
    await Future.delayed(Duration(milliseconds: 500));
    final newNotification = UserNotification(
      id: (++_userNotificationCounter).toString(),
      title: notification.title,
      message: notification.message,
      createdAt: DateTime.now(),
      targetUserIds: notification.targetUserIds,
      senderName: notification.senderName,
    );
    _notifications.add(newNotification);
    
    // Also create in-app notifications for each user
    for (final userId in notification.targetUserIds) {
      _sendNotificationToUsers([userId], notification.title, notification.message);
    }
    
    _logActivity('1', 'notification_sent', 'Sent notification: ${notification.title}');
    
    return newNotification;
  }

  Future<void> deleteNotification(String notificationId) async {
    await Future.delayed(Duration(milliseconds: 300));
    final notification = _notifications.where((n) => n.id == notificationId).firstOrNull;
    if (notification != null) {
      _notifications.removeWhere((n) => n.id == notificationId);
      _logActivity('1', 'notification_deleted', 'Deleted notification: ${notification.title}');
    }
  }

  // Legacy login method
  Future<User?> loginUser(String email, String password) async {
    await Future.delayed(Duration(milliseconds: 500));
    final user = _users.where((u) => u.email == email && u.status == UserStatus.active).firstOrNull;
    if (user != null) {
      final index = _users.indexWhere((u) => u.id == user.id);
      _users[index] = user.copyWith(lastLoginAt: DateTime.now());
      _logActivity(user.id, 'login', 'User logged in');
      return _users[index];
    }
    return null;
  }

  Future<void> logoutUser(String userId) async {
    await Future.delayed(Duration(milliseconds: 200));
    _logActivity(userId, 'logout', 'User logged out');
  }

  // Search functionality
  Future<Map<String, List<dynamic>>> globalSearch(String query) async {
    await Future.delayed(Duration(milliseconds: 500));
    final lowerQuery = query.toLowerCase();
    
    // Search requests
    final matchingRequests = _requests.where((r) =>
      r.typeName.toLowerCase().contains(lowerQuery) ||
      r.status.toLowerCase().contains(lowerQuery) ||
      r.category.toLowerCase().contains(lowerQuery) ||
      r.tags.any((tag) => tag.toLowerCase().contains(lowerQuery)) ||
      r.fieldValues.values.any((value) => 
        value.toString().toLowerCase().contains(lowerQuery))
    ).toList();
    
    // Search users
    final matchingUsers = _users.where((u) =>
      u.name.toLowerCase().contains(lowerQuery) ||
      u.email.toLowerCase().contains(lowerQuery) ||
      u.role.toString().split('.').last.toLowerCase().contains(lowerQuery)
    ).toList();
    
    // Search comments
    final matchingComments = _comments.where((c) =>
      c.content.toLowerCase().contains(lowerQuery) ||
      c.authorName.toLowerCase().contains(lowerQuery)
    ).toList();
    
    return {
      'requests': matchingRequests,
      'users': matchingUsers,
      'comments': matchingComments,
    };
  }

  // Tag management
  Future<List<String>> getAllTags() async {
    await Future.delayed(Duration(milliseconds: 200));
    final allTags = <String>{};
    for (final request in _requests) {
      allTags.addAll(request.tags);
    }
    return allTags.toList()..sort();
  }

  Future<List<String>> getPopularTags({int limit = 10}) async {
    await Future.delayed(Duration(milliseconds: 200));
    final tagCounts = <String, int>{};
    
    for (final request in _requests) {
      for (final tag in request.tags) {
        tagCounts[tag] = (tagCounts[tag] ?? 0) + 1;
      }
    }
    
    final sortedTags = tagCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return sortedTags.take(limit).map((e) => e.key).toList();
  }

  // Auto-transition for status workflow
  Future<void> processAutoTransitions() async {
    await Future.delayed(Duration(milliseconds: 300));
    
    for (final request in _requests) {
      final requestType = _requestTypes.firstWhere((t) => t.id == request.typeId);
      final currentStatus = requestType.statusWorkflow
          .where((s) => s.name == request.status).firstOrNull;
      
      if (currentStatus != null && currentStatus.autoTransition && 
          currentStatus.autoTransitionDays != null) {
        final daysSinceUpdate = DateTime.now()
            .difference(request.updatedAt ?? request.submittedAt).inDays;
        
        if (daysSinceUpdate >= currentStatus.autoTransitionDays!) {
          // Find next status
          final nextStatusIndex = requestType.statusWorkflow
              .indexWhere((s) => s.id == currentStatus.id) + 1;
          
          if (nextStatusIndex < requestType.statusWorkflow.length) {
            final nextStatus = requestType.statusWorkflow[nextStatusIndex];
            
            await updateRequestStatus(
              request.id,
              nextStatus.name,
              adminComments: 'Auto-transitioned after ${currentStatus.autoTransitionDays} days',
              adminName: 'System',
            );
          }
        }
      }
    }
  }
}


