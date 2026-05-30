import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MaintenanceReminder extends StatelessWidget {
  final List<Map<String, dynamic>> maintenanceRecords;

  const MaintenanceReminder({
    super.key,
    required this.maintenanceRecords,
  });

  Map<String, dynamic> _calculateNextMaintenance() {
    // Handle empty or null records
    if (maintenanceRecords.isEmpty) {
      return {
        'date': null,
        'isOverdue': false,
        'hasRecords': false,
      };
    }

    try {
      // Sort records by date in descending order
      final sortedRecords = List<Map<String, dynamic>>.from(maintenanceRecords)
        ..removeWhere((record) => 
            record['date'] == null || 
            record['duration'] == null ||
            record['date'].toString().isEmpty
        )
        ..sort((a, b) => DateTime.parse(b['date']).compareTo(DateTime.parse(a['date'])));

      // If no valid records after filtering
      if (sortedRecords.isEmpty) {
        return {
          'date': null,
          'isOverdue': false,
          'hasRecords': false,
        };
      }

      final lastRecord = sortedRecords.first;
      final lastDate = DateTime.parse(lastRecord['date']);
      final duration = int.tryParse(lastRecord['duration'].toString()) ?? 0;
      
      if (duration <= 0) {
        return {
          'date': null,
          'isOverdue': false,
          'hasRecords': true,
        };
      }

      final nextDueDate = DateTime(lastDate.year, lastDate.month + duration, lastDate.day);
      final isOverdue = nextDueDate.isBefore(DateTime.now());

      return {
        'date': nextDueDate,
        'isOverdue': isOverdue,
        'hasRecords': true,
      };
    } catch (e) {
      return {
        'date': null,
        'isOverdue': false,
        'hasRecords': false,
        'error': e.toString(),
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    final nextMaintenance = _calculateNextMaintenance();
    final isTablet = MediaQuery.of(context).size.width > 600;
    final nextDate = nextMaintenance['date'] as DateTime?;
    final isOverdue = nextMaintenance['isOverdue'] as bool;
    final hasRecords = nextMaintenance['hasRecords'] as bool;
    final error = nextMaintenance['error'] as String?;

    if (error != null) {
      return Container(
        margin: EdgeInsets.all(isTablet ? 24 : 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.orange[400]!,
              Colors.orange[300]!,
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.orange[300]!.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.warning_amber_rounded,
                color: Colors.white,
                size: isTablet ? 24 : 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Unable to calculate next maintenance date',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (!hasRecords || nextDate == null) {
      return Container(
        margin: EdgeInsets.all(isTablet ? 24 : 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).primaryColor.withOpacity(0.7),
              Theme.of(context).primaryColor.withOpacity(0.5),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).primaryColor.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.calendar_today_outlined,
                color: Colors.white,
                size: isTablet ? 24 : 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'No Maintenance Schedule',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Add a maintenance record to see your next due date',
                    style: TextStyle(
                      fontSize: isTablet ? 14 : 12,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                  
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: EdgeInsets.all(isTablet ? 24 : 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            isOverdue ? Colors.red[400]! : Theme.of(context).primaryColor,
            isOverdue ? Colors.red[300]! : Theme.of(context).primaryColor.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (isOverdue ? Colors.red[300]! : Theme.of(context).primaryColor)
                .withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isOverdue ? Icons.warning_rounded : Icons.calendar_month_rounded,
                  color: Colors.white,
                  size: isTablet ? 24 : 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isOverdue ? 'Maintenance Overdue' : 'Next Maintenance Due',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isTablet ? 18 : 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('dd MMMM yyyy').format(nextDate),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: isTablet ? 14 : 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _getRemainingDays(nextDate),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          if (isOverdue) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.white,
                    size: isTablet ? 20 : 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Please schedule your maintenance as soon as possible',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isTablet ? 12 : 10,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _getRemainingDays(DateTime nextDate) {
    final today = DateTime.now();
    final difference = nextDate.difference(today).inDays;

    if (difference < 0) {
      return '${difference.abs()} days overdue';
    } else if (difference == 0) {
      return 'Due today';
    } else {
      return 'In $difference days';
    }
  }
}