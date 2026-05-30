import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:neww/main.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_drawer.dart';
import '../user_credentials.dart';
import '../services/api_service.dart';
import 'package:intl/intl.dart';

class NoticesPage extends StatefulWidget {
  const NoticesPage({super.key});

  @override
  State<NoticesPage> createState() => _NoticesPageState();
}

class _NoticesPageState extends State<NoticesPage>
    with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> _notices = [];
  bool _isLoading = true;
  TabController? _tabController;
  final List<String> _filters = ['All', 'Today', 'This Week', 'This Month'];
  String _selectedFilter = 'All';
  final ScrollController _scrollController = ScrollController();
  final _formKey = GlobalKey<FormState>();
  final int _maxTitleLength = 100;
  final int _maxDescriptionLength = 1000;

  @override
  void initState() {
    super.initState();
    _initTabController();
    _fetchNotices();
  }

  void _initTabController() {
    _tabController = TabController(length: _filters.length, vsync: this);
    _tabController?.addListener(() {
      if (!_tabController!.indexIsChanging) {
        setState(() {
          _selectedFilter = _filters[_tabController!.index];
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController?.dispose();
    _titleController.dispose();
    _contentController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _formatDate(String date) {
    try {
      final parsedDate = DateTime.parse(date);
      final now = DateTime.now();
      final difference = now.difference(parsedDate);

      if (difference.inDays == 0) {
        return 'Today, ${DateFormat('h:mm a').format(parsedDate)}';
      } else if (difference.inDays == 1) {
        return 'Yesterday, ${DateFormat('h:mm a').format(parsedDate)}';
      } else if (difference.inDays < 7) {
        return DateFormat('EEEE, h:mm a').format(parsedDate);
      } else {
        return DateFormat('MMM d, yyyy').format(parsedDate);
      }
    } catch (e) {
      return date;
    }
  }

  List<Map<String, dynamic>> _getFilteredNotices() {
    if (_selectedFilter == 'All') return _notices;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return _notices.where((notice) {
        try {
          final noticeDate = DateTime.parse(notice['apply_date'] ?? '');
          final noticeDay = DateTime(
            noticeDate.year,
            noticeDate.month,
            noticeDate.day,
          );

          switch (_selectedFilter) {
            case 'Today':
              // Check if notice date is today
              return noticeDay.isAtSameMomentAs(today);

            case 'This Week':
              // Get the start of the week (Sunday)
              final startOfWeek = today.subtract(Duration(days: today.weekday));
              // Get the end of the week (Saturday)
              final endOfWeek = startOfWeek.add(const Duration(days: 7));
              // Check if notice date is within this week
              return noticeDay.isAfter(
                    startOfWeek.subtract(const Duration(days: 1)),
                  ) &&
                  noticeDay.isBefore(endOfWeek);

            case 'This Month':
              // Check if notice is from current month
              return noticeDate.year == now.year &&
                  noticeDate.month == now.month;

            default:
              return true;
          }
        } catch (e) {
          print('Error filtering notice: $e');
          return false;
        }
      }).toList()
      ..sort((a, b) {
        try {
          final aDate = DateTime.parse(a['apply_date'] ?? '');
          final bDate = DateTime.parse(b['apply_date'] ?? '');
          // Sort by most recent first
          return bDate.compareTo(aDate);
        } catch (e) {
          print('Error sorting notices: $e');
          return 0;
        }
      });
  }

  // Form field controllers
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isTablet = screenSize.width > 600;
    final isDesktop = screenSize.width > 1024;
    final isAdmin = UserCredentials().role == '1'; // Check admin status

    return Scaffold(
      appBar: CustomAppBar(title: 'Notices'),
      drawer: const CustomDrawer(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildHeaderSection(isTablet),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isDesktop) _buildTimelineSection(isTablet),
                      Expanded(
                        child: _buildNoticesTimeline(isTablet, isDesktop),
                      ),
                    ],
                  ),
                ),
              ],
            ),
      // Only show FAB if user is admin
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => _showNewNoticeForm(isTablet),
              icon: const Icon(Icons.add),
              label: const Text('Create New Notice'),
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
            )
          : null,
    );
  }

  Widget _buildHeaderSection(bool isTablet) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 32.0 : 20.0,
        vertical: isTablet ? 24.0 : 16.0,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Society Notices',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isTablet ? 32.0 : 24.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      DateFormat('MMMM yyyy').format(DateTime.now()),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: isTablet ? 18.0 : 16.0,
                      ),
                    ),
                  ],
                ),
              ),
              _buildNoticeCounter(isTablet),
            ],
          ),
          const SizedBox(height: 24),
          _buildQuickFilters(isTablet),
        ],
      ),
    );
  }

  Widget _buildNoticeCounter(bool isTablet) {
    return Container(
      padding: EdgeInsets.all(isTablet ? 16.0 : 12.0),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.notifications_active,
            color: Colors.white,
            size: isTablet ? 24.0 : 20.0,
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _notices.length.toString(),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isTablet ? 24.0 : 20.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Total Notices',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: isTablet ? 14.0 : 12.0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickFilters(bool isTablet) {
    return Row(
      children:
          _filters.map((filter) {
            final isSelected = _selectedFilter == filter;
            final count = _getFilterCount(filter);

            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() => _selectedFilter = filter);
                  _tabController?.animateTo(_filters.indexOf(filter));
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: EdgeInsets.all(isTablet ? 12.0 : 8.0),
                  decoration: BoxDecoration(
                    color:
                        isSelected
                            ? Colors.white
                            : Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        count.toString(),
                        style: TextStyle(
                          color:
                              isSelected
                                  ? Theme.of(context).primaryColor
                                  : Colors.white,
                          fontSize: isTablet ? 20.0 : 16.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        filter,
                        style: TextStyle(
                          color:
                              isSelected
                                  ? Theme.of(context).primaryColor
                                  : Colors.white,
                          fontSize: isTablet ? 14.0 : 12.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildTimelineSection(bool isTablet) {
    return Container(
      width: 280,
      decoration: BoxDecoration(
        border: Border(right: BorderSide(color: Colors.grey[200]!)),
      ),
      child: ListView.builder(
        padding: EdgeInsets.all(isTablet ? 20.0 : 16.0),
        itemCount: _notices.length,
        itemBuilder: (context, index) {
          final notice = _notices[index];
          final date = DateTime.parse(notice['apply_date'] ?? '');
          final isToday = _isToday(date);

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
                Container(
                  width: 2,
                  height: 60,
                  color:
                      isToday
                          ? Theme.of(context).primaryColor
                          : Colors.grey[300],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    _formatDate(notice['apply_date'] ?? ''),
                    style: TextStyle(
                      color:
                          isToday
                              ? Theme.of(context).primaryColor
                              : Colors.grey[600],
                      fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildNoticesTimeline(bool isTablet, bool isDesktop) {
    final filteredNotices = _getFilteredNotices();

    if (filteredNotices.isEmpty) {
      return _buildEmptyState(isTablet);
    }

    return ListView.builder(
      padding: EdgeInsets.all(isTablet ? 24.0 : 16.0),
      itemCount: filteredNotices.length,
      itemBuilder: (context, index) {
        final notice = filteredNotices[index];
        final date = DateTime.parse(notice['apply_date'] ?? '');
        final isToday = _isToday(date);

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!isDesktop) ...[
                  Column(
                    children: [
                      Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color:
                              isToday
                                  ? Theme.of(context).primaryColor
                                  : Colors.grey[300],
                        ),
                      ),
                      Expanded(
                        child: Container(width: 2, color: Colors.grey[300]),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                ],
                Expanded(child: _buildNoticeCard(notice, isTablet)),
              ],
            ),
          ),
        );
      },
    );
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  Widget _buildEmptyState(bool isTablet) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_off_outlined,
            size: isTablet ? 80 : 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No notices found',
            style: TextStyle(
              fontSize: isTablet ? 24 : 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _selectedFilter == 'All'
                ? 'Create a new notice to get started'
                : 'No notices available for $_selectedFilter',
            style: TextStyle(
              fontSize: isTablet ? 16 : 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoticeCard(Map<String, dynamic> notice, bool isTablet) {
    final formattedDate = _formatDate(notice['apply_date'] ?? '');

    return Card(
      elevation: 0,
      margin: EdgeInsets.only(bottom: isTablet ? 20.0 : 16.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showNoticeDetails(notice, isTablet),
        child: Padding(
          padding: EdgeInsets.all(isTablet ? 24.0 : 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.all(isTablet ? 16.0 : 12.0),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.notification_important_rounded,
                      color: Colors.blue,
                      size: isTablet ? 28.0 : 24.0,
                    ),
                  ),
                  SizedBox(width: isTablet ? 20.0 : 16.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          notice['subject'] ?? '',
                          style: TextStyle(
                            fontSize: isTablet ? 20.0 : 16.0,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.3,
                          ),
                        ),
                        SizedBox(height: isTablet ? 12.0 : 8.0),
                        Text(
                          notice['description'] ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: isTablet ? 16.0 : 14.0,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: isTablet ? 20.0 : 16.0,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 8),
                      Text(
                        formattedDate,
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: isTablet ? 14.0 : 12.0,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.person_outline_rounded,
                        size: isTablet ? 20.0 : 16.0,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 8),
                      Text(
                        notice['issued_by'] ?? '',
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: isTablet ? 14.0 : 12.0,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNoticeDetails(Map<String, dynamic> notice, bool isTablet) {
    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.white,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.notification_important_rounded,
                          color: Colors.blue,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notice['subject'] ?? '',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.3,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_today_rounded,
                                  size: 16,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _formatDate(notice['apply_date'] ?? ''),
                                  style: TextStyle(
                                    color: Colors.grey[700],
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.person_outline_rounded,
                              size: 16,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Posted by: ${notice['issued_by'] ?? ''}',
                              style: TextStyle(
                                color: Colors.grey[700],
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          notice['description'] ?? '',
                          style: const TextStyle(fontSize: 16, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  Future<void> _fetchNotices() async {
    try {
      final notices = await ApiService().getNotices();
      setState(() {
        _notices = notices;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }

  Future<void> _submitNotice() async {
    try {
      final name = UserCredentials().name;
      final infraCode = UserCredentials().infra_code;

      if (name == null || infraCode == null) {
        throw Exception('User credentials not found');
      }

      await ApiService().addNotice(
        subject: _titleController.text,
        description: _contentController.text,
        issuedBy: name,
        infraCode: infraCode,
      );
      await flutterLocalNotificationsPlugin.show(
        1,
        'Notice Added',
        'Your Notice has been successfully submitted.',
        NotificationDetails(
          android: AndroidNotificationDetails(
            'notice_channel',
            'Notice Notifications',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
        ),
      );

      Navigator.pop(context);
      _fetchNotices();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Notice added successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  void _showNewNoticeForm(bool isTablet) {
    _titleController.clear();
    _contentController.clear();

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.white,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.add_alert_rounded,
                        color: Colors.blue,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Text(
                        'Add New Notice',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _titleController,
                  maxLength: _maxTitleLength,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: 'Subject*',
                    prefixIcon: const Icon(Icons.title_rounded),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                    helperText: 'Enter a clear and concise subject',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Subject is required';
                    }
                    if (value.length < 5) {
                      return 'Subject must be at least 5 characters long';
                    }
                    if (value.length > _maxTitleLength) {
                      return 'Subject cannot exceed $_maxTitleLength characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _contentController,
                  maxLength: _maxDescriptionLength,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: 'Description*',
                    prefixIcon: const Icon(Icons.description_rounded),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                    helperText: 'Provide detailed information about the notice',
                    alignLabelWithHint: true,
                  ),
                  maxLines: 5,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Description is required';
                    }
                    if (value.length < 10) {
                      return 'Description must be at least 10 characters long';
                    }
                    if (value.length > _maxDescriptionLength) {
                      return 'Description cannot exceed $_maxDescriptionLength characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.close_rounded,
                        color: Colors.grey[700],
                      ),
                      label: Text(
                        'Cancel',
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: () {
                        if (_formKey.currentState?.validate() ?? false) {
                          _submitNotice();
                        }
                      },
                      icon: const Icon(Icons.send_rounded),
                      label: const Text('Post Notice'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Add a helper method to get the count for each filter
  int _getFilterCount(String filter) {
    if (filter == _selectedFilter) return _getFilteredNotices().length;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return _notices.where((notice) {
      try {
        final noticeDate = DateTime.parse(notice['apply_date'] ?? '');
        final noticeDay = DateTime(
          noticeDate.year,
          noticeDate.month,
          noticeDate.day,
        );

        switch (filter) {
          case 'All':
            return true;
          case 'Today':
            return noticeDay.isAtSameMomentAs(today);
          case 'This Week':
            final startOfWeek = today.subtract(Duration(days: today.weekday));
            final endOfWeek = startOfWeek.add(const Duration(days: 7));
            return noticeDay.isAfter(
                  startOfWeek.subtract(const Duration(days: 1)),
                ) &&
                noticeDay.isBefore(endOfWeek);
          case 'This Month':
            return noticeDate.year == now.year && noticeDate.month == now.month;
          default:
            return false;
        }
      } catch (e) {
        return false;
      }
    }).length;
  }
}
