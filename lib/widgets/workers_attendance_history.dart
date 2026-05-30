import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

class WorkerAttendanceHistory extends StatefulWidget {
  final String workerId;
  final String workerName;

  const WorkerAttendanceHistory({
    super.key,
    required this.workerId,
    required this.workerName,
  });

  @override
  State<WorkerAttendanceHistory> createState() => _WorkerAttendanceHistoryState();
}

class _WorkerAttendanceHistoryState extends State<WorkerAttendanceHistory> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<Map<String, dynamic>>> _events = {};

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    // Load the attendance data when the widget initializes
    _loadAttendanceData();
  }

  Future<void> _loadAttendanceData() async {
    try {
      final historyData = await ApiService().getWorkerAttendanceHistory(widget.workerId);
      if (mounted) {
        setState(() {
          _events = {};
          for (var record in historyData) {
            final date = DateTime.parse(record['date']);
            final normalizedDate = DateTime(date.year, date.month, date.day);
            if (_events.containsKey(normalizedDate)) {
              _events[normalizedDate]!.add(record);
            } else {
              _events[normalizedDate] = [record];
            }
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading attendance data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Attendance Calendar',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    widget.workerName,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: ApiService().getWorkerAttendanceHistory(widget.workerId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (snapshot.hasError) {
                return _buildErrorWidget(snapshot.error.toString());
              }

              final historyData = snapshot.data ?? [];
              
              if (historyData.isEmpty) {
                return _buildEmptyStateWidget();
              }

              // Convert history data to events map, preserving multiple entries
              _events = {};
              for (var record in historyData) {
                final date = DateTime.parse(record['date']);
                final normalizedDate = DateTime(date.year, date.month, date.day);
                
                if (_events.containsKey(normalizedDate)) {
                  _events[normalizedDate]!.add(record);
                } else {
                  _events[normalizedDate] = [record];
                }
                
                // Sort entries by check-in time
                _events[normalizedDate]!.sort((a, b) {
                  final aTime = a['check_in'] ?? '';
                  final bTime = b['check_in'] ?? '';
                  return aTime.compareTo(bTime);
                });
              }

              return Column(
                children: [
                  _buildCalendar(),
                  const SizedBox(height: 20),
                  if (_selectedDay != null)
                    Builder(
                      builder: (context) {
                        final normalizedSelectedDay = DateTime(
                          _selectedDay!.year,
                          _selectedDay!.month,
                          _selectedDay!.day,
                        );
                        final selectedDayEvents = _events[normalizedSelectedDay];
                        
                        if (selectedDayEvents != null && selectedDayEvents.isNotEmpty) {
                          return _buildSelectedDayDetails(selectedDayEvents);
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TableCalendar(
        firstDay: DateTime.now().subtract(const Duration(days: 365)),
        lastDay: DateTime.now(),
        focusedDay: _focusedDay,
        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
        calendarFormat: CalendarFormat.month,
        startingDayOfWeek: StartingDayOfWeek.monday,
        eventLoader: (day) {
          final normalizedDay = DateTime(day.year, day.month, day.day);
          return _events[normalizedDay] ?? [];
        },
        calendarStyle: CalendarStyle(
          outsideDaysVisible: false,
          weekendTextStyle: TextStyle(color: Colors.grey[600]),
          holidayTextStyle: TextStyle(color: Colors.grey[600]),
          markerSize: 6,
          markerDecoration: BoxDecoration(
            color: Theme.of(context).primaryColor,
            shape: BoxShape.circle,
          ),
          markersMaxCount: 4,
          markerMargin: const EdgeInsets.symmetric(horizontal: 0.3),
          markersAlignment: Alignment.bottomCenter,
          selectedDecoration: BoxDecoration(
            color: Theme.of(context).primaryColor,
            shape: BoxShape.circle,
          ),
          todayDecoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.3),
            shape: BoxShape.circle,
          ),
          selectedTextStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          todayTextStyle: TextStyle(
            color: Theme.of(context).primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        headerStyle: HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
          titleTextStyle: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
          leftChevronIcon: Icon(
            Icons.chevron_left,
            color: Theme.of(context).primaryColor,
          ),
          rightChevronIcon: Icon(
            Icons.chevron_right,
            color: Theme.of(context).primaryColor,
          ),
        ),
        onDaySelected: (selectedDay, focusedDay) {
          setState(() {
            _selectedDay = DateTime(selectedDay.year, selectedDay.month, selectedDay.day);
            _focusedDay = focusedDay;
          });
        },
      ),
    );
  }

  Widget _buildSelectedDayDetails(List<Map<String, dynamic>> records) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('EEEE, MMMM d, yyyy').format(_selectedDay!),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${records.length} ${records.length == 1 ? 'Entry' : 'Entries'}',
                  style: TextStyle(
                    color: Theme.of(context).primaryColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: records.length,
            separatorBuilder: (context, index) => const Divider(height: 24),
            itemBuilder: (context, index) {
              final record = records[index];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (records.length > 1)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Entry ${index + 1}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTimeCard(
                          'Check In',
                          record['check_in'] ?? 'N/A',
                          Icons.login_rounded,
                          Colors.green,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTimeCard(
                          'Check Out',
                          record['check_out'] ?? 'N/A',
                          Icons.logout_rounded,
                          Colors.orange,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(String error) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Error: $error',
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyStateWidget() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.calendar_today,
            size: 48,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 8),
          Text(
            'No attendance records available',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeCard(String label, String time, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: color,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            time,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

}