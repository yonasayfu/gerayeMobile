import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/constants/app_constants.dart';

class StaffSchedulePage extends ConsumerStatefulWidget {
  final String? staffId;

  const StaffSchedulePage({super.key, this.staffId});

  @override
  ConsumerState<StaffSchedulePage> createState() => _StaffSchedulePageState();
}

class _StaffSchedulePageState extends ConsumerState<StaffSchedulePage> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.month;

  bool get _isMySchedule => widget.staffId == null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(_isMySchedule ? 'My Schedule' : 'Staff Schedule'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.today),
            onPressed: () {
              setState(() {
                _focusedDay = DateTime.now();
                _selectedDay = DateTime.now();
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildCalendar(context),
          const SizedBox(height: 16),
          Expanded(
            child: _buildScheduleList(context),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.all(16),
      child: TableCalendar(
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.utc(2030, 12, 31),
        focusedDay: _focusedDay,
        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
        calendarFormat: _calendarFormat,
        eventLoader: _getEventsForDay,
        startingDayOfWeek: StartingDayOfWeek.monday,
        calendarStyle: CalendarStyle(
          outsideDaysVisible: false,
          selectedDecoration: BoxDecoration(
            color: theme.colorScheme.primary,
            shape: BoxShape.circle,
          ),
          todayDecoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.5),
            shape: BoxShape.circle,
          ),
          markerDecoration: BoxDecoration(
            color: theme.colorScheme.secondary,
            shape: BoxShape.circle,
          ),
        ),
        headerStyle: HeaderStyle(
          formatButtonVisible: true,
          titleCentered: true,
          formatButtonShowsNext: false,
          formatButtonDecoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          formatButtonTextStyle: TextStyle(
            color: theme.colorScheme.onPrimary,
          ),
        ),
        onDaySelected: (selectedDay, focusedDay) {
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
          });
        },
        onFormatChanged: (format) {
          setState(() {
            _calendarFormat = format;
          });
        },
        onPageChanged: (focusedDay) {
          _focusedDay = focusedDay;
        },
      ),
    );
  }

  Widget _buildScheduleList(BuildContext context) {
    final theme = Theme.of(context);
    final events = _getEventsForDay(_selectedDay);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Schedule for ${_selectedDay.day}/${_selectedDay.month}/${_selectedDay.year}',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: events.isEmpty
              ? _buildEmptySchedule(context)
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: events.length,
                  itemBuilder: (context, index) {
                    final event = events[index];
                    return _buildScheduleItem(context, event);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildEmptySchedule(BuildContext context) {
    final theme = Theme.of(context);
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.event_available,
            size: 64,
            color: theme.colorScheme.onSurface.withOpacity(0.4),
          ),
          const SizedBox(height: 16),
          Text(
            'No appointments scheduled',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'This day is free',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleItem(BuildContext context, Map<String, dynamic> event) {
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 4,
          height: 40,
          decoration: BoxDecoration(
            color: _getEventColor(event['type']),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        title: Text(
          event['title'],
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${event['startTime']} - ${event['endTime']}'),
            if (event['patient'] != null)
              Text('Patient: ${event['patient']}'),
            if (event['location'] != null)
              Text('Location: ${event['location']}'),
          ],
        ),
        trailing: _buildEventStatusChip(context, event['status']),
        onTap: () {
          // Navigate to visit details
        },
      ),
    );
  }

  Widget _buildEventStatusChip(BuildContext context, String status) {
    Color color;
    String label;
    
    switch (status.toLowerCase()) {
      case 'scheduled':
        color = Colors.blue;
        label = 'Scheduled';
        break;
      case 'in_progress':
        color = Colors.orange;
        label = 'In Progress';
        break;
      case 'completed':
        color = Colors.green;
        label = 'Completed';
        break;
      case 'cancelled':
        color = Colors.red;
        label = 'Cancelled';
        break;
      default:
        color = Colors.grey;
        label = status;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _getEventColor(String type) {
    switch (type.toLowerCase()) {
      case 'consultation':
        return Colors.blue;
      case 'checkup':
        return Colors.green;
      case 'treatment':
        return Colors.purple;
      case 'emergency':
        return Colors.red;
      case 'follow_up':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  List<Map<String, dynamic>> _getEventsForDay(DateTime day) {
    // Mock data for demonstration
    if (isSameDay(day, DateTime.now())) {
      return [
        {
          'title': 'General Consultation',
          'startTime': '09:00',
          'endTime': '10:00',
          'patient': 'John Doe',
          'location': 'Room 101',
          'type': 'consultation',
          'status': 'scheduled',
        },
        {
          'title': 'Health Checkup',
          'startTime': '10:30',
          'endTime': '11:30',
          'patient': 'Jane Smith',
          'location': 'Room 102',
          'type': 'checkup',
          'status': 'in_progress',
        },
        {
          'title': 'Follow-up Visit',
          'startTime': '14:00',
          'endTime': '15:00',
          'patient': 'Robert Johnson',
          'location': 'Room 101',
          'type': 'follow_up',
          'status': 'scheduled',
        },
      ];
    } else if (day.weekday == DateTime.saturday || day.weekday == DateTime.sunday) {
      return []; // No appointments on weekends
    } else {
      // Random appointments for other days
      return [
        {
          'title': 'Morning Consultation',
          'startTime': '09:00',
          'endTime': '10:00',
          'patient': 'Patient ${day.day}',
          'location': 'Room 101',
          'type': 'consultation',
          'status': 'scheduled',
        },
      ];
    }
  }
}
