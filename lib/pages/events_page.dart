import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:neww/main.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_drawer.dart';
import '../services/api_service.dart';
import '../user_credentials.dart';
import 'package:intl/intl.dart';

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;
  List<Map<String, dynamic>> _events = [];
  bool _isLoading = true;
  String _error = '';

  String _getStatusLabel(String status) {
    switch (status) {
      case '1':
        return 'Pending';
      case '2':
        return 'Accepted';
      case '3':
        return 'Declined';
      default:
        return 'Unknown';
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case '1':
        return Colors.orange;
      case '2':
        return Colors.green;
      case '3':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  void initState() {
    super.initState();
    _initializeTabController();
    _fetchEvents();
  }

  void _initializeTabController() {
    _tabController = TabController(length: 3, vsync: this);
    _tabController?.addListener(() {
      if (!_tabController!.indexIsChanging) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  Future<void> _fetchEvents() async {
    try {
      setState(() {
        _isLoading = true;
        _error = '';
      });

      final events = await ApiService().getEvents(
        UserCredentials().infra_code ?? '',
      );
      setState(() {
        _events = events;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> _getFilteredEvents(String status) {
    // Filter events by status
    final filteredEvents =
        _events.where((event) => event['status'].toString() == status).toList();

    // Sort events by date and time
    filteredEvents.sort((a, b) {
      try {
        // Safely parse dates
        DateTime? aDate;
        DateTime? bDate;

        try {
          aDate = DateTime.parse(a['date'] ?? '');
        } catch (e) {
          print('Error parsing date a: ${a['date']}');
        }

        try {
          bDate = DateTime.parse(b['date'] ?? '');
        } catch (e) {
          print('Error parsing date b: ${b['date']}');
        }

        // If either date is invalid, sort by raw string comparison
        if (aDate == null || bDate == null) {
          return (b['date'] ?? '').compareTo(a['date'] ?? '');
        }

        // If dates are different, sort by date
        if (aDate != bDate) {
          return bDate.compareTo(aDate); // Most recent first
        }

        // If dates are same, sort by time
        final aTime = a['time'] ?? '';
        final bTime = b['time'] ?? '';
        return bTime.compareTo(aTime);
      } catch (e) {
        print('Error sorting events: $e');
        return 0; // Keep original order if error occurs
      }
    });

    return filteredEvents;
  }

  String _formatTime(String time) {
    try {
      // First try parsing 24-hour format
      final parsedTime = DateFormat('HH:mm').parse(time);
      return DateFormat(
        'h:mm a',
      ).format(parsedTime); // Convert to 12-hour format with AM/PM
    } catch (e) {
      try {
        // If 24-hour format fails, try parsing 12-hour format
        final parsedTime = DateFormat('h:mm a').parse(time);
        return DateFormat('h:mm a').format(parsedTime);
      } catch (e) {
        // If both parsing attempts fail, return the original time
        return time;
      }
    }
  }

  String _formatDate(String date) {
    try {
      final parsedDate = DateTime.parse(date);
      return DateFormat(
        'MMM d, yyyy',
      ).format(parsedDate); // Format as "Jan 1, 2024"
    } catch (e) {
      return date;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_tabController == null) {
      _initializeTabController();
    }

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Events',
        bottom: TabBar(
          controller: _tabController!,
          tabs: const [
            Tab(text: 'Pending'),
            Tab(text: 'Accepted'),
            Tab(text: 'Declined'),
          ],
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
        ),
      ),
      drawer: const CustomDrawer(),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _error.isNotEmpty
              ? _buildErrorState()
              : TabBarView(
                controller: _tabController!,
                children: [
                  _buildEventList('1'),
                  _buildEventList('2'),
                  _buildEventList('3'),
                ],
              ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showNewEventForm,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Event'),
        elevation: 4,
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildEventList(String status) {
    final filteredEvents = _getFilteredEvents(status);
    if (filteredEvents.isEmpty) {
      return _buildEmptyState(status);
    }

    return RefreshIndicator(
      onRefresh: _fetchEvents,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildCalendarHeader(),
          const SizedBox(height: 20),
          _buildEventStats(status, filteredEvents.length),
          const SizedBox(height: 16),
          ...filteredEvents.map((event) => _buildEventCard(event)),
        ],
      ),
    );
  }

  Widget _buildCalendarHeader() {
    final now = DateTime.now();
    final days = List.generate(7, (index) {
      final date = now.add(Duration(days: index));
      return date;
    });

    return Container(
      height: 100,
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: days.length,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemBuilder: (context, index) {
          final date = days[index];
          final isToday = date.day == now.day;
          return Container(
            width: 60,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color:
                  isToday ? Theme.of(context).primaryColor : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  DateFormat('EEE').format(date),
                  style: TextStyle(
                    color: isToday ? Colors.white : Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  date.day.toString(),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isToday ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEventStats(String status, int count) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _getStatusColor(status).withOpacity(0.8),
            _getStatusColor(status).withOpacity(0.6),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              status == '2'
                  ? Icons.check_circle_rounded
                  : status == '3'
                  ? Icons.cancel_rounded
                  : Icons.pending_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_getStatusLabel(status)} Events',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '$count total',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEventCard(Map<String, dynamic> event) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: _getStatusColor(event['status'].toString()).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showEventDetails(event),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildEventTimeIndicator(event),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event['event_name'] ?? '',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          event['category'] ?? '',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildEventInfo(event),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEventTimeIndicator(Map<String, dynamic> event) {
    final time = _formatTime(event['time'] ?? '');
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _getStatusColor(event['status'].toString()).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            time.split(' ')[0], // Hour
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: _getStatusColor(event['status'].toString()),
            ),
          ),
          Text(
            time.split(' ')[1], // AM/PM
            style: TextStyle(
              fontSize: 12,
              color: _getStatusColor(event['status'].toString()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventInfo(Map<String, dynamic> event) {
    return Row(
      children: [
        Icon(Icons.location_on_rounded, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            event['place'] ?? '',
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Container(
          margin: const EdgeInsets.only(left: 8),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _getStatusColor(event['status'].toString()).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '${event['duration']} hrs',
            style: TextStyle(
              color: _getStatusColor(event['status'].toString()),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String status) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: _getStatusColor(status).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              status == '2'
                  ? Icons.check_circle_rounded
                  : status == '3'
                  ? Icons.cancel_rounded
                  : Icons.pending_rounded,
              size: 48,
              color: _getStatusColor(status),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No ${_getStatusLabel(status).toLowerCase()} events',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: _getStatusColor(status),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap + to create a new event',
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(_error, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _fetchEvents,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEventDetails(Map<String, dynamic> event) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            contentPadding: EdgeInsets.zero,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _getStatusColor(event['status'].toString()).withOpacity(0.1),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        event['status'].toString() == '2'
                            ? Icons.check_circle_rounded
                            : event['status'].toString() == '3'
                            ? Icons.cancel_rounded
                            : Icons.pending_rounded,
                        color: _getStatusColor(event['status'].toString()),
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event['event_name'] ?? '',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _getStatusColor(
                                  event['status'].toString(),
                                ).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                _getStatusLabel(event['status'].toString()),
                                style: TextStyle(
                                  color: _getStatusColor(event['status'].toString()),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow('Organizer', event['organizer'] ?? ''),
                      _buildDetailRow('Flat No', event['flat_no'] ?? ''),
                      _buildDetailRow('Date', _formatDate(event['date'] ?? '')),
                      _buildDetailRow('Time', _formatTime(event['time'] ?? '')),
                      _buildDetailRow('Duration', '${event['duration']} hours'),
                      _buildDetailRow('Place', event['place'] ?? ''),
                      _buildDetailRow('Category', event['category'] ?? ''),
                      const SizedBox(height: 16),
                      const Text(
                        'Description',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        event['description'] ?? '',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Close'),
                    ),
                  ),
                  if (event['status'].toString() == '1' &&
                      UserCredentials().role == '1') ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          try {
                            await ApiService().updateEventStatus(
                              event['id'].toString(),
                              '2',
                            );
                            Navigator.pop(context);
                            _fetchEvents();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Event accepted successfully'),
                                backgroundColor: Colors.green,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(8),
                                  ),
                                ),
                              ),
                            );
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(e.toString()),
                                backgroundColor: Colors.red,
                                behavior: SnackBarBehavior.floating,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(8),
                                  ),
                                ),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Accept'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          try {
                            await ApiService().updateEventStatus(
                              event['id'].toString(),
                              '3',
                            );
                            Navigator.pop(context);
                            _fetchEvents();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Event declined successfully'),
                                backgroundColor: Colors.red,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(8),
                                  ),
                                ),
                              ),
                            );
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(e.toString()),
                                backgroundColor: Colors.red,
                                behavior: SnackBarBehavior.floating,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(8),
                                  ),
                                ),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Decline'),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  void _showNewEventForm() {
    final formKey = GlobalKey<FormState>();
    final eventNameController = TextEditingController();
    final descriptionController = TextEditingController();
    final dateController = TextEditingController();
    final timeController = TextEditingController();
    final placeController = TextEditingController();
    final categoryController = TextEditingController();
    final durationController = TextEditingController();
    
    // Predefined categories
    final categories = [
      'Religious',
      'Sports',
      'Festival',
      'Private',
      'Society Work',
      'Others'
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.event_rounded,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(width: 8),
            const Text('New Event'),
          ],
        ),
        content: SingleChildScrollView(
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            padding: const EdgeInsets.all(16),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: eventNameController,
                    decoration: InputDecoration(
                      labelText: 'Event Name*',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.event),
                      helperText: '3-50 characters',
                    ),
                    validator: _validateEventName,
                    maxLength: 50,
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: descriptionController,
                    decoration: InputDecoration(
                      labelText: 'Description*',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.description),
                      helperText: '10-500 characters',
                    ),
                    validator: _validateDescription,
                    maxLength: 500,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: dateController,
                    decoration: InputDecoration(
                      labelText: 'Date*',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.calendar_today),
                      helperText: 'Select future date',
                    ),
                    validator: _validateDate,
                    readOnly: true,
                    onTap: () async {
                      FocusScope.of(context).requestFocus(FocusNode());
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null) {
                        dateController.text = date.toString().split(' ')[0];
                      }
                    },
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: timeController,
                    decoration: InputDecoration(
                      labelText: 'Time*',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.access_time),
                      helperText: '24-hour format (HH:mm)',
                    ),
                    validator: _validateTime,
                    readOnly: true,
                    onTap: () async {
                      FocusScope.of(context).requestFocus(FocusNode());
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.now(),
                      );
                      if (time != null) {
                        final hour = time.hour.toString().padLeft(2, '0');
                        final minute = time.minute.toString().padLeft(2, '0');
                        timeController.text = '$hour:$minute';
                      }
                    },
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: durationController,
                    decoration: InputDecoration(
                      labelText: 'Duration (hours)*',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.timer),
                      helperText: '1-24 hours',
                    ),
                    validator: _validateDuration,
                    keyboardType: TextInputType.number,
                    maxLength: 2,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: placeController,
                    decoration: InputDecoration(
                      labelText: 'Place*',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.place),
                      helperText: '3-100 characters',
                    ),
                    validator: _validatePlace,
                    maxLength: 100,
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    value: categoryController.text.isEmpty ? null : categoryController.text,
                    decoration: InputDecoration(
                      labelText: 'Category*',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.category),
                    ),
                    items: categories.map((String category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (String? value) {
                      categoryController.text = value ?? '';
                    },
                    validator: (value) => value == null ? 'Required' : null,
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState?.validate() ?? false) {
                      try {
                        await ApiService().createEvent({
                          'event_name': eventNameController.text,
                          'description': descriptionController.text,
                          'date': dateController.text,
                          'time': timeController.text,
                          'duration': durationController.text,
                          'place': placeController.text,
                          'category': categoryController.text,
                          'user_id': UserCredentials().user_id,
                          'infra_code': UserCredentials().infra_code,
                          'status': '1',
                        });

                        await flutterLocalNotificationsPlugin.show(
                          1,
                          'Event Added',
                          'Your Event has been successfully submitted.',
                          NotificationDetails(
                          android: AndroidNotificationDetails(
                            'event_channel',
                            'Event Notifications',
                            importance: Importance.high,
                            priority: Priority.high,
                            icon: '@mipmap/ic_launcher',
                            ),
                          ),
                        );

                        Navigator.pop(context);
                        _fetchEvents();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Event created successfully'),
                            backgroundColor: Colors.green,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(8),
                              ),
                            ),
                          ),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(e.toString()),
                            backgroundColor: Colors.red,
                            behavior: SnackBarBehavior.floating,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(8),
                              ),
                            ),
                          ),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Create'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String? _validateEventName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Event name is required';
    }
    if (value.length < 3) {
      return 'Event name must be at least 3 characters long';
    }
    if (value.length > 50) {
      return 'Event name cannot exceed 50 characters';
    }
    return null;
  }

  String? _validateDescription(String? value) {
    if (value == null || value.isEmpty) {
      return 'Description is required';
    }
    if (value.length < 10) {
      return 'Description must be at least 10 characters long';
    }
    if (value.length > 500) {
      return 'Description cannot exceed 500 characters';
    }
    return null;
  }

  String? _validateDate(String? value) {
    if (value == null || value.isEmpty) {
      return 'Date is required';
    }
    try {
      final date = DateTime.parse(value);
      if (date.isBefore(DateTime.now().subtract(const Duration(days: 1)))) {
        return 'Cannot select past dates';
      }
    } catch (e) {
      return 'Invalid date format';
    }
    return null;
  }

  String? _validateTime(String? value) {
    if (value == null || value.isEmpty) {
      return 'Time is required';
    }
    final timeRegex = RegExp(r'^([01]?[0-9]|2[0-3]):[0-5][0-9]$');
    if (!timeRegex.hasMatch(value)) {
      return 'Invalid time format (HH:mm)';
    }
    return null;
  }

  String? _validateDuration(String? value) {
    if (value == null || value.isEmpty) {
      return 'Duration is required';
    }
    final duration = int.tryParse(value);
    if (duration == null) {
      return 'Please enter a valid number';
    }
    if (duration <= 0) {
      return 'Duration must be greater than 0';
    }
    if (duration > 24) {
      return 'Duration cannot exceed 24 hours';
    }
    return null;
  }

  String? _validatePlace(String? value) {
    if (value == null || value.isEmpty) {
      return 'Place is required';
    }
    if (value.length < 3) {
      return 'Place must be at least 3 characters long';
    }
    if (value.length > 100) {
      return 'Place cannot exceed 100 characters';
    }
    return null;
  }
}
