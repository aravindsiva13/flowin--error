import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:typed_data';
import 'mock_api.dart';
import 'user_management_module.dart';

class AdminDashboard extends StatefulWidget {
  @override
  _AdminDashboardState createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final MockApiService _apiService = MockApiService();
  DashboardStats? _dashboardStats;
  List<AppNotification> _notifications = [];
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    _loadDashboardData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadDashboardData() async {
    try {
      final stats = await _apiService.getDashboardStats();
      final notifications = await _apiService.getUserNotifications('1'); // Admin user
      final unreadCount = await _apiService.getUnreadNotificationCount('1');
      setState(() {
        _dashboardStats = stats;
        _notifications = notifications;
        _unreadCount = unreadCount;
      });
    } catch (e) {
      // Handle error
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Admin Dashboard'),
        actions: [
          // Export menu
          PopupMenuButton<String>(
            icon: Icon(Icons.file_download),
            onSelected: (value) {
              if (value == 'excel') {
                _exportToExcel();
              } else if (value == 'pdf') {
                _exportToPDF();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'excel',
                child: Row(
                  children: [
                    Icon(Icons.table_chart),
                    SizedBox(width: 8),
                    Text('Export to Excel'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'pdf',
                child: Row(
                  children: [
                    Icon(Icons.picture_as_pdf),
                    SizedBox(width: 8),
                    Text('Export to PDF'),
                  ],
                ),
              ),
            ],
          ),
          
          // Notifications
          Stack(
            children: [
              IconButton(
                icon: Icon(Icons.notifications),
                onPressed: () => _showNotifications(),
              ),
              if (_unreadCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    constraints: BoxConstraints(minWidth: 14, minHeight: 14),
                    child: Text(
                      '$_unreadCount',
                      style: TextStyle(color: Colors.white, fontSize: 8),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          
          // Admin menu
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'profile') {
                _showProfile();
              } else if (value == 'settings') {
                _showSettings();
              } else if (value == 'logout') {
                _logout();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person),
                    SizedBox(width: 8),
                    Text('Profile'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings),
                    SizedBox(width: 8),
                    Text('Settings'),
                  ],
                ),
              ),
              PopupMenuDivider(),
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: 8),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: [
            Tab(icon: Icon(Icons.dashboard), text: 'Dashboard'),
            Tab(icon: Icon(Icons.category), text: 'Request Types'),
            Tab(icon: Icon(Icons.list_alt), text: 'All Requests'),
            Tab(icon: Icon(Icons.template_preview), text: 'Templates'),
            Tab(icon: Icon(Icons.people), text: 'Users'),
            Tab(icon: Icon(Icons.analytics), text: 'Analytics'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          DashboardOverviewTab(
            apiService: _apiService, 
            dashboardStats: _dashboardStats,
            onRefresh: _loadDashboardData,
          ),
          RequestTypesTab(apiService: _apiService),
          AllRequestsTab(apiService: _apiService),
          TemplatesManagementTab(apiService: _apiService),
          UserManagementTab(apiService: _apiService),
          AdvancedAnalyticsTab(apiService: _apiService, dashboardStats: _dashboardStats),
        ],
      ),
    );
  }

  void _showNotifications() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => AdminNotificationsBottomSheet(
        notifications: _notifications,
        apiService: _apiService,
        onNotificationRead: _loadDashboardData,
      ),
    );
  }

  void _showProfile() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Profile screen would open here')),
    );
  }

  void _showSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AdminSettingsScreen(apiService: _apiService)),
    );
  }

  void _logout() {
    Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
  }

  Future<void> _exportToExcel() async {
    try {
      final url = await _apiService.exportRequestsToExcel();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Excel export completed: $url')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $e')),
      );
    }
  }

  Future<void> _exportToPDF() async {
    try {
      final url = await _apiService.exportRequestsToPDF();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('PDF export completed: $url')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $e')),
      );
    }
  }
}

// Enhanced Dashboard Overview Tab
class DashboardOverviewTab extends StatefulWidget {
  final MockApiService apiService;
  final DashboardStats? dashboardStats;
  final VoidCallback onRefresh;

  DashboardOverviewTab({
    required this.apiService,
    this.dashboardStats,
    required this.onRefresh,
  });

  @override
  _DashboardOverviewTabState createState() => _DashboardOverviewTabState();
}

class _DashboardOverviewTabState extends State<DashboardOverviewTab> {
  List<Request> _recentRequests = [];
  List<Request> _overdueRequests = [];
  List<Request> _urgentRequests = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _loading = true);
    try {
      final allRequests = await widget.apiService.getRequests();
      final overdueRequests = await widget.apiService.getOverdueRequests();
      
      setState(() {
        _recentRequests = allRequests.take(10).toList();
        _overdueRequests = overdueRequests;
        _urgentRequests = allRequests.where((r) => r.priority == Priority.urgent).take(5).toList();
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

    return RefreshIndicator(
      onRefresh: () async {
        await _loadDashboardData();
        widget.onRefresh();
      },
      child: ListView(
        padding: EdgeInsets.all(16),
        children: [
          // Overview Cards
          if (widget.dashboardStats != null) ...[
            Text(
              'Overview',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            
            // Primary Stats Row
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Total Requests',
                    widget.dashboardStats!.totalRequests.toString(),
                    Icons.list_alt,
                    Colors.blue,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    'Pending',
                    widget.dashboardStats!.pendingRequests.toString(),
                    Icons.pending,
                    Colors.orange,
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 16),
            
            // Secondary Stats Row
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'In Progress',
                    widget.dashboardStats!.inProgressRequests.toString(),
                    Icons.hourglass_empty,
                    Colors.purple,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    'Completed',
                    widget.dashboardStats!.completedRequests.toString(),
                    Icons.check_circle,
                    Colors.green,
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 16),
            
            // Alert Stats Row
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Overdue',
                    widget.dashboardStats!.overdueRequests.toString(),
                    Icons.warning,
                    Colors.red,
                    isAlert: true,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    'Urgent Priority',
                    _urgentRequests.length.toString(),
                    Icons.priority_high,
                    Colors.deepOrange,
                    isAlert: true,
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 32),
          ],
          
          // Quick Actions
          _buildQuickActionsSection(),
          
          SizedBox(height: 32),
          
          // Charts Section
          if (widget.dashboardStats != null) ...[
            Text(
              'Analytics Overview',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            
            // Request Distribution Charts
            Row(
              children: [
                Expanded(child: _buildCategoryChart()),
                SizedBox(width: 16),
                Expanded(child: _buildPriorityChart()),
              ],
            ),
            
            SizedBox(height: 16),
            
            // Request Trends Chart
            _buildTrendsChart(),
            
            SizedBox(height: 32),
          ],
          
          // Recent Activity
          _buildRecentActivitySection(),
          
          SizedBox(height: 32),
          
          // Overdue Requests Alert
          if (_overdueRequests.isNotEmpty) ...[
            _buildOverdueRequestsSection(),
            SizedBox(height: 32),
          ],
          
          // Top Performers
          if (widget.dashboardStats != null && widget.dashboardStats!.topPerformers.isNotEmpty) ...[
            _buildTopPerformersSection(),
          ],
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color, {
    bool isAlert = false,
  }) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isAlert ? color.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isAlert ? color.withOpacity(0.3) : Colors.grey.shade200,
          width: isAlert ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 32),
              if (isAlert)
                Icon(Icons.trending_up, color: color, size: 20),
            ],
          ),
          SizedBox(height: 16),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsSection() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildQuickActionButton(
                  'New Request Type',
                  Icons.add_circle,
                  Colors.blue,
                  () => _createNewRequestType(),
                ),
                _buildQuickActionButton(
                  'Bulk Assign',
                  Icons.assignment_ind,
                  Colors.green,
                  () => _showBulkAssignDialog(),
                ),
                _buildQuickActionButton(
                  'Export Reports',
                  Icons.file_download,
                  Colors.purple,
                  () => _showExportDialog(),
                ),
                _buildQuickActionButton(
                  'Send Notification',
                  Icons.notification_add,
                  Colors.orange,
                  () => _sendBroadcastNotification(),
                ),
                _buildQuickActionButton(
                  'System Settings',
                  Icons.settings,
                  Colors.grey,
                  () => _openSystemSettings(),
                ),
                _buildQuickActionButton(
                  'View Analytics',
                  Icons.analytics,
                  Colors.indigo,
                  () => _tabController.animateTo(5),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label, style: TextStyle(fontSize: 12)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withOpacity(0.1),
        foregroundColor: color,
        elevation: 0,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: color.withOpacity(0.3)),
        ),
      ),
    );
  }

  Widget _buildCategoryChart() {
    if (widget.dashboardStats == null) return SizedBox();
    
    final categories = widget.dashboardStats!.requestsByCategory;
    final total = categories.values.fold(0, (sum, count) => sum + count);
    
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'By Category',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            ...categories.entries.map((entry) {
              final percentage = total > 0 ? (entry.value / total * 100) : 0;
              return Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(entry.key),
                        Text('${entry.value} (${percentage.toStringAsFixed(1)}%)'),
                      ],
                    ),
                    SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: percentage / 100,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation(_getCategoryColor(entry.key)),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityChart() {
    if (widget.dashboardStats == null) return SizedBox();
    
    final priorities = widget.dashboardStats!.requestsByPriority;
    final total = priorities.values.fold(0, (sum, count) => sum + count);
    
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'By Priority',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            ...priorities.entries.map((entry) {
              final percentage = total > 0 ? (entry.value / total * 100) : 0;
              return Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.flag,
                              size: 16,
                              color: _getPriorityColor(entry.key),
                            ),
                            SizedBox(width: 4),
                            Text(entry.key.toUpperCase()),
                          ],
                        ),
                        Text('${entry.value} (${percentage.toStringAsFixed(1)}%)'),
                      ],
                    ),
                    SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: percentage / 100,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation(_getPriorityColor(entry.key)),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendsChart() {
    if (widget.dashboardStats == null) return SizedBox();
    
    final trends = widget.dashboardStats!.requestTrends;
    final maxRequests = trends.isNotEmpty 
        ? trends.map((t) => t['requests'] as int).reduce((a, b) => a > b ? a : b)
        : 1;
    
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Request Trends (Last 7 Days)',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            Container(
              height: 200,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: trends.map((trend) {
                  final requests = trend['requests'] as int;
                  final height = maxRequests > 0 ? (requests / maxRequests * 150) : 0.0;
                  
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        requests.toString(),
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 4),
                      Container(
                        width: 30,
                        height: height,
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        trend['date'] as String,
                        style: TextStyle(fontSize: 10),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivitySection() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Requests',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () => _tabController.animateTo(2),
                  child: Text('View All'),
                ),
              ],
            ),
            SizedBox(height: 16),
            if (_recentRequests.isEmpty)
              Center(
                child: Text(
                  'No recent requests',
                  style: TextStyle(color: Colors.grey),
                ),
              )
            else
              ..._recentRequests.take(5).map((request) => ListTile(
                leading: CircleAvatar(
                  backgroundColor: _getPriorityColor(request.priority.toString().split('.').last),
                  child: Icon(
                    Icons.description,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                title: Text(request.typeName),
                subtitle: Text('${request.category} • ${_formatTimeAgo(request.submittedAt)}'),
                trailing: _buildStatusChip(request.status),
                onTap: () => _viewRequestDetails(request),
              )).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildOverdueRequestsSection() {
    return Card(
      color: Colors.red.shade50,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning, color: Colors.red),
                SizedBox(width: 8),
                Text(
                  'Overdue Requests (${_overdueRequests.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            ..._overdueRequests.take(3).map((request) => ListTile(
              leading: Icon(Icons.schedule, color: Colors.red),
              title: Text(request.typeName),
              subtitle: Text('Due: ${_formatDate(request.dueDate!)} • ${request.category}'),
              trailing: _buildStatusChip(request.status),
              onTap: () => _viewRequestDetails(request),
            )).toList(),
            if (_overdueRequests.length > 3)
              Center(
                child: TextButton(
                  onPressed: () => _showAllOverdueRequests(),
                  child: Text('View all ${_overdueRequests.length} overdue requests'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopPerformersSection() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Top Performers',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            ...widget.dashboardStats!.topPerformers.take(5).asMap().entries.map((entry) {
              final index = entry.key;
              final performer = entry.value;
              final isTop3 = index < 3;
              
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: isTop3 ? Colors.gold : Colors.grey.shade300,
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: isTop3 ? Colors.white : Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(performer['name'] as String),
                subtitle: Text('Completed requests'),
                trailing: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${performer['completed']}',
                    style: TextStyle(
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    if (status.toLowerCase().contains('pending')) {
      color = Colors.orange;
    } else if (status.toLowerCase().contains('approved') || 
               status.toLowerCase().contains('completed') || 
               status.toLowerCase().contains('delivered')) {
      color = Colors.green;
    } else if (status.toLowerCase().contains('rejected')) {
      color = Colors.red;
    } else {
      color = Colors.blue;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'it':
        return Colors.blue;
      case 'hr':
        return Colors.green;
      case 'finance':
        return Colors.orange;
      case 'operations':
        return Colors.purple;
      case 'maintenance':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'low':
        return Colors.green;
      case 'medium':
        return Colors.orange;
      case 'high':
        return Colors.red;
      case 'urgent':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  String _formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return _formatDate(dateTime);
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  // Action handlers
  void _createNewRequestType() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RequestTypeFormScreen(
          apiService: widget.apiService,
          onSaved: widget.onRefresh,
        ),
      ),
    );
  }

  void _showBulkAssignDialog() {
    showDialog(
      context: context,
      builder: (context) => BulkAssignDialog(apiService: widget.apiService),
    );
  }

  void _showExportDialog() {
    showDialog(
      context: context,
      builder: (context) => ExportDialog(apiService: widget.apiService),
    );
  }

  void _sendBroadcastNotification() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SendNotificationDialog(
          apiService: widget.apiService,
          onSent: widget.onRefresh,
        ),
      ),
    );
  }

  void _openSystemSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdminSettingsScreen(apiService: widget.apiService),
      ),
    );
  }

  void _viewRequestDetails(Request request) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdminRequestDetailsScreen(
          request: request,
          apiService: widget.apiService,
          onStatusUpdated: widget.onRefresh,
        ),
      ),
    );
  }

  void _showAllOverdueRequests() {
    // Navigate to All Requests tab with overdue filter
    _tabController.animateTo(2);
  }

  // Initialize tab controller reference
  late TabController _tabController;
}



// Enhanced Request Types Tab with Advanced Features
class RequestTypesTab extends StatefulWidget {
  final MockApiService apiService;

  RequestTypesTab({required this.apiService});

  @override
  _RequestTypesTabState createState() => _RequestTypesTabState();
}

class _RequestTypesTabState extends State<RequestTypesTab> {
  List<RequestType> _requestTypes = [];
  List<String> _categories = [];
  bool _loading = true;
  String _searchQuery = '';
  String? _categoryFilter;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final types = await widget.apiService.getRequestTypes();
      final categories = await widget.apiService.getCategories();
      setState(() {
        _requestTypes = types;
        _categories = categories;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading request types: $e')),
      );
    }
  }

  List<RequestType> get _filteredRequestTypes {
    return _requestTypes.where((type) {
      final matchesSearch = type.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                           type.description.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _categoryFilter == null || type.category == _categoryFilter;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        // Search and Filter Bar
        Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search request types...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: DropdownButtonFormField<String?>(
                  decoration: InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  value: _categoryFilter,
                  items: [
                    DropdownMenuItem(value: null, child: Text('All Categories')),
                    ..._categories.map((category) => DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    )),
                  ],
                  onChanged: (value) => setState(() => _categoryFilter = value),
                ),
              ),
              SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: _createNewRequestType,
                icon: Icon(Icons.add),
                label: Text('New Type'),
              ),
            ],
          ),
        ),

        // Request Types List
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadData,
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filteredRequestTypes.length,
              itemBuilder: (context, index) {
                final type = _filteredRequestTypes[index];
                return Card(
                  margin: EdgeInsets.only(bottom: 16),
                  child: ExpansionTile(
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: _getCategoryColor(type.category).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        _getCategoryIcon(type.category),
                        color: _getCategoryColor(type.category),
                      ),
                    ),
                    title: Text(
                      type.name,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(type.description),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Chip(
                              label: Text(type.category, style: TextStyle(fontSize: 12)),
                              backgroundColor: _getCategoryColor(type.category).withOpacity(0.1),
                            ),
                            SizedBox(width: 8),
                            if (type.autoAssignment)
                              Chip(
                                label: Text('Auto-assigned', style: TextStyle(fontSize: 12)),
                                backgroundColor: Colors.green.shade100,
                              ),
                          ],
                        ),
                      ],
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          _editRequestType(type);
                        } else if (value == 'duplicate') {
                          _duplicateRequestType(type);
                        } else if (value == 'delete') {
                          _deleteRequestType(type.id);
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit, size: 16),
                              SizedBox(width: 8),
                              Text('Edit'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'duplicate',
                          child: Row(
                            children: [
                              Icon(Icons.copy, size: 16),
                              SizedBox(width: 8),
                              Text('Duplicate'),
                            ],
                          ),
                        ),
                        PopupMenuDivider(),
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete, size: 16, color: Colors.red),
                              SizedBox(width: 8),
                              Text('Delete', style: TextStyle(color: Colors.red)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    children: [
                      Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Fields
                            Text(
                              'Fields (${type.fields.length})',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 8),
                            ...type.fields.map((field) => Padding(
                              padding: EdgeInsets.only(bottom: 4),
                              child: Row(
                                children: [
                                  Icon(_getFieldTypeIcon(field.type), size: 16),
                                  SizedBox(width: 8),
                                  Text(field.name),
                                  if (field.required)
                                    Text(' *', style: TextStyle(color: Colors.red)),
                                  Spacer(),
                                  Text(
                                    field.type.toString().split('.').last.toUpperCase(),
                                    style: TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                ],
                              ),
                            )),
                            
                            SizedBox(height: 16),
                            
                            // Status Workflow
                            Text(
                              'Status Workflow (${type.statusWorkflow.length} steps)',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: type.statusWorkflow.asMap().entries.map((entry) {
                                final index = entry.key;
                                final status = entry.value;
                                return Chip(
                                  avatar: CircleAvatar(
                                    radius: 10,
                                    backgroundColor: Color(int.parse('FF${status.color}', radix: 16)),
                                    child: Text(
                                      '${index + 1}',
                                      style: TextStyle(fontSize: 10, color: Colors.white),
                                    ),
                                  ),
                                  label: Text(status.name, style: TextStyle(fontSize: 12)),
                                );
                              }).toList(),
                            ),
                            
                            if (type.assignedAdminId != null) ...[
                              SizedBox(height: 16),
                              Row(
                                children: [
                                  Icon(Icons.person, size: 16),
                                  SizedBox(width: 8),
                                  Text('Auto-assigned to admin'),
                                ],
                              ),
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
        ),
      ],
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'it':
        return Colors.blue;
      case 'hr':
        return Colors.green;
      case 'finance':
        return Colors.orange;
      case 'operations':
        return Colors.purple;
      case 'maintenance':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'it':
        return Icons.computer;
      case 'hr':
        return Icons.people;
      case 'finance':
        return Icons.attach_money;
      case 'operations':
        return Icons.business;
      case 'maintenance':
        return Icons.build;
      default:
        return Icons.category;
    }
  }

  IconData _getFieldTypeIcon(FieldType type) {
    switch (type) {
      case FieldType.text:
        return Icons.text_fields;
      case FieldType.number:
        return Icons.numbers;
      case FieldType.dropdown:
        return Icons.arrow_drop_down;
      case FieldType.date:
        return Icons.calendar_today;
    }
  }

  void _createNewRequestType() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RequestTypeFormScreen(
          apiService: widget.apiService,
          onSaved: _loadData,
        ),
      ),
    );
  }

  void _editRequestType(RequestType type) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RequestTypeFormScreen(
          apiService: widget.apiService,
          requestType: type,
          onSaved: _loadData,
        ),
      ),
    );
  }

  void _duplicateRequestType(RequestType type) {
    final duplicatedType = RequestType(
      id: '',
      name: '${type.name} (Copy)',
      description: type.description,
      category: type.category,
      fields: type.fields,
      statusWorkflow: type.statusWorkflow,
      assignedAdminId: type.assignedAdminId,
      autoAssignment: type.autoAssignment,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RequestTypeFormScreen(
          apiService: widget.apiService,
          requestType: duplicatedType,
          onSaved: _loadData,
        ),
      ),
    );
  }

  Future<void> _deleteRequestType(String typeId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Request Type'),
        content: Text('Are you sure you want to delete this request type? All associated requests will also be removed.'),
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
        await widget.apiService.deleteRequestType(typeId);
        _loadData();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Request type deleted successfully')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting request type: $e')),
        );
      }
    }
  }
}

// Enhanced All Requests Tab with Advanced Filtering and Management
class AllRequestsTab extends StatefulWidget {
  final MockApiService apiService;

  AllRequestsTab({required this.apiService});

  @override
  _AllRequestsTabState createState() => _AllRequestsTabState();
}

class _AllRequestsTabState extends State<AllRequestsTab> {
  List<Request> _requests = [];
  List<Request> _filteredRequests = [];
  List<RequestType> _requestTypes = [];
  List<User> _adminUsers = [];
  bool _loading = true;
  
  // Filter properties
  String _searchQuery = '';
  String? _statusFilter;
  String? _categoryFilter;
  Priority? _priorityFilter;
  String? _assignedAdminFilter;
  DateTimeRange? _dateRange;
  List<String> _selectedTags = [];
  
  // Selection and bulk actions
  Set<String> _selectedRequests = {};
  bool _isSelectionMode = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final requests = await widget.apiService.getRequests();
      final types = await widget.apiService.getRequestTypes();
      final adminUsers = await widget.apiService.getAdminUsers();
      
      setState(() {
        _requests = requests;
        _requestTypes = types;
        _adminUsers = adminUsers;
        _applyFilters();
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading requests: $e')),
      );
    }
  }

  void _applyFilters() {
    _filteredRequests = _requests.where((r) {
      // Search filter
      bool searchMatch = _searchQuery.isEmpty || 
          r.typeName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          r.status.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          r.category.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          r.tags.any((tag) => tag.toLowerCase().contains(_searchQuery.toLowerCase()));
      
      // Status filter
      bool statusMatch = _statusFilter == null || r.status == _statusFilter;
      
      // Category filter
      bool categoryMatch = _categoryFilter == null || r.category == _categoryFilter;
      
      // Priority filter
      bool priorityMatch = _priorityFilter == null || r.priority == _priorityFilter;
      
      // Assigned admin filter
      bool adminMatch = _assignedAdminFilter == null || r.assignedAdminId == _assignedAdminFilter;
      
      // Date range filter
      bool dateMatch = _dateRange == null || 
          (r.submittedAt.isAfter(_dateRange!.start) && 
           r.submittedAt.isBefore(_dateRange!.end.add(Duration(days: 1))));
      
      // Tags filter
      bool tagsMatch = _selectedTags.isEmpty || 
          _selectedTags.any((tag) => r.tags.contains(tag));
      
      return searchMatch && statusMatch && categoryMatch && priorityMatch && 
             adminMatch && dateMatch && tagsMatch;
    }).toList();
    
    // Sort by submission date (newest first)
    _filteredRequests.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Center(child: CircularProgressIndicator());
    }

    final uniqueStatuses = _requests.map((r) => r.status).toSet().toList();
    final uniqueCategories = _requests.map((r) => r.category).toSet().toList();

    return Column(
      children: [
        // Advanced Filter Panel
        Card(
          margin: EdgeInsets.all(16),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                // Search and quick actions row
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Search requests...',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value;
                            _applyFilters();
                          });
                        },
                      ),
                    ),
                    SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed: _toggleSelectionMode,
                      icon: Icon(_isSelectionMode ? Icons.close : Icons.checklist),
                      label: Text(_isSelectionMode ? 'Cancel' : 'Select'),
                    ),
                    SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: _showBulkActionsDialog,
                      icon: Icon(Icons.more_vert),
                      label: Text('Actions'),
                    ),
                  ],
                ),
                
                SizedBox(height: 16),
                
                // Filter row 1
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        decoration: InputDecoration(
                          labelText: 'Status',
                          border: OutlineInputBorder(),
                        ),
                        value: _statusFilter,
                        items: [
                          DropdownMenuItem(value: null, child: Text('All Statuses')),
                          ...uniqueStatuses.map((status) => DropdownMenuItem(
                            value: status,
                            child: Text(status),
                          )),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _statusFilter = value;
                            _applyFilters();
                          });
                        },
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        decoration: InputDecoration(
                          labelText: 'Category',
                          border: OutlineInputBorder(),
                        ),
                        value: _categoryFilter,
                        items: [
                          DropdownMenuItem(value: null, child: Text('All Categories')),
                          ...uniqueCategories.map((category) => DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          )),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _categoryFilter = value;
                            _applyFilters();
                          });
                        },
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<Priority?>(
                        decoration: InputDecoration(
                          labelText: 'Priority',
                          border: OutlineInputBorder(),
                        ),
                        value: _priorityFilter,
                        items: [
                          DropdownMenuItem(value: null, child: Text('All Priorities')),
                          ...Priority.values.map((priority) => DropdownMenuItem(
                            value: priority,
                            child: Row(
                              children: [
                                Icon(Icons.flag, color: _getPriorityColor(priority), size: 16),
                                SizedBox(width: 8),
                                Text(priority.toString().split('.').last.toUpperCase()),
                              ],
                            ),
                          )),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _priorityFilter = value;
                            _applyFilters();
                          });
                        },
                      ),
                    ),
                  ],
                ),
                
                SizedBox(height: 16),
                
                // Filter row 2
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        decoration: InputDecoration(
                          labelText: 'Assigned Admin',
                          border: OutlineInputBorder(),
                        ),
                        value: _assignedAdminFilter,
                        items: [
                          DropdownMenuItem(value: null, child: Text('All Admins')),
                          ..._adminUsers.map((admin) => DropdownMenuItem(
                            value: admin.id,
                            child: Text(admin.name),
                          )),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _assignedAdminFilter = value;
                            _applyFilters();
                          });
                        },
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        decoration: InputDecoration(
                          labelText: 'Date Range',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.date_range),
                        ),
                        readOnly: true,
                        controller: TextEditingController(
                          text: _dateRange != null 
                              ? '${_formatDate(_dateRange!.start)} - ${_formatDate(_dateRange!.end)}'
                              : '',
                        ),
                        onTap: _selectDateRange,
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _showTagsFilter,
                        icon: Icon(Icons.local_offer),
                        label: Text(_selectedTags.isEmpty 
                            ? 'Filter by Tags' 
                            : 'Tags (${_selectedTags.length})'),
                      ),
                    ),
                  ],
                ),
                
                SizedBox(height: 16),
                
                // Filter actions
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: _clearFilters,
                      icon: Icon(Icons.clear),
                      label: Text('Clear Filters'),
                    ),
                    Spacer(),
                    Text('${_filteredRequests.length} of ${_requests.length} requests'),
                    SizedBox(width: 16),
                    IconButton(
                      onPressed: _loadData,
                      icon: Icon(Icons.refresh),
                      tooltip: 'Refresh',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Bulk actions bar
        if (_selectedRequests.isNotEmpty)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.blue.shade50,
            child: Row(
              children: [
                Text('${_selectedRequests.length} selected'),
                Spacer(),
                TextButton.icon(
                  onPressed: _bulkAssign,
                  icon: Icon(Icons.assignment_ind),
                  label: Text('Assign'),
                ),
                TextButton.icon(
                  onPressed: _bulkUpdateStatus,
                  icon: Icon(Icons.update),
                  label: Text('Update Status'),
                ),
                TextButton.icon(
                  onPressed: _bulkUpdatePriority,
                  icon: Icon(Icons.flag),
                  label: Text('Set Priority'),
                ),
                TextButton.icon(
                  onPressed: _bulkExport,
                  icon: Icon(Icons.download),
                  label: Text('Export'),
                ),
              ],
            ),
          ),

        // Requests List
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadData,
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filteredRequests.length,
              itemBuilder: (context, index) {
                final request = _filteredRequests[index];
                final isSelected = _selectedRequests.contains(request.id);
                
                return Card(
                  margin: EdgeInsets.only(bottom: 16),
                  color: isSelected ? Colors.blue.shade50 : null,
                  child: ListTile(
                    leading: _isSelectionMode
                        ? Checkbox(
                            value: isSelected,
                            onChanged: (value) => _toggleRequestSelection(request.id),
                          )
                        : CircleAvatar(
                            backgroundColor: _getPriorityColor(request.priority),
                            child: Icon(
                              Icons.description,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                    title: Row(
                      children: [
                        Expanded(child: Text(request.typeName)),
                        if (request.isOverdue)
                          Icon(Icons.warning, color: Colors.red, size: 16),
                        SizedBox(width: 4),
                        Icon(Icons.flag, color: _getPriorityColor(request.priority), size: 16),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 4),
                        _buildStatusChip(request.status),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Text('${request.category} • '),
                            Text('Submitted: ${_formatDate(request.submittedAt)}'),
                          ],
                        ),
                        if (request.dueDate != null)
                          Text('Due: ${_formatDate(request.dueDate!)}', 
                              style: TextStyle(
                                color: request.isOverdue ? Colors.red : null,
                                fontWeight: request.isOverdue ? FontWeight.bold : null,
                              )),
                        if (request.assignedAdminName != null)
                          Text('Assigned to: ${request.assignedAdminName}'),
                        if (request.tags.isNotEmpty) ...[
                          SizedBox(height: 4),
                          Wrap(
                            spacing: 4,
                            children: request.tags.take(3).map((tag) => Chip(
                              label: Text(tag, style: TextStyle(fontSize: 10)),
                              backgroundColor: Colors.grey.shade200,
                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            )).toList(),
                          ),
                        ],
                      ],
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) => _handleRequestAction(value, request),
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'view',
                          child: Row(
                            children: [
                              Icon(Icons.visibility, size: 16),
                              SizedBox(width: 8),
                              Text('View Details'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'assign',
                          child: Row(
                            children: [
                              Icon(Icons.assignment_ind, size: 16),
                              SizedBox(width: 8),
                              Text('Assign'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'status',
                          child: Row(
                            children: [
                              Icon(Icons.update, size: 16),
                              SizedBox(width: 8),
                              Text('Update Status'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'priority',
                          child: Row(
                            children: [
                              Icon(Icons.flag, size: 16),
                              SizedBox(width: 8),
                              Text('Set Priority'),
                            ],
                          ),
                        ),
                        PopupMenuDivider(),
                        PopupMenuItem(
                          value: 'export',
                          child: Row(
                            children: [
                              Icon(Icons.download, size: 16),
                              SizedBox(width: 8),
                              Text('Export'),
                            ],
                          ),
                        ),
                      ],
                    ),
                    onTap: _isSelectionMode
                        ? () => _toggleRequestSelection(request.id)
                        : () => _viewRequestDetails(request),
                    onLongPress: () {
                      if (!_isSelectionMode) {
                        setState(() => _isSelectionMode = true);
                        _toggleRequestSelection(request.id);
                      }
                    },
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }



// Helper methods and action handlers for AllRequestsTab
  Color _getPriorityColor(Priority priority) {
    switch (priority) {
      case Priority.low:
        return Colors.green;
      case Priority.medium:
        return Colors.orange;
      case Priority.high:
        return Colors.red;
      case Priority.urgent:
        return Colors.purple;
    }
  }

  Widget _buildStatusChip(String status) {
    Color color;
    if (status.toLowerCase().contains('pending')) {
      color = Colors.orange;
    } else if (status.toLowerCase().contains('approved') || 
               status.toLowerCase().contains('completed') || 
               status.toLowerCase().contains('delivered')) {
      color = Colors.green;
    } else if (status.toLowerCase().contains('rejected')) {
      color = Colors.red;
    } else {
      color = Colors.blue;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _toggleSelectionMode() {
    setState(() {
      _isSelectionMode = !_isSelectionMode;
      if (!_isSelectionMode) {
        _selectedRequests.clear();
      }
    });
  }

  void _toggleRequestSelection(String requestId) {
    setState(() {
      if (_selectedRequests.contains(requestId)) {
        _selectedRequests.remove(requestId);
      } else {
        _selectedRequests.add(requestId);
      }
    });
  }

  void _clearFilters() {
    setState(() {
      _searchQuery = '';
      _statusFilter = null;
      _categoryFilter = null;
      _priorityFilter = null;
      _assignedAdminFilter = null;
      _dateRange = null;
      _selectedTags.clear();
      _applyFilters();
    });
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(Duration(days: 365)),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
    );

    if (picked != null) {
      setState(() {
        _dateRange = picked;
        _applyFilters();
      });
    }
  }

  void _showTagsFilter() async {
    final allTags = await widget.apiService.getAllTags();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Filter by Tags'),
        content: Container(
          width: double.maxFinite,
          height: 300,
          child: ListView(
            children: allTags.map((tag) => CheckboxListTile(
              title: Text(tag),
              value: _selectedTags.contains(tag),
              onChanged: (value) {
                setState(() {
                  if (value == true) {
                    _selectedTags.add(tag);
                  } else {
                    _selectedTags.remove(tag);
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
              _applyFilters();
            },
            child: Text('Apply'),
          ),
        ],
      ),
    );
  }

  void _handleRequestAction(String action, Request request) {
    switch (action) {
      case 'view':
        _viewRequestDetails(request);
        break;
      case 'assign':
        _showAssignDialog(request);
        break;
      case 'status':
        _showStatusUpdateDialog(request);
        break;
      case 'priority':
        _showPriorityUpdateDialog(request);
        break;
      case 'export':
        _exportSingleRequest(request);
        break;
    }
  }

  void _viewRequestDetails(Request request) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdminRequestDetailsScreen(
          request: request,
          apiService: widget.apiService,
          onStatusUpdated: _loadData,
        ),
      ),
    );
  }

  void _showBulkActionsDialog() {
    showDialog(
      context: context,
      builder: (context) => BulkActionsDialog(
        apiService: widget.apiService,
        onAction: _loadData,
      ),
    );
  }

  void _bulkAssign() {
    if (_selectedRequests.isEmpty) return;
    // Implement bulk assignment
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Bulk assign functionality')),
    );
  }

  void _bulkUpdateStatus() {
    if (_selectedRequests.isEmpty) return;
    // Implement bulk status update
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Bulk status update functionality')),
    );
  }

  void _bulkUpdatePriority() {
    if (_selectedRequests.isEmpty) return;
    // Implement bulk priority update
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Bulk priority update functionality')),
    );
  }

  void _bulkExport() {
    if (_selectedRequests.isEmpty) return;
    // Implement bulk export
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Bulk export functionality')),
    );
  }

  void _showAssignDialog(Request request) {
    showDialog(
      context: context,
      builder: (context) => AssignRequestDialog(
        request: request,
        apiService: widget.apiService,
        adminUsers: _adminUsers,
        onAssigned: _loadData,
      ),
    );
  }

  void _showStatusUpdateDialog(Request request) {
    showDialog(
      context: context,
      builder: (context) => UpdateStatusDialog(
        request: request,
        apiService: widget.apiService,
        onUpdated: _loadData,
      ),
    );
  }

  void _showPriorityUpdateDialog(Request request) {
    showDialog(
      context: context,
      builder: (context) => UpdatePriorityDialog(
        request: request,
        apiService: widget.apiService,
        onUpdated: _loadData,
      ),
    );
  }

  void _exportSingleRequest(Request request) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Exporting request: ${request.typeName}')),
    );
  }
}

// Templates Management Tab
class TemplatesManagementTab extends StatefulWidget {
  final MockApiService apiService;

  TemplatesManagementTab({required this.apiService});

  @override
  _TemplatesManagementTabState createState() => _TemplatesManagementTabState();
}

class _TemplatesManagementTabState extends State<TemplatesManagementTab> {
  List<RequestTemplate> _templates = [];
  List<RequestType> _requestTypes = [];
  bool _loading = true;
  String _searchQuery = '';
  String? _typeFilter;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final templates = await widget.apiService.getTemplates();
      final types = await widget.apiService.getRequestTypes();
      setState(() {
        _templates = templates;
        _requestTypes = types;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  List<RequestTemplate> get _filteredTemplates {
    return _templates.where((template) {
      final matchesSearch = template.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                           template.description.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesType = _typeFilter == null || template.typeId == _typeFilter;
      return matchesSearch && matchesType;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        // Search and Filter Bar
        Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search templates...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: DropdownButtonFormField<String?>(
                  decoration: InputDecoration(
                    labelText: 'Request Type',
                    border: OutlineInputBorder(),
                  ),
                  value: _typeFilter,
                  items: [
                    DropdownMenuItem(value: null, child: Text('All Types')),
                    ..._requestTypes.map((type) => DropdownMenuItem(
                      value: type.id,
                      child: Text(type.name),
                    )),
                  ],
                  onChanged: (value) => setState(() => _typeFilter = value),
                ),
              ),
              SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: _createNewTemplate,
                icon: Icon(Icons.add),
                label: Text('New Template'),
              ),
            ],
          ),
        ),

        // Templates List
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadData,
            child: _filteredTemplates.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.template_preview, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('No templates found', style: TextStyle(fontSize: 18, color: Colors.grey)),
                        SizedBox(height: 8),
                        Text('Create templates to help users quickly submit requests', 
                            style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredTemplates.length,
                    itemBuilder: (context, index) {
                      final template = _filteredTemplates[index];
                      final requestType = _requestTypes.firstWhere(
                        (type) => type.id == template.typeId,
                        orElse: () => RequestType(
                          id: '',
                          name: 'Unknown',
                          description: '',
                          category: '',
                          fields: [],
                          statusWorkflow: [],
                        ),
                      );
                      
                      return Card(
                        margin: EdgeInsets.only(bottom: 16),
                        child: ExpansionTile(
                          leading: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.blue.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.template_preview, color: Colors.blue),
                          ),
                          title: Text(
                            template.name,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(template.description),
                              SizedBox(height: 4),
                              Row(
                                children: [
                                  Chip(
                                    label: Text(requestType.name, style: TextStyle(fontSize: 12)),
                                    backgroundColor: Colors.green.shade100,
                                  ),
                                  SizedBox(width: 8),
                                  Text('Created: ${_formatDate(template.createdAt)}',
                                      style: TextStyle(fontSize: 12, color: Colors.grey)),
                                ],
                              ),
                            ],
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') {
                                _editTemplate(template);
                              } else if (value == 'duplicate') {
                                _duplicateTemplate(template);
                              } else if (value == 'delete') {
                                _deleteTemplate(template.id);
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit, size: 16),
                                    SizedBox(width: 8),
                                    Text('Edit'),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'duplicate',
                                child: Row(
                                  children: [
                                    Icon(Icons.copy, size: 16),
                                    SizedBox(width: 8),
                                    Text('Duplicate'),
                                  ],
                                ),
                              ),
                              PopupMenuDivider(),
                              PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete, size: 16, color: Colors.red),
                                    SizedBox(width: 8),
                                    Text('Delete', style: TextStyle(color: Colors.red)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          children: [
                            Padding(
                              padding: EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Pre-filled Values',
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  SizedBox(height: 8),
                                  if (template.predefinedValues.isEmpty)
                                    Text('No pre-filled values', style: TextStyle(color: Colors.grey))
                                  else
                                    ...template.predefinedValues.entries.map((entry) => Padding(
                                      padding: EdgeInsets.only(bottom: 4),
                                      child: Row(
                                        children: [
                                          Text(
                                            '${entry.key}:',
                                            style: TextStyle(fontWeight: FontWeight.w500),
                                          ),
                                          SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              entry.value.toString(),
                                              style: TextStyle(color: Colors.grey.shade700),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )),
                                  
                                  SizedBox(height: 16),
                                  
                                  Row(
                                    children: [
                                      ElevatedButton.icon(
                                        onPressed: () => _previewTemplate(template, requestType),
                                        icon: Icon(Icons.preview, size: 16),
                                        label: Text('Preview'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.blue.shade100,
                                          foregroundColor: Colors.blue,
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      ElevatedButton.icon(
                                        onPressed: () => _testTemplate(template, requestType),
                                        icon: Icon(Icons.play_arrow, size: 16),
                                        label: Text('Test'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green.shade100,
                                          foregroundColor: Colors.green,
                                        ),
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
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _createNewTemplate() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TemplateFormScreen(
          apiService: widget.apiService,
          requestTypes: _requestTypes,
          onSaved: _loadData,
        ),
      ),
    );
  }

  void _editTemplate(RequestTemplate template) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TemplateFormScreen(
          apiService: widget.apiService,
          requestTypes: _requestTypes,
          template: template,
          onSaved: _loadData,
        ),
      ),
    );
  }

  void _duplicateTemplate(RequestTemplate template) {
    final duplicatedTemplate = RequestTemplate(
      id: '',
      name: '${template.name} (Copy)',
      description: template.description,
      typeId: template.typeId,
      predefinedValues: template.predefinedValues,
      createdBy: '1', // Current admin
      createdAt: DateTime.now(),
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TemplateFormScreen(
          apiService: widget.apiService,
          requestTypes: _requestTypes,
          template: duplicatedTemplate,
          onSaved: _loadData,
        ),
      ),
    );
  }

  Future<void> _deleteTemplate(String templateId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Template'),
        content: Text('Are you sure you want to delete this template?'),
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
        await widget.apiService.deleteTemplate(templateId);
        _loadData();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Template deleted successfully')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting template: $e')),
        );
      }
    }
  }

  void _previewTemplate(RequestTemplate template, RequestType requestType) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Template Preview: ${template.name}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Request Type: ${requestType.name}'),
              SizedBox(height: 16),
              Text('Description:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(template.description),
              SizedBox(height: 16),
              Text('Pre-filled Values:', style: TextStyle(fontWeight: FontWeight.bold)),
              ...template.predefinedValues.entries.map((entry) => Padding(
                padding: EdgeInsets.only(left: 16, top: 4),
                child: Text('• ${entry.key}: ${entry.value}'),
              )),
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

  void _testTemplate(RequestTemplate template, RequestType requestType) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Would open template test mode')),
    );
  }
}

// Advanced Analytics Tab
class AdvancedAnalyticsTab extends StatefulWidget {
  final MockApiService apiService;
  final DashboardStats? dashboardStats;

  AdvancedAnalyticsTab({
    required this.apiService,
    this.dashboardStats,
  });

  @override
  _AdvancedAnalyticsTabState createState() => _AdvancedAnalyticsTabState();
}

class _AdvancedAnalyticsTabState extends State<AdvancedAnalyticsTab>
    with SingleTickerProviderStateMixin {
  late TabController _analyticsTabController;
  DateTimeRange? _dateRange;
  String? _categoryFilter;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _analyticsTabController = TabController(length: 4, vsync: this);
    _dateRange = DateTimeRange(
      start: DateTime.now().subtract(Duration(days: 30)),
      end: DateTime.now(),
    );
  }

  @override
  void dispose() {
    _analyticsTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Analytics Controls
        Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Date Range',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.date_range),
                  ),
                  readOnly: true,
                  controller: TextEditingController(
                    text: _dateRange != null 
                        ? '${_formatDate(_dateRange!.start)} - ${_formatDate(_dateRange!.end)}'
                        : '',
                  ),
                  onTap: _selectDateRange,
                ),
              ),
              SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: _exportAnalytics,
                icon: Icon(Icons.download),
                label: Text('Export'),
              ),
              SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _refreshAnalytics,
                icon: Icon(Icons.refresh),
                label: Text('Refresh'),
              ),
            ],
          ),
        ),

        // Analytics Tabs
        TabBar(
          controller: _analyticsTabController,
          isScrollable: true,
          tabs: [
            Tab(text: 'Overview'),
            Tab(text: 'Performance'),
            Tab(text: 'Trends'),
            Tab(text: 'Reports'),
          ],
        ),

        // Analytics Content
        Expanded(
          child: TabBarView(
            controller: _analyticsTabController,
            children: [
              _buildOverviewAnalytics(),
              _buildPerformanceAnalytics(),
              _buildTrendsAnalytics(),
              _buildReportsAnalytics(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewAnalytics() {
    if (widget.dashboardStats == null) {
      return Center(child: Text('No analytics data available'));
    }

    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        // Key Metrics Row
        Row(
          children: [
            Expanded(child: _buildMetricCard('Total Requests', 
                widget.dashboardStats!.totalRequests.toString(), Icons.list_alt, Colors.blue)),
            SizedBox(width: 16),
            Expanded(child: _buildMetricCard('Completion Rate', 
                '${((widget.dashboardStats!.completedRequests / widget.dashboardStats!.totalRequests) * 100).toStringAsFixed(1)}%', 
                Icons.trending_up, Colors.green)),
          ],
        ),
        SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildMetricCard('Avg. Processing Time', '3.2 days', Icons.timer, Colors.orange)),
            SizedBox(width: 16),
            Expanded(child: _buildMetricCard('Overdue Rate', 
                '${((widget.dashboardStats!.overdueRequests / widget.dashboardStats!.totalRequests) * 100).toStringAsFixed(1)}%', 
                Icons.warning, Colors.red)),
          ],
        ),

        SizedBox(height: 32),

        // Category Performance Chart
        Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Category Performance', style: Theme.of(context).textTheme.titleLarge),
                SizedBox(height: 16),
                Container(
                  height: 300,
                  child: _buildCategoryPerformanceChart(),
                ),
              ],
            ),
          ),
        ),

        SizedBox(height: 16),

        // Request Volume Chart
        Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Request Volume Over Time', style: Theme.of(context).textTheme.titleLarge),
                SizedBox(height: 16),
                Container(
                  height: 200,
                  child: _buildVolumeChart(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPerformanceAnalytics() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        // Team Performance
        Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Team Performance', style: Theme.of(context).textTheme.titleLarge),
                SizedBox(height: 16),
                if (widget.dashboardStats?.topPerformers.isNotEmpty == true)
                  ...widget.dashboardStats!.topPerformers.map((performer) => ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue,
                      child: Text((performer['completed'] as int).toString()),
                    ),
                    title: Text(performer['name'] as String),
                    subtitle: Text('Completed Requests'),
                    trailing: Text('${performer['completed']} requests'),
                  )),
              ],
            ),
          ),
        ),

        SizedBox(height: 16),

        // SLA Compliance
        Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('SLA Compliance', style: Theme.of(context).textTheme.titleLarge),
                SizedBox(height: 16),
                _buildSLAChart(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTrendsAnalytics() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        // Request Trends
        Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Request Trends', style: Theme.of(context).textTheme.titleLarge),
                SizedBox(height: 16),
                Container(
                  height: 300,
                  child: _buildTrendsChart(),
                ),
              ],
            ),
          ),
        ),

        SizedBox(height: 16),

        // Priority Distribution Trends
        Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Priority Distribution Trends', style: Theme.of(context).textTheme.titleLarge),
                SizedBox(height: 16),
                Container(
                  height: 250,
                  child: _buildPriorityTrendsChart(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReportsAnalytics() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        // Predefined Reports
        Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Predefined Reports', style: Theme.of(context).textTheme.titleLarge),
                SizedBox(height: 16),
                _buildReportTile('Monthly Summary Report', 'Complete overview of monthly activities', Icons.calendar_month),
                _buildReportTile('Team Performance Report', 'Individual and team performance metrics', Icons.group),
                _buildReportTile('SLA Compliance Report', 'Service level agreement compliance analysis', Icons.schedule),
                _buildReportTile('Category Analysis Report', 'Request distribution by categories', Icons.pie_chart),
                _buildReportTile('Custom Report Builder', 'Create custom reports with specific filters', Icons.build),
              ],
            ),
          ),
        ),

        SizedBox(height: 16),

        // Scheduled Reports
        Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Scheduled Reports', style: Theme.of(context).textTheme.titleLarge),
                    ElevatedButton.icon(
                      onPressed: _createScheduledReport,
                      icon: Icon(Icons.add),
                      label: Text('New Schedule'),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                _buildScheduledReportTile('Weekly Performance Report', 'Every Monday at 9:00 AM', true),
                _buildScheduledReportTile('Monthly Summary Report', 'First day of each month', true),
                _buildScheduledReportTile('Quarterly Analysis', 'Every 3 months', false),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Helper widgets for analytics
  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24),
              Icon(Icons.trending_up, color: color, size: 16),
            ],
          ),
          SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryPerformanceChart() {
    if (widget.dashboardStats?.requestsByCategory.isEmpty == true) {
      return Center(child: Text('No data available'));
    }

    final categories = widget.dashboardStats!.requestsByCategory;
    final maxValue = categories.values.isNotEmpty 
        ? categories.values.reduce((a, b) => a > b ? a : b) 
        : 1;

    return Column(
      children: categories.entries.map((entry) {
        final percentage = (entry.value / maxValue * 100);
        return Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(entry.key),
                  Text('${entry.value} requests'),
                ],
              ),
              SizedBox(height: 4),
              LinearProgressIndicator(
                value: percentage / 100,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation(_getCategoryColor(entry.key)),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildVolumeChart() {
    if (widget.dashboardStats?.requestTrends.isEmpty == true) {
      return Center(child: Text('No data available'));
    }

    final trends = widget.dashboardStats!.requestTrends;
    final maxRequests = trends.isNotEmpty 
        ? trends.map((t) => t['requests'] as int).reduce((a, b) => a > b ? a : b)
        : 1;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: trends.map((trend) {
        final requests = trend['requests'] as int;
        final height = maxRequests > 0 ? (requests / maxRequests * 150) : 0.0;
        
        return Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              requests.toString(),
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 4),
            Container(
              width: 20,
              height: height,
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.vertical(top: Radius.circular(2)),
              ),
            ),
            SizedBox(height: 4),
            Text(
              trend['date'] as String,
              style: TextStyle(fontSize: 8),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildSLAChart() {
    return Column(
      children: [
        _buildSLAItem('IT Requests', 0.95, Colors.green),
        _buildSLAItem('HR Requests', 0.87, Colors.orange),
        _buildSLAItem('Finance Requests', 0.92, Colors.green),
        _buildSLAItem('Operations', 0.78, Colors.red),
        _buildSLAItem('Maintenance', 0.89, Colors.green),
      ],
    );
  }

  Widget _buildSLAItem(String category, double compliance, Color color) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(category),
              Text('${(compliance * 100).toStringAsFixed(1)}%'),
            ],
          ),
          SizedBox(height: 4),
          LinearProgressIndicator(
            value: compliance,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendsChart() {
    // Simple placeholder for trends chart
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.trending_up, size: 48, color: Colors.grey),
            SizedBox(height: 16),
            Text('Interactive Trends Chart', style: TextStyle(fontSize: 18, color: Colors.grey)),
            Text('Request volume, completion rates, and patterns over time', 
                style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityTrendsChart() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.flag, size: 48, color: Colors.grey),
            SizedBox(height: 16),
            Text('Priority Distribution Chart', style: TextStyle(fontSize: 18, color: Colors.grey)),
            Text('How request priorities change over time', 
                style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildReportTile(String title, String description, IconData icon) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.blue.shade100,
        child: Icon(icon, color: Colors.blue),
      ),
      title: Text(title),
      subtitle: Text(description),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(Icons.visibility),
            onPressed: () => _viewReport(title),
          ),
          IconButton(
            icon: Icon(Icons.download),
            onPressed: () => _downloadReport(title),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduledReportTile(String title, String schedule, bool isActive) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: isActive ? Colors.green.shade100 : Colors.grey.shade100,
        child: Icon(
          Icons.schedule,
          color: isActive ? Colors.green : Colors.grey,
        ),
      ),
      title: Text(title),
      subtitle: Text(schedule),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Switch(
            value: isActive,
            onChanged: (value) => _toggleScheduledReport(title, value),
          ),
          IconButton(
            icon: Icon(Icons.edit),
            onPressed: () => _editScheduledReport(title),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'it':
        return Colors.blue;
      case 'hr':
        return Colors.green;
      case 'finance':
        return Colors.orange;
      case 'operations':
        return Colors.purple;
      case 'maintenance':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(Duration(days: 365)),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
    );

    if (picked != null) {
      setState(() => _dateRange = picked);
      _refreshAnalytics();
    }
  }

  void _exportAnalytics() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Exporting analytics data...')),
    );
  }

  void _refreshAnalytics() {
    setState(() => _loading = true);
    // Simulate refresh
    Future.delayed(Duration(seconds: 1), () {
      setState(() => _loading = false);
    });
  }

  void _viewReport(String reportName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening report: $reportName')),
    );
  }

  void _downloadReport(String reportName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Downloading report: $reportName')),
    );
  }

  void _createScheduledReport() {
    showDialog(
      context: context,
      builder: (context) => CreateScheduledReportDialog(
        onCreated: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Scheduled report created')),
          );
        },
      ),
    );
  }

  void _toggleScheduledReport(String reportName, bool isActive) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$reportName ${isActive ? "enabled" : "disabled"}')),
    );
  }

  void _editScheduledReport(String reportName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Editing scheduled report: $reportName')),
    );
  }
}

// Admin Settings Screen
class AdminSettingsScreen extends StatefulWidget {
  final MockApiService apiService;

  AdminSettingsScreen({required this.apiService});

  @override
  _AdminSettingsScreenState createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen>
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
        title: Text('Admin Settings'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: [
            Tab(text: 'General'),
            Tab(text: 'Notifications'),
            Tab(text: 'Workflows'),
            Tab(text: 'Security'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildGeneralSettings(),
          _buildNotificationSettings(),
          _buildWorkflowSettings(),
          _buildSecuritySettings(),
        ],
      ),
    );
  }

  Widget _buildGeneralSettings() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('System Settings', style: Theme.of(context).textTheme.titleLarge),
                SizedBox(height: 16),
                SwitchListTile(
                  title: Text('Auto-assignment'),
                  subtitle: Text('Automatically assign requests based on type'),
                  value: true,
                  onChanged: (value) {},
                ),
                SwitchListTile(
                  title: Text('Email notifications'),
                  subtitle: Text('Send email notifications for status changes'),
                  value: true,
                  onChanged: (value) {},
                ),
                SwitchListTile(
                  title: Text('Request templates'),
                  subtitle: Text('Allow users to create and use templates'),
                  value: true,
                  onChanged: (value) {},
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationSettings() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Notification Settings', style: Theme.of(context).textTheme.titleLarge),
                SizedBox(height: 16),
                Text('Configure when and how notifications are sent'),
                SizedBox(height: 16),
                // Notification settings content
                ListTile(
                  title: Text('New Request Notifications'),
                  subtitle: Text('Notify admins when new requests are submitted'),
                  trailing: Switch(value: true, onChanged: (value) {}),
                ),
                ListTile(
                  title: Text('Overdue Request Alerts'),
                  subtitle: Text('Alert when requests become overdue'),
                  trailing: Switch(value: true, onChanged: (value) {}),
                ),
                ListTile(
                  title: Text('Daily Summary Reports'),
                  subtitle: Text('Send daily summary to administrators'),
                  trailing: Switch(value: false, onChanged: (value) {}),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWorkflowSettings() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Workflow Settings', style: Theme.of(context).textTheme.titleLarge),
                SizedBox(height: 16),
                Text('Configure default workflows and automation rules'),
                SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: Icon(Icons.add),
                  label: Text('Add Workflow Rule'),
                ),
                SizedBox(height: 16),
                ListTile(
                  title: Text('Auto-transition after 3 days'),
                  subtitle: Text('Move pending requests to "In Review" after 3 days'),
                  trailing: Switch(value: true, onChanged: (value) {}),
                ),
                ListTile(
                  title: Text('Escalate high priority requests'),
                  subtitle: Text('Automatically escalate high priority requests after 1 day'),
                  trailing: Switch(value: true, onChanged: (value) {}),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSecuritySettings() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Security Settings', style: Theme.of(context).textTheme.titleLarge),
                SizedBox(height: 16),
                ListTile(
                  title: Text('Session Timeout'),
                  subtitle: Text('Automatically log out users after inactivity'),
                  trailing: DropdownButton<String>(
                    value: '30 minutes',
                    items: ['15 minutes', '30 minutes', '1 hour', '2 hours']
                        .map((time) => DropdownMenuItem(value: time, child: Text(time)))
                        .toList(),
                    onChanged: (value) {},
                  ),
                ),
                ListTile(
                  title: Text('Password Policy'),
                  subtitle: Text('Enforce strong password requirements'),
                  trailing: Switch(value: true, onChanged: (value) {}),
                ),
                ListTile(
                  title: Text('Audit Logging'),
                  subtitle: Text('Log all administrative actions'),
                  trailing: Switch(value: true, onChanged: (value) {}),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
  

  // Dialog Components and Support Classes

// Admin Request Details Screen
class AdminRequestDetailsScreen extends StatefulWidget {
  final Request request;
  final MockApiService apiService;
  final VoidCallback onStatusUpdated;

  AdminRequestDetailsScreen({
    required this.request,
    required this.apiService,
    required this.onStatusUpdated,
  });

  @override
  _AdminRequestDetailsScreenState createState() => _AdminRequestDetailsScreenState();
}

class _AdminRequestDetailsScreenState extends State<AdminRequestDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  RequestType? _requestType;
  Request? _currentRequest;
  List<RequestComment> _comments = [];
  List<User> _adminUsers = [];
  bool _loading = true;
  final TextEditingController _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _currentRequest = widget.request;
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final type = await widget.apiService.getRequestTypeById(widget.request.typeId);
      final comments = await widget.apiService.getRequestComments(widget.request.id);
      final adminUsers = await widget.apiService.getAdminUsers();
      setState(() {
        _requestType = type;
        _comments = comments;
        _adminUsers = adminUsers;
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
        appBar: AppBar(title: Text('Request Details')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Request Details'),
        actions: [
          // Quick actions
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'assign':
                  _showAssignDialog();
                  break;
                case 'status':
                  _showStatusDialog();
                  break;
                case 'priority':
                  _showPriorityDialog();
                  break;
                case 'export':
                  _exportRequest();
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'assign',
                child: Row(
                  children: [
                    Icon(Icons.assignment_ind, size: 16),
                    SizedBox(width: 8),
                    Text('Assign'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'status',
                child: Row(
                  children: [
                    Icon(Icons.update, size: 16),
                    SizedBox(width: 8),
                    Text('Update Status'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'priority',
                child: Row(
                  children: [
                    Icon(Icons.flag, size: 16),
                    SizedBox(width: 8),
                    Text('Set Priority'),
                  ],
                ),
              ),
              PopupMenuDivider(),
              PopupMenuItem(
                value: 'export',
                child: Row(
                  children: [
                    Icon(Icons.download, size: 16),
                    SizedBox(width: 8),
                    Text('Export'),
                  ],
                ),
              ),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Details'),
            Tab(text: 'Comments (${_comments.length})'),
            Tab(text: 'History'),
            Tab(text: 'Attachments'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDetailsTab(),
          _buildCommentsTab(),
          _buildHistoryTab(),
          _buildAttachmentsTab(),
        ],
      ),
    );
  }

  Widget _buildDetailsTab() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        // Request header with status and priority
        Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _currentRequest!.typeName,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    Row(
                      children: [
                        Icon(Icons.flag, color: _getPriorityColor(_currentRequest!.priority), size: 20),
                        SizedBox(width: 8),
                        _buildStatusChip(_currentRequest!.status),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 16),
                if (_currentRequest!.isOverdue)
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade300),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning, color: Colors.red),
                        SizedBox(width: 8),
                        Text(
                          'This request is overdue!',
                          style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),

        SizedBox(height: 16),

        // Request information
        Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Request Information', style: Theme.of(context).textTheme.titleMedium),
                SizedBox(height: 16),
                _buildInfoRow('Category', _currentRequest!.category),
                _buildInfoRow('Priority', _currentRequest!.priority.toString().split('.').last.toUpperCase()),
                _buildInfoRow('Submitted At', _formatDateTime(_currentRequest!.submittedAt)),
                if (_currentRequest!.dueDate != null)
                  _buildInfoRow('Due Date', _formatDate(_currentRequest!.dueDate!)),
                if (_currentRequest!.assignedAdminName != null)
                  _buildInfoRow('Assigned To', _currentRequest!.assignedAdminName!),
                if (_currentRequest!.tags.isNotEmpty) ...[
                  SizedBox(height: 8),
                  Text('Tags:', style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    children: _currentRequest!.tags.map((tag) => Chip(
                      label: Text(tag, style: TextStyle(fontSize: 12)),
                      backgroundColor: Colors.blue.shade100,
                    )).toList(),
                  ),
                ],
              ],
            ),
          ),
        ),

        SizedBox(height: 16),

        // Field values
        Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Field Values', style: Theme.of(context).textTheme.titleMedium),
                SizedBox(height: 16),
                ..._currentRequest!.fieldValues.entries.map((entry) {
                  final fieldName = _getFieldDisplayName(entry.key);
                  return _buildInfoRow(fieldName, _formatFieldValue(entry.key, entry.value));
                }).toList(),
              ],
            ),
          ),
        ),

        SizedBox(height: 16),

        // Quick actions
        Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Quick Actions', style: Theme.of(context).textTheme.titleMedium),
                SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _showAssignDialog,
                      icon: Icon(Icons.assignment_ind, size: 16),
                      label: Text('Assign'),
                    ),
                    ElevatedButton.icon(
                      onPressed: _showStatusDialog,
                      icon: Icon(Icons.update, size: 16),
                      label: Text('Update Status'),
                    ),
                    ElevatedButton.icon(
                      onPressed: _showPriorityDialog,
                      icon: Icon(Icons.flag, size: 16),
                      label: Text('Set Priority'),
                    ),
                    ElevatedButton.icon(
                      onPressed: _addComment,
                      icon: Icon(Icons.comment, size: 16),
                      label: Text('Add Comment'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCommentsTab() {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: _comments.length,
            itemBuilder: (context, index) {
              final comment = _comments[index];
              return Card(
                margin: EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            child: Text(comment.authorName.substring(0, 1).toUpperCase()),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(comment.authorName, style: TextStyle(fontWeight: FontWeight.bold)),
                                    if (comment.isPrivate)
                                      Chip(
                                        label: Text('Private', style: TextStyle(fontSize: 10)),
                                        backgroundColor: Colors.red.shade100,
                                      ),
                                  ],
                                ),
                                Text(_formatDateTime(comment.createdAt), 
                                    style: TextStyle(fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                          ),
                          PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'delete') {
                                _deleteComment(comment.id);
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete, size: 16, color: Colors.red),
                                    SizedBox(width: 8),
                                    Text('Delete', style: TextStyle(color: Colors.red)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                      Text(comment.content),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        
        // Add comment section
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            border: Border(top: BorderSide(color: Colors.grey.shade300)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      decoration: InputDecoration(
                        hintText: 'Add a comment...',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                      minLines: 1,
                    ),
                  ),
                  SizedBox(width: 8),
                  Column(
                    children: [
                      ElevatedButton(
                        onPressed: () => _submitComment(false),
                        child: Text('Send'),
                      ),
                      SizedBox(height: 4),
                      ElevatedButton(
                        onPressed: () => _submitComment(true),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                        child: Text('Private'),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryTab() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
  Widget _buildHistoryTab() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        if (_currentRequest!.statusHistory.isEmpty)
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('No status changes yet', style: TextStyle(fontSize: 18, color: Colors.grey)),
              ],
            ),
          )
        else
          ..._currentRequest!.statusHistory.reversed.map((history) => Card(
            margin: EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.admin_panel_settings, size: 16, color: Colors.blue),
                      SizedBox(width: 4),
                      Text(history.adminName, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                      Spacer(),
                      Text(_formatDateTime(history.timestamp), style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    ],
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      _buildMiniStatusChip(history.fromStatus, Colors.orange.shade100, Colors.orange.shade700),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(Icons.arrow_forward, size: 16, color: Colors.grey),
                      ),
                      _buildMiniStatusChip(history.toStatus, Colors.green.shade100, Colors.green.shade700),
                    ],
                  ),
                  SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Text(history.comment, style: TextStyle(fontStyle: FontStyle.italic)),
                  ),
                ],
              ),
            ),
          )).toList(),
      ],
    );
  }

  Widget _buildAttachmentsTab() {
    final attachments = _currentRequest?.attachments ?? [];
    
    return Column(
      children: [
        Expanded(
          child: attachments.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.attach_file, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No attachments', style: TextStyle(fontSize: 18, color: Colors.grey)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: attachments.length,
                  itemBuilder: (context, index) {
                    final attachment = attachments[index];
                    return Card(
                      margin: EdgeInsets.only(bottom: 16),
                      child: ListTile(
                        leading: Icon(_getFileIcon(attachment.type)),
                        title: Text(attachment.name),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${_formatFileSize(attachment.size)}'),
                            Text('Uploaded: ${_formatDate(attachment.uploadedAt)}'),
                            Text('By: ${attachment.uploadedBy}'),
                          ],
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'download') {
                              _downloadAttachment(attachment);
                            } else if (value == 'delete') {
                              _deleteAttachment(attachment);
                            }
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'download',
                              child: Row(
                                children: [
                                  Icon(Icons.download),
                                  SizedBox(width: 8),
                                  Text('Download'),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete, color: Colors.red),
                                  SizedBox(width: 8),
                                  Text('Delete', style: TextStyle(color: Colors.red)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        
        // Add attachment section
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            border: Border(top: BorderSide(color: Colors.grey.shade300)),
          ),
          child: ElevatedButton.icon(
            onPressed: _addAttachment,
            icon: Icon(Icons.attach_file),
            label: Text('Add Attachment'),
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, 48),
            ),
          ),
        ),
      ],
    );
  }

  // Helper methods
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    if (status.toLowerCase().contains('pending')) {
      color = Colors.orange;
    } else if (status.toLowerCase().contains('approved') || 
               status.toLowerCase().contains('completed') || 
               status.toLowerCase().contains('delivered')) {
      color = Colors.green;
    } else if (status.toLowerCase().contains('rejected')) {
      color = Colors.red;
    } else {
      color = Colors.blue;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildMiniStatusChip(String status, Color bgColor, Color textColor) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: TextStyle(fontSize: 12, color: textColor),
      ),
    );
  }

  Color _getPriorityColor(Priority priority) {
    switch (priority) {
      case Priority.low:
        return Colors.green;
      case Priority.medium:
        return Colors.orange;
      case Priority.high:
        return Colors.red;
      case Priority.urgent:
        return Colors.purple;
    }
  }

  IconData _getFileIcon(String fileType) {
    if (fileType.startsWith('image/')) return Icons.image;
    if (fileType.contains('pdf')) return Icons.picture_as_pdf;
    if (fileType.contains('word')) return Icons.description;
    if (fileType.contains('excel')) return Icons.table_chart;
    return Icons.insert_drive_file;
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String _getFieldDisplayName(String fieldId) {
    if (_requestType == null) return fieldId;
    final field = _requestType!.fields.where((f) => f.id == fieldId).firstOrNull;
    return field?.name ?? fieldId;
  }

  String _formatFieldValue(String fieldId, dynamic value) {
    if (_requestType == null) return value.toString();
    
    final field = _requestType!.fields.where((f) => f.id == fieldId).firstOrNull;
    if (field?.type == FieldType.date && value is DateTime) {
      return _formatDate(value);
    }
    return value.toString();
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatDateTime(DateTime date) {
    return '${date.day}/${date.month}/${date.year} at ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  // Action methods
  void _showAssignDialog() {
    showDialog(
      context: context,
      builder: (context) => AssignRequestDialog(
        request: _currentRequest!,
        apiService: widget.apiService,
        adminUsers: _adminUsers,
        onAssigned: () {
          widget.onStatusUpdated();
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showStatusDialog() {
    showDialog(
      context: context,
      builder: (context) => UpdateStatusDialog(
        request: _currentRequest!,
        apiService: widget.apiService,
        onUpdated: () {
          widget.onStatusUpdated();
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showPriorityDialog() {
    showDialog(
      context: context,
      builder: (context) => UpdatePriorityDialog(
        request: _currentRequest!,
        apiService: widget.apiService,
        onUpdated: () {
          widget.onStatusUpdated();
          Navigator.pop(context);
        },
      ),
    );
  }

  void _addComment() {
    _tabController.animateTo(1);
    // Focus on comment input
  }

  Future<void> _submitComment(bool isPrivate) async {
    if (_commentController.text.trim().isEmpty) return;

    try {
      final comment = RequestComment(
        id: '',
        requestId: widget.request.id,
        authorId: '1', // Current admin
        authorName: 'Admin', // Current admin name
        content: _commentController.text.trim(),
        createdAt: DateTime.now(),
        isPrivate: isPrivate,
      );

      await widget.apiService.addComment(comment);
      _commentController.clear();
      _loadData();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Comment added successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error adding comment: $e')),
      );
    }
  }

  Future<void> _deleteComment(String commentId) async {
    try {
      await widget.apiService.deleteComment(commentId);
      _loadData();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Comment deleted')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting comment: $e')),
      );
    }
  }

  void _downloadAttachment(FileAttachment attachment) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Downloading: ${attachment.name}')),
    );
  }

  void _deleteAttachment(FileAttachment attachment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Attachment'),
        content: Text('Are you sure you want to delete "${attachment.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await widget.apiService.deleteAttachment(widget.request.id, attachment.id);
                Navigator.pop(context);
                _loadData();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Attachment deleted')),
                );
              } catch (e) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error deleting attachment: $e')),
                );
              }
            },
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _addAttachment() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Would open file picker to add attachment')),
    );
  }

  void _exportRequest() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Exporting request details...')),
    );
  }
}

// Dialog Components

// Assign Request Dialog
class AssignRequestDialog extends StatefulWidget {
  final Request request;
  final MockApiService apiService;
  final List<User> adminUsers;
  final VoidCallback onAssigned;

  AssignRequestDialog({
    required this.request,
    required this.apiService,
    required this.adminUsers,
    required this.onAssigned,
  });

  @override
  _AssignRequestDialogState createState() => _AssignRequestDialogState();
}

class _AssignRequestDialogState extends State<AssignRequestDialog> {
  String? _selectedAdminId;
  bool _assigning = false;

  @override
  void initState() {
    super.initState();
    _selectedAdminId = widget.request.assignedAdminId;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Assign Request'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Assign "${widget.request.typeName}" to:'),
          SizedBox(height: 16),
          DropdownButtonFormField<String>(
            decoration: InputDecoration(
              labelText: 'Select Admin',
              border: OutlineInputBorder(),
            ),
            value: _selectedAdminId,
            items: [
              DropdownMenuItem(value: null, child: Text('Unassigned')),
              ...widget.adminUsers.map((admin) => DropdownMenuItem(
                value: admin.id,
                child: Text(admin.name),
              )),
            ],
            onChanged: (value) => setState(() => _selectedAdminId = value),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _assigning ? null : _assignRequest,
          child: _assigning
              ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : Text('Assign'),
        ),
      ],
    );
  }

  Future<void> _assignRequest() async {
    setState(() => _assigning = true);
    try {
      if (_selectedAdminId != null) {
        await widget.apiService.assignRequest(widget.request.id, _selectedAdminId!);
      }
      widget.onAssigned();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Request assigned successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error assigning request: $e')),
      );
    } finally {
      setState(() => _assigning = false);
    }
  }
}

// Update Status Dialog
class UpdateStatusDialog extends StatefulWidget {
  final Request request;
  final MockApiService apiService;
  final VoidCallback onUpdated;

  UpdateStatusDialog({
    required this.request,
    required this.apiService,
    required this.onUpdated,
  });

  @override
  _UpdateStatusDialogState createState() => _UpdateStatusDialogState();
}

class _UpdateStatusDialogState extends State<UpdateStatusDialog> {
  String? _selectedStatus;
  final TextEditingController _commentController = TextEditingController();
  bool _updating = false;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.request.status;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Update Status'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<String>(
            decoration: InputDecoration(
              labelText: 'New Status',
              border: OutlineInputBorder(),
            ),
            value: _selectedStatus,
            items: ['Pending', 'In Review', 'Approved', 'Rejected', 'Completed']
                .map((status) => DropdownMenuItem(value: status, child: Text(status)))
                .toList(),
            onChanged: (value) => setState(() => _selectedStatus = value),
          ),
          SizedBox(height: 16),
          TextField(
            controller: _commentController,
            decoration: InputDecoration(
              labelText: 'Comment (Required)',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _updating ? null : _updateStatus,
          child: _updating
              ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : Text('Update'),
        ),
      ],
    );
  }

  Future<void> _updateStatus() async {
    if (_commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Comment is required')),
      );
      return;
    }

    setState(() => _updating = true);
    try {
      await widget.apiService.updateRequestStatus(
        widget.request.id,
        _selectedStatus!,
        adminComments: _commentController.text.trim(),
        adminName: 'Admin', // Current admin name
      );
      widget.onUpdated();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status updated successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating status: $e')),
      );
    } finally {
      setState(() => _updating = false);
    }
  }
}

// Update Priority Dialog
class UpdatePriorityDialog extends StatefulWidget {
  final Request request;
  final MockApiService apiService;
  final VoidCallback onUpdated;

  UpdatePriorityDialog({
    required this.request,
    required this.apiService,
    required this.onUpdated,
  });

  @override
  _UpdatePriorityDialogState createState() => _UpdatePriorityDialogState();
}

class _UpdatePriorityDialogState extends State<UpdatePriorityDialog> {
  Priority? _selectedPriority;
  bool _updating = false;

  @override
  void initState() {
    super.initState();
    _selectedPriority = widget.request.priority;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Update Priority'),
      content: DropdownButtonFormField<Priority>(
        decoration: InputDecoration(
          labelText: 'Priority Level',
          border: OutlineInputBorder(),
        ),
        value: _selectedPriority,
        items: Priority.values.map((priority) => DropdownMenuItem(
          value: priority,
          child: Row(
            children: [
              Icon(Icons.flag, color: _getPriorityColor(priority), size: 16),
              SizedBox(width: 8),
              Text(priority.toString().split('.').last.toUpperCase()),
            ],
          ),
        )).toList(),
        onChanged: (value) => setState(() => _selectedPriority = value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _updating ? null : _updatePriority,
          child: _updating
              ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : Text('Update'),
        ),
      ],
    );
  }

  Color _getPriorityColor(Priority priority) {
    switch (priority) {
      case Priority.low:
        return Colors.green;
      case Priority.medium:
        return Colors.orange;
      case Priority.high:
        return Colors.red;
      case Priority.urgent:
        return Colors.purple;
    }
  }

  Future<void> _updatePriority() async {
    setState(() => _updating = true);
    try {
      await widget.apiService.updateRequestPriority(widget.request.id, _selectedPriority!);
      widget.onUpdated();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Priority updated successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating priority: $e')),
      );
    } finally {
      setState(() => _updating = false);
    }
  }
}

// Simple placeholder dialogs for other functionality
class BulkActionsDialog extends StatelessWidget {
  final MockApiService apiService;
  final VoidCallback onAction;

  BulkActionsDialog({required this.apiService, required this.onAction});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Bulk Actions'),
      content: Text('Bulk actions functionality would be implemented here'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Close'),
        ),
      ],
    );
  }
}

class ExportDialog extends StatelessWidget {
  final MockApiService apiService;

  ExportDialog({required this.apiService});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Export Options'),
      content: Text('Export functionality would be implemented here'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Close'),
        ),
      ],
    );
  }
}

class TemplateFormScreen extends StatelessWidget {
  final MockApiService apiService;
  final List<RequestType> requestTypes;
  final RequestTemplate? template;
  final VoidCallback onSaved;

  TemplateFormScreen({
    required this.apiService,
    required this.requestTypes,
    this.template,
    required this.onSaved,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(template == null ? 'Create Template' : 'Edit Template'),
      ),
      body: Center(
        child: Text('Template form would be implemented here'),
      ),
    );
  }
}

class CreateScheduledReportDialog extends StatelessWidget {
  final VoidCallback onCreated;

  CreateScheduledReportDialog({required this.onCreated});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Create Scheduled Report'),
      content: Text('Scheduled report creation form would be implemented here'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            onCreated();
          },
          child: Text('Create'),
        ),
      ],
    );
  }
}

class AdminNotificationsBottomSheet extends StatelessWidget {
  final List<AppNotification> notifications;
  final MockApiService apiService;
  final VoidCallback onNotificationRead;

  AdminNotificationsBottomSheet({
    required this.notifications,
    required this.apiService,
    required this.onNotificationRead,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      maxChildSize: 0.9,
      minChildSize: 0.3,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
                ),
                child: Row(
                  children: [
                    Text('Admin Notifications', style: Theme.of(context).textTheme.titleLarge),
                    Spacer(),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Close'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final notification = notifications[index];
                    return ListTile(
                      leading: Icon(Icons.notifications, 
                          color: notification.isRead ? Colors.grey : Colors.blue),
                      title: Text(notification.title),
                      subtitle: Text(notification.message),
                      onTap: () async {
                        if (!notification.isRead) {
                          await apiService.markNotificationAsRead(notification.id);
                          onNotificationRead();
                        }
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Placeholder for RequestTypeFormScreen - this would be imported from the existing implementation
class RequestTypeFormScreen extends StatelessWidget {
  final MockApiService apiService;
  final RequestType? requestType;
  final VoidCallback onSaved;

  RequestTypeFormScreen({
    required this.apiService,
    this.requestType,
    required this.onSaved,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(requestType == null ? 'Create Request Type' : 'Edit Request Type'),
      ),
      body: Center(
        child: Text('Request type form would be implemented here'),
      ),
    );
  }
}