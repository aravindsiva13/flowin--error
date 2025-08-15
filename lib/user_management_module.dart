Padding(
                              padding: EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.send, size: 16),
                                      SizedBox(width: 8),
                                      Text('Sent by: ${notification.senderName}'),
                                    ],
                                  ),
                                  SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(Icons.category, size: 16),
                                      SizedBox(width: 8),
                                      Text('Type: ${notification.type}'),
                                    ],
                                  ),
                                  if (notification.relatedRequestId != null) ...[
                                    SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Icon(Icons.link, size: 16),
                                        SizedBox(width: 8),
                                        Text('Related Request: ${notification.relatedRequestId}'),
                                      ],
                                    ),
                                  ],
                                  SizedBox(height: 16),
                                  Text('Recipients: ${notification.targetUserIds.length} users'),
                                  SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                      ElevatedButton.icon(
                                        onPressed: () => _viewRecipients(notification),
                                        icon: Icon(Icons.people, size: 16),
                                        label: Text('View Recipients'),
                                      ),
                                      ElevatedButton.icon(
                                        onPressed: () => _resendNotification(notification),
                                        icon: Icon(Icons.send, size: 16),
                                        label: Text('Resend'),
                                        style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _sendNotification() {
    showDialog(
      context: context,
      builder: (context) => SendNotificationDialog(
        apiService: widget.apiService,
        onSent: _loadNotifications,
      ),
    );
  }

  void _resendNotification(UserNotification notification) async {
    try {
      await widget.apiService.sendNotification(UserNotification(
        id: '',
        title: '[RESENT] ${notification.title}',
        message: notification.message,
        createdAt: DateTime.now(),
        targetUserIds: notification.targetUserIds,
        senderName: notification.senderName,
        type: notification.type,
        relatedRequestId: notification.relatedRequestId,
      ));
      _loadNotifications();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Notification resent successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error resending notification: $e')),
      );
    }
  }

  void _deleteNotification(UserNotification notification) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Notification'),
        content: Text('Are you sure you want to delete "${notification.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await widget.apiService.deleteNotification(notification.id);
        _loadNotifications();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Notification deleted successfully')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting notification: $e')),
        );
      }
    }
  }

  void _viewRecipients(UserNotification notification) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Notification Recipients'),
        content: Container(
          width: double.maxFinite,
          height: 300,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Title: ${notification.title}'),
              SizedBox(height: 8),
              Text('Recipients: ${notification.targetUserIds.length} users'),
              SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: notification.targetUserIds.length,
                  itemBuilder: (context, index) {
                    final userId = notification.targetUserIds[index];
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text((index + 1).toString()),
                      ),
                      title: Text('User ID: $userId'),
                      dense: true,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

// Send Notification Dialog
class SendNotificationDialog extends StatefulWidget {
  final MockApiService apiService;
  final VoidCallback onSent;
  final List<String>? preselectedUserIds;

  SendNotificationDialog({
    required this.apiService,
    required this.onSent,
    this.preselectedUserIds,
  });

  @override
  _SendNotificationDialogState createState() => _SendNotificationDialogState();
}

class _SendNotificationDialogState extends State<SendNotificationDialog> {
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  List<User> _allUsers = [];
  Set<String> _selectedUsers = {};
  bool _sendToAll = false;
  bool _loading = true;
  bool _sending = false;
  String _notificationType = 'general';

  @override
  void initState() {
    super.initState();
    if (widget.preselectedUserIds != null) {
      _selectedUsers.addAll(widget.preselectedUserIds!);
    }
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _loading = true);
    try {
      final users = await widget.apiService.getUsers();
      setState(() {
        _allUsers = users.where((u) => u.status == UserStatus.active).toList();
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Send Notification'),
      content: Container(
        width: double.maxFinite,
        height: 500,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
              ),
              SizedBox(height: 16),
              TextField(
                controller: _messageController,
                decoration: InputDecoration(
                  labelText: 'Message',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.message),
                ),
                maxLines: 3,
              ),
              SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _notificationType,
                decoration: InputDecoration(
                  labelText: 'Notification Type',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: [
                  DropdownMenuItem(value: 'general', child: Text('General')),
                  DropdownMenuItem(value: 'announcement', child: Text('Announcement')),
                  DropdownMenuItem(value: 'reminder', child: Text('Reminder')),
                  DropdownMenuItem(value: 'warning', child: Text('Warning')),
                  DropdownMenuItem(value: 'urgent', child: Text('Urgent')),
                ],
                onChanged: (value) => setState(() => _notificationType = value!),
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Checkbox(
                    value: _sendToAll,
                    onChanged: (value) {
                      setState(() {
                        _sendToAll = value!;
                        if (_sendToAll) {
                          _selectedUsers = _allUsers.map((u) => u.id).toSet();
                        } else {
                          _selectedUsers.clear();
                          if (widget.preselectedUserIds != null) {
                            _selectedUsers.addAll(widget.preselectedUserIds!);
                          }
                        }
                      });
                    },
                  ),
                  Text('Send to all active users'),
                ],
              ),
              if (!_sendToAll && !_loading) ...[
                SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Text('Select Recipients:', style: TextStyle(fontWeight: FontWeight.bold)),
                            Spacer(),
                            Text('${_selectedUsers.length} selected'),
                          ],
                        ),
                      ),
                      Divider(height: 1),
                      Container(
                        height: 200,
                        child: ListView.builder(
                          itemCount: _allUsers.length,
                          itemBuilder: (context, index) {
                            final user = _allUsers[index];
                            return CheckboxListTile(
                              title: Text(user.name),
                              subtitle: Text('${user.email} • ${user.role.toString().split('.').last.toUpperCase()}'),
                              value: _selectedUsers.contains(user.id),
                              onChanged: (value) {
                                setState(() {
                                  if (value == true) {
                                    _selectedUsers.add(user.id);
                                  } else {
                                    _selectedUsers.remove(user.id);
                                  }
                                });
                              },
                              secondary: CircleAvatar(
                                child: Text(user.name.substring(0, 1).toUpperCase()),
                                backgroundColor: user.role == UserRole.admin ? Colors.purple : Colors.blue,
                              ),
                              dense: true,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_loading) ...[
                SizedBox(height: 16),
                Center(child: CircularProgressIndicator()),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _sending ? null : _sendNotification,
          child: _sending
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 8),
                    Text('Sending...'),
                  ],
                )
              : Text('Send to ${_selectedUsers.length} users'),
        ),
      ],
    );
  }

  Future<void> _sendNotification() async {
    if (_titleController.text.isEmpty || _messageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    if (_selectedUsers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select at least one recipient')),
      );
      return;
    }

    setState(() => _sending = true);
    try {
      final notification = UserNotification(
        id: '',
        title: _titleController.text,
        message: _messageController.text,
        createdAt: DateTime.now(),
        targetUserIds: _selectedUsers.toList(),
        senderName: 'Admin', // In real app, get current admin name
        type: _notificationType,
      );

      await widget.apiService.sendNotification(notification);
      widget.onSent();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Notification sent to ${_selectedUsers.length} users')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error sending notification: $e')),
      );
    } finally {
      setState(() => _sending = false);
    }
  }
}            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _saveSettings,
          child: _saving
              ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : Text('Save'),
        ),
      ],
    );
  }

  Future<void> _saveSettings() async {
    setState(() => _saving = true);
    try {
      await widget.apiService.updateNotificationSettings(widget.user.id, _settings);
      widget.onUpdated();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Notification settings updated successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating settings: $e')),
      );
    } finally {
      setState(() => _saving = false);
    }
  }
}

// Profile Fields Tab
class ProfileFieldsTab extends StatefulWidget {
  final MockApiService apiService;

  ProfileFieldsTab({required this.apiService});

  @override
  _ProfileFieldsTabState createState() => _ProfileFieldsTabState();
}

class _ProfileFieldsTabState extends State<ProfileFieldsTab> {
  List<UserProfileField> _profileFields = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfileFields();
  }

  Future<void> _loadProfileFields() async {
    setState(() => _loading = true);
    try {
      final fields = await widget.apiService.getProfileFields();
      setState(() {
        _profileFields = fields;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Profile Fields',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _createProfileField,
                  icon: Icon(Icons.add),
                  label: Text('Add Field'),
                ),
              ],
            ),
          ),
          Expanded(
            child: _profileFields.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.person_add, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('No profile fields configured', style: TextStyle(fontSize: 18, color: Colors.grey)),
                        SizedBox(height: 8),
                        Text('Create custom fields to collect additional user information', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _profileFields.length,
                    itemBuilder: (context, index) {
                      final field = _profileFields[index];
                      return Card(
                        margin: EdgeInsets.only(bottom: 16),
                        child: ExpansionTile(
                          title: Text(field.name),
                          subtitle: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _getFieldTypeColor(field.type),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  field.type.toUpperCase(),
                                  style: TextStyle(color: Colors.white, fontSize: 12),
                                ),
                              ),
                              SizedBox(width: 8),
                              if (field.required)
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    'REQUIRED',
                                    style: TextStyle(color: Colors.white, fontSize: 12),
                                  ),
                                ),
                            ],
                          ),
                          trailing: PopupMenuButton(
                            onSelected: (value) {
                              if (value == 'edit') {
                                _editProfileField(field);
                              } else if (value == 'delete') {
                                _deleteProfileField(field.id);
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(value: 'edit', child: Text('Edit')),
                              PopupMenuItem(value: 'delete', child: Text('Delete')),
                            ],
                          ),
                          children: [
                            Padding(
                              padding: EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(_getFieldTypeIcon(field.type)),
                                      SizedBox(width: 8),
                                      Text('Field Type: ${field.type}'),
                                    ],
                                  ),
                                  SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(field.required ? Icons.star : Icons.star_border),
                                      SizedBox(width: 8),
                                      Text(field.required ? 'Required field' : 'Optional field'),
                                    ],
                                  ),
                                  if (field.options.isNotEmpty) ...[
                                    SizedBox(height: 16),
                                    Text('Options:', style: TextStyle(fontWeight: FontWeight.bold)),
                                    SizedBox(height: 8),
                                    Wrap(
                                      spacing: 8,
                                      children: field.options.map((option) => Chip(
                                        label: Text(option),
                                        backgroundColor: Colors.blue.shade100,
                                      )).toList(),
                                    ),
                                  ],
                                  SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                      ElevatedButton.icon(
                                        onPressed: () => _editProfileField(field),
                                        icon: Icon(Icons.edit, size: 16),
                                        label: Text('Edit'),
                                        style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                                      ),
                                      ElevatedButton.icon(
                                        onPressed: () => _duplicateProfileField(field),
                                        icon: Icon(Icons.copy, size: 16),
                                        label: Text('Duplicate'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Color _getFieldTypeColor(String type) {
    switch (type) {
      case 'text':
        return Colors.blue;
      case 'dropdown':
        return Colors.green;
      case 'date':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getFieldTypeIcon(String type) {
    switch (type) {
      case 'text':
        return Icons.text_fields;
      case 'dropdown':
        return Icons.arrow_drop_down_circle;
      case 'date':
        return Icons.calendar_today;
      default:
        return Icons.help;
    }
  }

  void _createProfileField() {
    _showProfileFieldDialog();
  }

  void _editProfileField(UserProfileField field) {
    _showProfileFieldDialog(field: field);
  }

  void _duplicateProfileField(UserProfileField field) async {
    try {
      final duplicatedField = UserProfileField(
        id: '',
        name: '${field.name} (Copy)',
        type: field.type,
        options: field.options,
        required: field.required,
      );
      await widget.apiService.createProfileField(duplicatedField);
      _loadProfileFields();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profile field duplicated successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error duplicating profile field: $e')),
      );
    }
  }

  void _showProfileFieldDialog({UserProfileField? field}) {
    showDialog(
      context: context,
      builder: (context) => ProfileFieldDialog(
        field: field,
        onSave: (savedField) async {
          if (field == null) {
            await widget.apiService.createProfileField(savedField);
          } else {
            await widget.apiService.updateProfileField(savedField);
          }
          _loadProfileFields();
        },
      ),
    );
  }

  Future<void> _deleteProfileField(String fieldId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Profile Field'),
        content: Text('Are you sure you want to delete this profile field? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await widget.apiService.deleteProfileField(fieldId);
        _loadProfileFields();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Profile field deleted successfully')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting profile field: $e')),
        );
      }
    }
  }
}

// Profile Field Dialog
class ProfileFieldDialog extends StatefulWidget {
  final UserProfileField? field;
  final Function(UserProfileField) onSave;

  ProfileFieldDialog({this.field, required this.onSave});

  @override
  _ProfileFieldDialogState createState() => _ProfileFieldDialogState();
}

class _ProfileFieldDialogState extends State<ProfileFieldDialog> {
  final _nameController = TextEditingController();
  String _selectedType = 'text';
  bool _required = false;
  final List<String> _options = [];

  @override
  void initState() {
    super.initState();
    if (widget.field != null) {
      _nameController.text = widget.field!.name;
      _selectedType = widget.field!.type;
      _required = widget.field!.required;
      _options.addAll(widget.field!.options);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.field == null ? 'Add Profile Field' : 'Edit Profile Field'),
      content: Container(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Field Name',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedType,
                decoration: InputDecoration(
                  labelText: 'Field Type',
                  border: OutlineInputBorder(),
                ),
                items: ['text', 'dropdown', 'date'].map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Row(
                      children: [
                        Icon(_getTypeIcon(type)),
                        SizedBox(width: 8),
                        Text(type.toUpperCase()),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedType = value!);
                },
              ),
              SizedBox(height: 16),
              CheckboxListTile(
                title: Text('Required Field'),
                subtitle: Text('Users must fill this field'),
                value: _required,
                onChanged: (value) => setState(() => _required = value!),
              ),
              if (_selectedType == 'dropdown') ...[
                SizedBox(height: 16),
                Row(
                  children: [
                    Text('Options:', style: TextStyle(fontWeight: FontWeight.bold)),
                    Spacer(),
                    TextButton.icon(
                      onPressed: _addOption,
                      icon: Icon(Icons.add, size: 16),
                      label: Text('Add Option'),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                ..._options.asMap().entries.map((entry) {
                  return Card(
                    margin: EdgeInsets.only(bottom: 4),
                    child: ListTile(
                      title: Text(entry.value),
                      trailing: IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () =>
                            setState(() => _options.removeAt(entry.key)),
                      ),
                      dense: true,
                    ),
                  );
                }).toList(),
                if (_options.isEmpty)
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'No options added yet. Click "Add Option" to create dropdown choices.',
                      style: TextStyle(color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _saveField,
          child: Text('Save'),
        ),
      ],
    );
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'text':
        return Icons.text_fields;
      case 'dropdown':
        return Icons.arrow_drop_down_circle;
      case 'date':
        return Icons.calendar_today;
      default:
        return Icons.help;
    }
  }

  void _addOption() {
    showDialog(
      context: context,
      builder: (context) {
        final controller = TextEditingController();
        return AlertDialog(
          title: Text('Add Option'),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              labelText: 'Option Value',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.isNotEmpty && !_options.contains(controller.text)) {
                  setState(() => _options.add(controller.text));
                  Navigator.pop(context);
                }
              },
              child: Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _saveField() {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter a field name')),
      );
      return;
    }
    
    if (_selectedType == 'dropdown' && _options.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please add at least one option for dropdown field')),
      );
      return;
    }

    final field = UserProfileField(
      id: widget.field?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      type: _selectedType,
      required: _required,
      options: _selectedType == 'dropdown' ? _options : [],
    );

    widget.onSave(field);
    Navigator.pop(context);
  }
}

// Activity Logs Tab
class ActivityLogsTab extends StatefulWidget {
  final MockApiService apiService;

  ActivityLogsTab({required this.apiService});

  @override
  _ActivityLogsTabState createState() => _ActivityLogsTabState();
}

class _ActivityLogsTabState extends State<ActivityLogsTab> {
  List<ActivityLog> _activityLogs = [];
  List<ActivityLog> _filteredLogs = [];
  bool _loading = true;
  String _searchQuery = '';
  String? _actionFilter;
  String? _userFilter;

  @override
  void initState() {
    super.initState();
    _loadActivityLogs();
  }

  Future<void> _loadActivityLogs() async {
    setState(() => _loading = true);
    try {
      final logs = await widget.apiService.getAllActivityLogs();
      setState(() {
        _activityLogs = logs;
        _filteredLogs = logs;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  void _filterLogs() {
    setState(() {
      _filteredLogs = _activityLogs.where((log) {
        final matchesSearch = log.userName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                             log.description.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchesAction = _actionFilter == null || log.action == _actionFilter;
        final matchesUser = _userFilter == null || log.userId == _userFilter;
        return matchesSearch && matchesAction && matchesUser;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Center(child: CircularProgressIndicator());
    }

    final uniqueActions = _activityLogs.map((log) => log.action).toSet().toList();
    final uniqueUsers = _activityLogs.map((log) => log.userName).toSet().toList();

    return Column(
      children: [
        Card(
          margin: EdgeInsets.all(16),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search activity logs...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    _searchQuery = value;
                    _filterLogs();
                  },
                ),
                SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        decoration: InputDecoration(
                          labelText: 'Action',
                          border: OutlineInputBorder(),
                        ),
                        value: _actionFilter,
                        items: [
                          DropdownMenuItem(value: null, child: Text('All Actions')),
                          ...uniqueActions.map((action) => DropdownMenuItem(
                            value: action,
                            child: Text(action.toUpperCase()),
                          )),
                        ],
                        onChanged: (value) {
                          _actionFilter = value;
                          _filterLogs();
                        },
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        decoration: InputDecoration(
                          labelText: 'User',
                          border: OutlineInputBorder(),
                        ),
                        value: _userFilter,
                        items: [
                          DropdownMenuItem(value: null, child: Text('All Users')),
                          ...uniqueUsers.map((user) => DropdownMenuItem(
                            value: user,
                            child: Text(user),
                          )),
                        ],
                        onChanged: (value) {
                          _userFilter = value;
                          _filterLogs();
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${_filteredLogs.length} of ${_activityLogs.length} logs'),
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => _exportLogs(),
                          icon: Icon(Icons.download),
                          tooltip: 'Export Logs',
                        ),
                        IconButton(
                          onPressed: _loadActivityLogs,
                          icon: Icon(Icons.refresh),
                          tooltip: 'Refresh',
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: _filteredLogs.isEmpty
              ? Center(child: Text('No activity logs found'))
              : ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _filteredLogs.length,
                  itemBuilder: (context, index) {
                    final log = _filteredLogs[index];
                    return Card(
                      margin: EdgeInsets.only(bottom: 8),
                      child: ExpansionTile(
                        leading: CircleAvatar(
                          backgroundColor: _getActionColor(log.action),
                          child: Icon(
                            _getActivityIcon(log.action),
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        title: Text(log.description),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('by ${log.userName}'),
                            Text(_formatDateTime(log.timestamp)),
                          ],
                        ),
                        trailing: Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getActionColor(log.action),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            log.action.toUpperCase(),
                            style: TextStyle(color: Colors.white, fontSize: 10),
                          ),
                        ),
                        children: [
                          Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.person, size: 16),
                                    SizedBox(width: 8),
                                    Text('User ID: ${log.userId}'),
                                  ],
                                ),
                                if (log.ipAddress != null) ...[
                                  SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(Icons.computer, size: 16),
                                      SizedBox(width: 8),
                                      Text('IP Address: ${log.ipAddress}'),
                                    ],
                                  ),
                                ],
                                if (log.metadata != null && log.metadata!.isNotEmpty) ...[
                                  SizedBox(height: 16),
                                  Text('Additional Information:', style: TextStyle(fontWeight: FontWeight.bold)),
                                  SizedBox(height: 8),
                                  ...log.metadata!.entries.map((entry) => Padding(
                                    padding: EdgeInsets.only(bottom: 4),
                                    child: Row(
                                      children: [
                                        Text('${entry.key}: ', style: TextStyle(fontWeight: FontWeight.bold)),
                                        Expanded(child: Text(entry.value.toString())),
                                      ],
                                    ),
                                  )).toList(),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  IconData _getActivityIcon(String action) {
    switch (action.toLowerCase()) {
      case 'login':
        return Icons.login;
      case 'logout':
        return Icons.logout;
      case 'request_created':
        return Icons.add_circle;
      case 'request_updated':
        return Icons.edit;
      case 'user_created':
        return Icons.person_add;
      case 'user_updated':
        return Icons.person;
      case 'status_changed':
        return Icons.update;
      case 'password_changed':
        return Icons.key;
      default:
        return Icons.info;
    }
  }

  Color _getActionColor(String action) {
    switch (action.toLowerCase()) {
      case 'login':
        return Colors.green;
      case 'logout':
        return Colors.grey;
      case 'request_created':
        return Colors.blue;
      case 'request_updated':
        return Colors.orange;
      case 'user_created':
        return Colors.purple;
      case 'user_updated':
        return Colors.indigo;
      case 'status_changed':
        return Colors.amber;
      case 'password_changed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _exportLogs() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Export Activity Logs'),
        content: Text('Choose export format:'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Exporting activity logs to Excel...')),
              );
            },
            child: Text('Excel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Exporting activity logs to PDF...')),
              );
            },
            child: Text('PDF'),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

// Notifications Tab
class NotificationsTab extends StatefulWidget {
  final MockApiService apiService;

  NotificationsTab({required this.apiService});

  @override
  _NotificationsTabState createState() => _NotificationsTabState();
}

class _NotificationsTabState extends State<NotificationsTab> {
  List<UserNotification> _notifications = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() => _loading = true);
    try {
      final notifications = await widget.apiService.getNotifications();
      setState(() {
        _notifications = notifications;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Notifications',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _sendNotification,
                  icon: Icon(Icons.send),
                  label: Text('Send Notification'),
                ),
              ],
            ),
          ),
          Expanded(
            child: _notifications.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.notifications_none, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('No notifications sent', style: TextStyle(fontSize: 18, color: Colors.grey)),
                        SizedBox(height: 8),
                        Text('Send notifications to keep users informed', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _notifications.length,
                    itemBuilder: (context, index) {
                      final notification = _notifications[index];
                      return Card(
                        margin: EdgeInsets.only(bottom: 16),
                        child: ExpansionTile(
                          title: Text(notification.title),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(notification.message),
                              SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.person, size: 16, color: Colors.grey),
                                  SizedBox(width: 4),
                                  Text('${notification.targetUserIds.length} recipients'),
                                  SizedBox(width: 16),
                                  Icon(Icons.schedule, size: 16, color: Colors.grey),
                                  SizedBox(width: 4),
                                  Text(_formatDateTime(notification.createdAt)),
                                ],
                              ),
                            ],
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'resend') {
                                _resendNotification(notification);
                              } else if (value == 'delete') {
                                _deleteNotification(notification);
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(value: 'resend', child: Text('Resend')),
                              PopupMenuItem(value: 'delete', child: Text('Delete')),
                            ],
                          ),
                          children: [
                            Padding(
                              padding: EdgeInsets.all(16),}

// User Details Screen
class UserDetailsScreen extends StatefulWidget {
  final User user;
  final MockApiService apiService;
  final VoidCallback onUpdated;

  UserDetailsScreen({
    required this.user,
    required this.apiService,
    required this.onUpdated,
  });

  @override
  _UserDetailsScreenState createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<ActivityLog> _activityLogs = [];
  List<Request> _userRequests = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadUserData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    setState(() => _loading = true);
    try {
      final logs = await widget.apiService.getUserActivityLogs(widget.user.id);
      final requests = await widget.apiService.getRequests(userId: widget.user.id);
      setState(() {
        _activityLogs = logs;
        _userRequests = requests;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.user.name),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => UserFormScreen(
                  apiService: widget.apiService,
                  user: widget.user,
                  onSaved: widget.onUpdated,
                ),
              ),
            ),
            icon: Icon(Icons.edit),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'reset_password') {
                _resetPassword();
              } else if (value == 'send_notification') {
                _sendNotification();
              } else if (value == 'deactivate') {
                _toggleUserStatus();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'reset_password', child: Text('Reset Password')),
              PopupMenuItem(value: 'send_notification', child: Text('Send Notification')),
              PopupMenuItem(
                value: 'deactivate',
                child: Text(widget.user.status == UserStatus.active ? 'Deactivate' : 'Activate'),
              ),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(icon: Icon(Icons.info), text: 'Profile'),
            Tab(icon: Icon(Icons.assignment), text: 'Requests'),
            Tab(icon: Icon(Icons.history), text: 'Activity'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildProfileTab(),
          _buildRequestsTab(),
          _buildActivityTab(),
        ],
      ),
    );
  }

  Widget _buildProfileTab() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundImage: widget.user.profileImageUrl != null
                          ? NetworkImage(widget.user.profileImageUrl!)
                          : null,
                      child: widget.user.profileImageUrl == null
                          ? Text(
                              widget.user.name.substring(0, 1).toUpperCase(),
                              style: TextStyle(fontSize: 32),
                            )
                          : null,
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.user.name,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          Text(widget.user.email),
                          SizedBox(height: 8),
                          Row(
                            children: [
                              _buildRoleChip(widget.user.role),
                              SizedBox(width: 8),
                              _buildStatusChip(widget.user.status),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Divider(),
                SizedBox(height: 16),
                _buildInfoRow('User ID', widget.user.id),
                _buildInfoRow('Created', _formatDate(widget.user.createdAt)),
                _buildInfoRow(
                  'Last Login',
                  widget.user.lastLoginAt != null
                      ? _formatDateTime(widget.user.lastLoginAt!)
                      : 'Never',
                ),
                if (widget.user.profileData.isNotEmpty) ...[
                  SizedBox(height: 16),
                  Text('Profile Information', style: Theme.of(context).textTheme.titleMedium),
                  SizedBox(height: 8),
                  ...widget.user.profileData.entries.map((entry) =>
                      _buildInfoRow(entry.key, entry.value.toString())),
                ],
              ],
            ),
          ),
        ),
        SizedBox(height: 16),
        Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Permissions', style: Theme.of(context).textTheme.titleMedium),
                SizedBox(height: 16),
                if (widget.user.permissions.isEmpty)
                  Text('No special permissions assigned', style: TextStyle(color: Colors.grey))
                else
                  Wrap(
                    spacing: 8,
                    children: widget.user.permissions.map((permission) => Chip(
                      label: Text(permission),
                      backgroundColor: Colors.blue.shade100,
                    )).toList(),
                  ),
                SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => _editPermissions(),
                  icon: Icon(Icons.security, size: 16),
                  label: Text('Edit Permissions'),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 16),
        Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Notification Settings', style: Theme.of(context).textTheme.titleMedium),
                SizedBox(height: 16),
                _buildNotificationSetting('In-app notifications', widget.user.notificationSettings.inAppNotifications),
                _buildNotificationSetting('Email notifications', widget.user.notificationSettings.emailNotifications),
                _buildNotificationSetting('Push notifications', widget.user.notificationSettings.pushNotifications),
                _buildNotificationSetting('Assignment notifications', widget.user.notificationSettings.notifyOnAssignment),
                _buildNotificationSetting('Status change notifications', widget.user.notificationSettings.notifyOnStatusChange),
                _buildNotificationSetting('Comment notifications', widget.user.notificationSettings.notifyOnComment),
                _buildNotificationSetting('Mention notifications', widget.user.notificationSettings.notifyOnMention),
                SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => _editNotificationSettings(),
                  icon: Icon(Icons.notifications, size: 16),
                  label: Text('Edit Settings'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRequestsTab() {
    if (_loading) {
      return Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        Card(
          margin: EdgeInsets.all(16),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Total Requests',
                    _userRequests.length.toString(),
                    Icons.list_alt,
                    Colors.blue,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    'Pending',
                    _userRequests.where((r) => r.status.toLowerCase().contains('pending')).length.toString(),
                    Icons.pending,
                    Colors.orange,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    'Approved',
                    _userRequests.where((r) => r.status.toLowerCase().contains('approved')).length.toString(),
                    Icons.check_circle,
                    Colors.green,
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: _userRequests.isEmpty
              ? Center(child: Text('No requests found'))
              : ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _userRequests.length,
                  itemBuilder: (context, index) {
                    final request = _userRequests[index];
                    return Card(
                      margin: EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(request.typeName),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Status: ${request.status}'),
                            Text('Submitted: ${_formatDate(request.submittedAt)}'),
                          ],
                        ),
                        trailing: _buildPriorityChip(request.priority),
                        onTap: () => _viewRequest(request),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildActivityTab() {
    if (_loading) {
      return Center(child: CircularProgressIndicator());
    }

    return _activityLogs.isEmpty
        ? Center(child: Text('No activity found'))
        : ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: _activityLogs.length,
            itemBuilder: (context, index) {
              final log = _activityLogs[index];
              return Card(
                margin: EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Icon(_getActivityIcon(log.action)),
                    backgroundColor: _getActionColor(log.action),
                  ),
                  title: Text(log.description),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_formatDateTime(log.timestamp)),
                      if (log.ipAddress != null) Text('IP: ${log.ipAddress}'),
                    ],
                  ),
                  trailing: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getActionColor(log.action),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      log.action.toUpperCase(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
  }

  Widget _buildRoleChip(UserRole role) {
    final color = role == UserRole.admin ? Colors.purple : Colors.blue;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        role.toString().split('.').last.toUpperCase(),
        style: TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }

  Widget _buildStatusChip(UserStatus status) {
    final color = status == UserStatus.active ? Colors.green : Colors.grey;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.toString().split('.').last.toUpperCase(),
        style: TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }

  Widget _buildPriorityChip(Priority priority) {
    Color color;
    switch (priority) {
      case Priority.low:
        color = Colors.green;
        break;
      case Priority.medium:
        color = Colors.orange;
        break;
      case Priority.high:
        color = Colors.red;
        break;
      case Priority.urgent:
        color = Colors.purple;
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        priority.toString().split('.').last.toUpperCase(),
        style: TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(color: color, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationSetting(String label, bool value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            value ? Icons.check_circle : Icons.cancel,
            color: value ? Colors.green : Colors.red,
            size: 16,
          ),
          SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }

  IconData _getActivityIcon(String action) {
    switch (action.toLowerCase()) {
      case 'login':
        return Icons.login;
      case 'logout':
        return Icons.logout;
      case 'request_created':
        return Icons.add_circle;
      case 'request_updated':
        return Icons.edit;
      case 'profile_updated':
        return Icons.person;
      case 'password_changed':
        return Icons.key;
      default:
        return Icons.info;
    }
  }

  Color _getActionColor(String action) {
    switch (action.toLowerCase()) {
      case 'login':
        return Colors.green;
      case 'logout':
        return Colors.grey;
      case 'request_created':
        return Colors.blue;
      case 'request_updated':
        return Colors.orange;
      case 'profile_updated':
        return Colors.indigo;
      case 'password_changed':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  void _editPermissions() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UserPermissionsScreen(
          user: widget.user,
          apiService: widget.apiService,
          onUpdated: widget.onUpdated,
        ),
      ),
    );
  }

  void _editNotificationSettings() {
    showDialog(
      context: context,
      builder: (context) => NotificationSettingsDialog(
        user: widget.user,
        apiService: widget.apiService,
        onUpdated: widget.onUpdated,
      ),
    );
  }

  void _resetPassword() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Reset Password'),
        content: Text('Send a password reset email to ${widget.user.email}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Send Reset Email'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Password reset email sent to ${widget.user.email}')),
      );
    }
  }

  void _sendNotification() {
    showDialog(
      context: context,
      builder: (context) => SendNotificationDialog(
        apiService: widget.apiService,
        preselectedUserIds: [widget.user.id],
        onSent: () {},
      ),
    );
  }

  void _toggleUserStatus() async {
    final newStatus = widget.user.status == UserStatus.active 
        ? UserStatus.inactive 
        : UserStatus.active;
    
    try {
      await widget.apiService.updateUserStatus(widget.user.id, newStatus);
      widget.onUpdated();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('User status updated successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating user status: $e')),
      );
    }
  }

  void _viewRequest(Request request) {
    // Navigate to request details
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Navigate to request details: ${request.typeName}')),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatDateTime(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

// User Permissions Screen
class UserPermissionsScreen extends StatefulWidget {
  final User user;
  final MockApiService apiService;
  final VoidCallback onUpdated;

  UserPermissionsScreen({
    required this.user,
    required this.apiService,
    required this.onUpdated,
  });

  @override
  _UserPermissionsScreenState createState() => _UserPermissionsScreenState();
}

class _UserPermissionsScreenState extends State<UserPermissionsScreen> {
  List<Permission> _allPermissions = [];
  Set<String> _userPermissions = {};
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _userPermissions.addAll(widget.user.permissions);
    _loadPermissions();
  }

  Future<void> _loadPermissions() async {
    setState(() => _loading = true);
    try {
      final permissions = await widget.apiService.getPermissions();
      setState(() {
        _allPermissions = permissions;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text('User Permissions')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Permissions: ${widget.user.name}'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _savePermissions,
            child: _saving
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text('SAVE', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        child: Text(widget.user.name.substring(0, 1).toUpperCase()),
                      ),
                      SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.user.name,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Role: ${widget.user.role.toString().split('.').last.toUpperCase()}',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Text(
                    widget.user.role == UserRole.admin
                        ? 'Admin users have elevated permissions. You can customize additional permissions below.'
                        : 'Regular users have basic permissions. Grant additional permissions as needed.',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 16),
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('Available Permissions', style: Theme.of(context).textTheme.titleMedium),
                      Spacer(),
                      Text('${_userPermissions.length} of ${_allPermissions.length} selected'),
                    ],
                  ),
                  SizedBox(height: 16),
                  ..._allPermissions.map((permission) => Card(
                    margin: EdgeInsets.only(bottom: 8),
                    child: CheckboxListTile(
                      title: Text(permission.name),
                      subtitle: Text(permission.description),
                      value: _userPermissions.contains(permission.id),
                      onChanged: (value) {
                        setState(() {
                          if (value == true) {
                            _userPermissions.add(permission.id);
                          } else {
                            _userPermissions.remove(permission.id);
                          }
                        });
                      },
                      secondary: Icon(_getPermissionIcon(permission.id)),
                    ),
                  )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getPermissionIcon(String permissionId) {
    switch (permissionId) {
      case 'manage_users':
        return Icons.people;
      case 'create_request_types':
        return Icons.category;
      case 'update_status':
        return Icons.update;
      case 'view_analytics':
        return Icons.analytics;
      case 'send_notifications':
        return Icons.notifications;
      case 'assign_requests':
        return Icons.assignment_ind;
      default:
        return Icons.security;
    }
  }

  Future<void> _savePermissions() async {
    setState(() => _saving = true);
    try {
      await widget.apiService.updateUserPermissions(
        widget.user.id,
        _userPermissions.toList(),
      );
      widget.onUpdated();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Permissions updated successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating permissions: $e')),
      );
    } finally {
      setState(() => _saving = false);
    }
  }
}

// Notification Settings Dialog
class NotificationSettingsDialog extends StatefulWidget {
  final User user;
  final MockApiService apiService;
  final VoidCallback onUpdated;

  NotificationSettingsDialog({
    required this.user,
    required this.apiService,
    required this.onUpdated,
  });

  @override
  _NotificationSettingsDialogState createState() => _NotificationSettingsDialogState();
}

class _NotificationSettingsDialogState extends State<NotificationSettingsDialog> {
  late NotificationSettings _settings;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _settings = widget.user.notificationSettings;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Notification Settings'),
      content: Container(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Configure notification preferences for ${widget.user.name}'),
            SizedBox(height: 16),
            SwitchListTile(
              title: Text('In-app notifications'),
              subtitle: Text('Show notifications within the app'),
              value: _settings.inAppNotifications,
              onChanged: (value) {
                setState(() {
                  _settings = NotificationSettings(
                    inAppNotifications: value,
                    emailNotifications: _settings.emailNotifications,
                    pushNotifications: _settings.pushNotifications,
                    notifyOnAssignment: _settings.notifyOnAssignment,
                    notifyOnStatusChange: _settings.notifyOnStatusChange,
                    notifyOnComment: _settings.notifyOnComment,
                    notifyOnMention: _settings.notifyOnMention,
                  );
                });
              },
            ),
            SwitchListTile(
              title: Text('Email notifications'),
              subtitle: Text('Send notifications via email'),
              value: _settings.emailNotifications,
              onChanged: (value) {
                setState(() {
                  _settings = NotificationSettings(
                    inAppNotifications: _settings.inAppNotifications,
                    emailNotifications: value,
                    pushNotifications: _settings.pushNotifications,
                    notifyOnAssignment: _settings.notifyOnAssignment,
                    notifyOnStatusChange: _settings.notifyOnStatusChange,
                    notifyOnComment: _settings.notifyOnComment,
                    notifyOnMention: _settings.notifyOnMention,
                  );
                });
              },
            ),
            SwitchListTile(
              title: Text('Push notifications'),
              subtitle: Text('Send push notifications to mobile devices'),
              value: _settings.pushNotifications,
              onChanged: (value) {
                setState(() {
                  _settings = NotificationSettings(
                    inAppNotifications: _settings.inAppNotifications,
                    emailNotifications: _settings.emailNotifications,
                    pushNotifications: value,
                    notifyOnAssignment: _settings.notifyOnAssignment,
                    notifyOnStatusChange: _settings.notifyOnStatusChange,
                    notifyOnComment: _settings.notifyOnComment,
                    notifyOnMention: _settings.notifyOnMention,
                  );
                });
              },
            ),
            Divider(),
            SwitchListTile(
              title: Text('Assignment notifications'),
              value: _settings.notifyOnAssignment,
              onChanged: (value) {
                setState(() {
                  _settings = NotificationSettings(
                    inAppNotifications: _settings.inAppNotifications,
                    emailNotifications: _settings.emailNotifications,
                    pushNotifications: _settings.pushNotifications,
                    notifyOnAssignment: value,
                    notifyOnStatusChange: _settings.notifyOnStatusChange,
                    notifyOnComment: _settings.notifyOnComment,
                    notifyOnMention: _settings.notifyOnMention,
                  );
                });
              },
            ),
            SwitchListTile(
              title: Text('Status change notifications'),
              value: _settings.notifyOnStatusChange,
              onChanged: (value) {
                setState(() {
                  _settings = NotificationSettings(
                    inAppNotifications: _settings.inAppNotifications,
                    emailNotifications: _settings.emailNotifications,
                    pushNotifications: _settings.pushNotifications,
                    notifyOnAssignment: _settings.notifyOnAssignment,
                    notifyOnStatusChange: value,
                    notifyOnComment: _settings.notifyOnComment,
                    notifyOnMention: _settings.notifyOnMention,
                  );
                });
              },
            ),
            SwitchListTile(
              title: Text('Comment notifications'),
              value: _settings.notifyOnComment,
              onChanged: (value) {
                setState(() {
                  _settings = NotificationSettings(
                    inAppNotifications: _settings.inAppNotifications,
                    emailNotifications: _settings.emailNotifications,
                    pushNotifications: _settings.pushNotifications,
                    notifyOnAssignment: _settings.notifyOnAssignment,
                    notifyOnStatusChange: _settings.notifyOnStatusChange,
                    notifyOnComment: value,
                    notifyOnMention: _settings.notifyOnMention,
                  );
                });
              },
            ),
            SwitchListTile(
              title: Text('Mention notifications'),
              value: _settings.notifyOnMention,
              onChanged: (value) {
                setState(() {
                  _settings = NotificationSettings(
                    inAppNotifications: _settings.inAppNotifications,
                    emailNotifications: _settings.emailNotifications,
                    pushNotifications: _settings.pushNotifications,
                    notifyOnAssignment: _settings.notifyOnAssignment,
                    notifyOnStatusChange: _settings.notifyOnStatusChange,
                    notifyOnComment: _settings.notifyOnComment,
                    notifyOnMention: value,
                  );
                });
              },        Expanded(child: _buildUsersTable()),
      ],
    );
  }

  Widget _buildSearchAndFilters() {
    return Card(
      margin: EdgeInsets.all(16),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search users...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      _searchQuery = value;
                      _filterUsers();
                    },
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<UserRole?>(
                    decoration: InputDecoration(
                      labelText: 'Role',
                      border: OutlineInputBorder(),
                    ),
                    value: _roleFilter,
                    items: [
                      DropdownMenuItem(value: null, child: Text('All Roles')),
                      ...UserRole.values.map((role) => DropdownMenuItem(
                        value: role,
                        child: Text(role.toString().split('.').last.toUpperCase()),
                      )),
                    ],
                    onChanged: (value) {
                      setState(() => _roleFilter = value);
                      _filterUsers();
                    },
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<UserStatus?>(
                    decoration: InputDecoration(
                      labelText: 'Status',
                      border: OutlineInputBorder(),
                    ),
                    value: _statusFilter,
                    items: [
                      DropdownMenuItem(value: null, child: Text('All Status')),
                      ...UserStatus.values.map((status) => DropdownMenuItem(
                        value: status,
                        child: Text(status.toString().split('.').last.toUpperCase()),
                      )),
                    ],
                    onChanged: (value) {
                      setState(() => _statusFilter = value);
                      _filterUsers();
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () => _showColumnSelector(),
                  icon: Icon(Icons.view_column),
                  label: Text('Columns'),
                ),
                SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: () => _showCreateUserDialog(),
                  icon: Icon(Icons.person_add),
                  label: Text('Add User'),
                ),
                SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: () => _exportUsers(),
                  icon: Icon(Icons.download),
                  label: Text('Export'),
                ),
                Spacer(),
                Text('${_filteredUsers.length} users'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBulkActions() {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16),
      color: Colors.blue.shade50,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            Text('${_selectedUsers.length} selected'),
            Spacer(),
            ElevatedButton.icon(
              onPressed: () => _bulkUpdateStatus(UserStatus.active),
              icon: Icon(Icons.check_circle),
              label: Text('Activate'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            ),
            SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: () => _bulkUpdateStatus(UserStatus.inactive),
              icon: Icon(Icons.pause_circle),
              label: Text('Deactivate'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            ),
            SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: _bulkDelete,
              icon: Icon(Icons.delete),
              label: Text('Delete'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            ),
            SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: _sendBulkNotification,
              icon: Icon(Icons.notifications),
              label: Text('Notify'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsersTable() {
    return Card(
      margin: EdgeInsets.all(16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          showCheckboxColumn: true,
          columns: _buildColumns(),
          rows: _filteredUsers.map((user) => DataRow(
            selected: _selectedUsers.contains(user.id),
            onSelectChanged: (selected) {
              setState(() {
                if (selected == true) {
                  _selectedUsers.add(user.id);
                } else {
                  _selectedUsers.remove(user.id);
                }
              });
            },
            cells: _buildCells(user),
          )).toList(),
        ),
      ),
    );
  }

  List<DataColumn> _buildColumns() {
    final allColumns = {
      'name': DataColumn(label: Text('Name')),
      'email': DataColumn(label: Text('Email')),
      'role': DataColumn(label: Text('Role')),
      'status': DataColumn(label: Text('Status')),
      'lastLogin': DataColumn(label: Text('Last Login')),
      'created': DataColumn(label: Text('Created')),
      'department': DataColumn(label: Text('Department')),
      'actions': DataColumn(label: Text('Actions')),
    };

    return _visibleColumns.map((col) => allColumns[col]!).toList()
      ..add(allColumns['actions']!);
  }

  List<DataCell> _buildCells(User user) {
    final allCells = {
      'name': DataCell(
        Row(
          children: [
            CircleAvatar(
              backgroundImage: user.profileImageUrl != null
                  ? NetworkImage(user.profileImageUrl!)
                  : null,
              child: user.profileImageUrl == null
                  ? Text(user.name.substring(0, 1).toUpperCase())
                  : null,
            ),
            SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(user.name, style: TextStyle(fontWeight: FontWeight.bold)),
                if (user.profileData['designation'] != null)
                  Text(
                    user.profileData['designation'].toString(),
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
              ],
            ),
          ],
        ),
      ),
      'email': DataCell(Text(user.email)),
      'role': DataCell(_buildRoleChip(user.role)),
      'status': DataCell(_buildStatusChip(user.status)),
      'lastLogin': DataCell(Text(
        user.lastLoginAt != null
            ? _formatDateTime(user.lastLoginAt!)
            : 'Never',
      )),
      'created': DataCell(Text(_formatDate(user.createdAt))),
      'department': DataCell(Text(user.profileData['department']?.toString() ?? '-')),
      'actions': DataCell(
        PopupMenuButton<String>(
          onSelected: (action) => _handleUserAction(action, user),
          itemBuilder: (context) => [
            PopupMenuItem(value: 'view', child: Text('View Details')),
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'permissions', child: Text('Permissions')),
            PopupMenuItem(value: 'notifications', child: Text('Notification Settings')),
            PopupMenuDivider(),
            PopupMenuItem(
              value: user.status == UserStatus.active ? 'deactivate' : 'activate',
              child: Text(user.status == UserStatus.active ? 'Deactivate' : 'Activate'),
            ),
            PopupMenuItem(value: 'reset_password', child: Text('Reset Password')),
            PopupMenuItem(value: 'login_as', child: Text('Login As User')),
            PopupMenuDivider(),
            PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
      ),
    };

    return _visibleColumns.map((col) => allCells[col]!).toList()
      ..add(allCells['actions']!);
  }

  Widget _buildRoleChip(UserRole role) {
    final color = role == UserRole.admin ? Colors.purple : Colors.blue;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        role.toString().split('.').last.toUpperCase(),
        style: TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }

  Widget _buildStatusChip(UserStatus status) {
    final color = status == UserStatus.active ? Colors.green : Colors.grey;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.toString().split('.').last.toUpperCase(),
        style: TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }

  void _showColumnSelector() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Select Columns'),
        content: StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              'name', 'email', 'role', 'status', 'lastLogin', 'created', 'department'
            ].map((column) => CheckboxListTile(
              title: Text(column.toUpperCase()),
              value: _visibleColumns.contains(column),
              onChanged: (value) {
                setState(() {
                  if (value == true) {
                    _visibleColumns.add(column);
                  } else {
                    _visibleColumns.remove(column);
                  }
                });
              },
            )).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {});
            },
            child: Text('Apply'),
          ),
        ],
      ),
    );
  }

  void _showCreateUserDialog() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UserFormScreen(
          apiService: widget.apiService,
          onSaved: _loadUsers,
        ),
      ),
    );
  }

  void _exportUsers() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Export Users'),
        content: Text('Choose export format:'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Exporting users to Excel...')),
              );
            },
            child: Text('Excel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Exporting users to PDF...')),
              );
            },
            child: Text('PDF'),
          ),
        ],
      ),
    );
  }

  void _handleUserAction(String action, User user) {
    switch (action) {
      case 'view':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => UserDetailsScreen(
              user: user,
              apiService: widget.apiService,
              onUpdated: _loadUsers,
            ),
          ),
        );
        break;
      case 'edit':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => UserFormScreen(
              apiService: widget.apiService,
              user: user,
              onSaved: _loadUsers,
            ),
          ),
        );
        break;
      case 'permissions':
        _showPermissionsDialog(user);
        break;
      case 'notifications':
        _showNotificationSettingsDialog(user);
        break;
      case 'activate':
      case 'deactivate':
        _updateUserStatus(
          user.id,
          action == 'activate' ? UserStatus.active : UserStatus.inactive,
        );
        break;
      case 'reset_password':
        _resetPassword(user);
        break;
      case 'login_as':
        _loginAsUser(user);
        break;
      case 'delete':
        _deleteUser(user.id);
        break;
    }
  }

  Future<void> _bulkUpdateStatus(UserStatus status) async {
    try {
      for (final userId in _selectedUsers) {
        await widget.apiService.updateUserStatus(userId, status);
      }
      setState(() => _selectedUsers.clear());
      _loadUsers();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Users updated successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating users: $e')),
      );
    }
  }

  Future<void> _bulkDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Users'),
        content: Text('Are you sure you want to delete ${_selectedUsers.length} users?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        for (final userId in _selectedUsers) {
          await widget.apiService.deleteUser(userId);
        }
        setState(() => _selectedUsers.clear());
        _loadUsers();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Users deleted successfully')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting users: $e')),
        );
      }
    }
  }

  void _sendBulkNotification() {
    showDialog(
      context: context,
      builder: (context) => SendNotificationDialog(
        apiService: widget.apiService,
        preselectedUserIds: _selectedUsers.toList(),
        onSent: () => setState(() => _selectedUsers.clear()),
      ),
    );
  }

  Future<void> _updateUserStatus(String userId, UserStatus status) async {
    try {
      await widget.apiService.updateUserStatus(userId, status);
      _loadUsers();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('User status updated successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating user status: $e')),
      );
    }
  }

  Future<void> _deleteUser(String userId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete User'),
        content: Text('Are you sure you want to delete this user? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await widget.apiService.deleteUser(userId);
        _loadUsers();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('User deleted successfully')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting user: $e')),
        );
      }
    }
  }

  void _showPermissionsDialog(User user) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UserPermissionsScreen(
          user: user,
          apiService: widget.apiService,
          onUpdated: _loadUsers,
        ),
      ),
    );
  }

  void _showNotificationSettingsDialog(User user) {
    showDialog(
      context: context,
      builder: (context) => NotificationSettingsDialog(
        user: user,
        apiService: widget.apiService,
        onUpdated: _loadUsers,
      ),
    );
  }

  void _resetPassword(User user) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Reset Password'),
        content: Text('Reset password for ${user.name}? A new temporary password will be generated.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Reset'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Password reset email sent to ${user.email}')),
      );
    }
  }

  void _loginAsUser(User user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Login As User'),
        content: Text('This will log you in as ${user.name}. Are you sure?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Logged in as ${user.name}')),
              );
            },
            child: Text('Login'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatDateTime(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

// User Form Screen
class UserFormScreen extends StatefulWidget {
  final MockApiService apiService;
  final User? user;
  final VoidCallback onSaved;

  UserFormScreen({
    required this.apiService,
    this.user,
    required this.onSaved,
  });

  @override
  _UserFormScreenState createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  UserRole _selectedRole = UserRole.user;
  UserStatus _selectedStatus = UserStatus.active;
  final Map<String, dynamic> _profileData = {};
  List<UserProfileField> _profileFields = [];
  bool _saving = false;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _loadProfileFields();
    if (widget.user != null) {
      _nameController.text = widget.user!.name;
      _emailController.text = widget.user!.email;
      _passwordController.text = widget.user!.password;
      _selectedRole = widget.user!.role;
      _selectedStatus = widget.user!.status;
      _profileData.addAll(widget.user!.profileData);
    } else {
      _passwordController.text = 'password123';
    }
  }

  Future<void> _loadProfileFields() async {
    try {
      final fields = await widget.apiService.getProfileFields();
      setState(() => _profileFields = fields);
    } catch (e) {
      // Handle error
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.user == null ? 'Create User' : 'Edit User'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _saveUser,
            child: _saving
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text('SAVE', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Basic Information', style: Theme.of(context).textTheme.titleLarge),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Full Name',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (value) =>
                          value?.isEmpty == true ? 'Name is required' : null,
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.email),
                      ),
                      validator: (value) {
                        if (value?.isEmpty == true) return 'Email is required';
                        if (!value!.contains('@')) return 'Enter valid email';
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.lock),
                        suffixIcon: IconButton(
                          icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
                          onPressed: () {
                            setState(() => _obscurePassword = !_obscurePassword);
                          },
                        ),
                      ),
                      obscureText: _obscurePassword,
                      validator: (value) {
                        if (value?.isEmpty == true) return 'Password is required';
                        if (value!.length < 6) return 'Password must be at least 6 characters';
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<UserRole>(
                            value: _selectedRole,
                            decoration: InputDecoration(
                              labelText: 'Role',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.admin_panel_settings),
                            ),
                            items: UserRole.values.map((role) => DropdownMenuItem(
                              value: role,
                              child: Text(role.toString().split('.').last.toUpperCase()),
                            )).toList(),
                            onChanged: (value) => setState(() => _selectedRole = value!),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: DropdownButtonFormField<UserStatus>(
                            value: _selectedStatus,
                            decoration: InputDecoration(
                              labelText: 'Status',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.toggle_on),
                            ),
                            items: UserStatus.values.map((status) => DropdownMenuItem(
                              value: status,
                              child: Text(status.toString().split('.').last.toUpperCase()),
                            )).toList(),
                            onChanged: (value) => setState(() => _selectedStatus = value!),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (_profileFields.isNotEmpty) ...[
              SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Profile Information', style: Theme.of(context).textTheme.titleLarge),
                      SizedBox(height: 16),
                      ..._profileFields.map((field) => Padding(
                        padding: EdgeInsets.only(bottom: 16),
                        child: _buildProfileField(field),
                      )).toList(),
                    ],
                  ),
                ),
              ),
            ],
            SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Cancel'),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saving ? null : _saveUser,
                    child: _saving
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              SizedBox(width: 8),
                              Text('Saving...'),
                            ],
                          )
                        : Text(widget.user == null ? 'Create User' : 'Update User'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileField(UserProfileField field) {
    switch (field.type) {
      case 'text':
        return TextFormField(
          decoration: InputDecoration(
            labelText: field.name + (field.required ? ' *' : ''),
            border: OutlineInputBorder(),
          ),
          initialValue: _profileData[field.id]?.toString() ?? '',
          validator: field.required
              ? (value) => value?.isEmpty == true ? '${field.name} is required' : null
              : null,
          onChanged: (value) => _profileData[field.id] = value,
        );
      case 'dropdown':
        return DropdownButtonFormField<String>(
          decoration: InputDecoration(
            labelText: field.name + (field.required ? ' *' : ''),
            border: OutlineInputBorder(),
          ),
          value: _profileData[field.id],
          items: field.options.map((option) => DropdownMenuItem(
            value: option,
            child: Text(option),
          )).toList(),
          validator: field.required
              ? (value) => value == null ? 'Please select ${field.name}' : null
              : null,
          onChanged: (value) => setState(() => _profileData[field.id] = value),
        );
      case 'date':
        return TextFormField(
          decoration: InputDecoration(
            labelText: field.name + (field.required ? ' *' : ''),
            border: OutlineInputBorder(),
            suffixIcon: Icon(Icons.calendar_today),
          ),
          readOnly: true,
          controller: TextEditingController(
            text: _profileData[field.id] != null
                ? _formatDate(_profileData[field.id])
                : '',
          ),
          validator: field.required
              ? (value) => value?.isEmpty == true ? 'Please select ${field.name}' : null
              : null,
          onTap: () => _selectDate(field),
        );
      default:
        return SizedBox.shrink();
    }
  }

  Future<void> _selectDate(UserProfileField field) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _profileData[field.id] = picked;
      });
    }
  }

  Future<void> _saveUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final user = User(
        id: widget.user?.id ?? '',
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        role: _selectedRole,
        status: _selectedStatus,
        createdAt: widget.user?.createdAt ?? DateTime.now(),
        profileData: _profileData,
      );

      if (widget.user == null) {
        await widget.apiService.createUser(user);
      } else {
        await widget.apiService.updateUser(user);
      }

      widget.onSaved();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('User saved successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving user: $e')),
      );
    } finally {
      setState(() => _saving = false);
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'enhanced_mock_api.dart';

// Main User Management Tab
class UserManagementTab extends StatefulWidget {
  final MockApiService apiService;

  UserManagementTab({required this.apiService});

  @override
  _UserManagementTabState createState() => _UserManagementTabState();
}

class _UserManagementTabState extends State<UserManagementTab>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('User Management'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: [
            Tab(icon: Icon(Icons.people), text: 'Users'),
            Tab(icon: Icon(Icons.person_add), text: 'Profile Fields'),
            Tab(icon: Icon(Icons.history), text: 'Activity Logs'),
            Tab(icon: Icon(Icons.notifications), text: 'Notifications'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          UsersListTab(apiService: widget.apiService),
          ProfileFieldsTab(apiService: widget.apiService),
          ActivityLogsTab(apiService: widget.apiService),
          NotificationsTab(apiService: widget.apiService),
        ],
      ),
    );
  }
}

// Users List Tab with Enhanced Features
class UsersListTab extends StatefulWidget {
  final MockApiService apiService;

  UsersListTab({required this.apiService});

  @override
  _UsersListTabState createState() => _UsersListTabState();
}

class _UsersListTabState extends State<UsersListTab> {
  List<User> _users = [];
  List<User> _filteredUsers = [];
  bool _loading = true;
  String _searchQuery = '';
  UserRole? _roleFilter;
  UserStatus? _statusFilter;
  Set<String> _selectedUsers = {};
  List<String> _visibleColumns = [
    'name', 'email', 'role', 'status', 'lastLogin'
  ];

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _loading = true);
    try {
      final users = await widget.apiService.getUsers();
      setState(() {
        _users = users;
        _filteredUsers = users;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading users: $e')),
      );
    }
  }

  void _filterUsers() {
    setState(() {
      _filteredUsers = _users.where((user) {
        final matchesSearch = user.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                             user.email.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchesRole = _roleFilter == null || user.role == _roleFilter;
        final matchesStatus = _statusFilter == null || user.status == _statusFilter;
        
        return matchesSearch && matchesRole && matchesStatus;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        _buildSearchAndFilters(),
        if (_selectedUsers.isNotEmpty) _buildBulkActions(),
        Expande