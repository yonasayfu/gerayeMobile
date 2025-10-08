import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../providers/auth_provider.dart';
import '../../providers/staff_schedule_provider.dart';
import '../../../data/models/visit_service_model.dart';
import '../../../core/constants/app_constants.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';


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
  Map<DateTime, List<VisitServiceModel>> _eventsByDay = {};

  bool get _isMySchedule => widget.staffId == null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentUser = ref.watch(authProvider).user;
    final staffId = widget.staffId != null
        ? int.tryParse(widget.staffId!)
        : currentUser?.staff?.id;

    final firstDay = DateTime(_focusedDay.year, _focusedDay.month, 1);
    final lastDay = DateTime(_focusedDay.year, _focusedDay.month + 1, 0);
    StaffScheduleState scheduleState = const StaffScheduleState();
    StaffScheduleRequest? request;

    if (staffId != null) {
      request = StaffScheduleRequest(
        staffId: staffId,
        start: firstDay,
        end: lastDay,
      );
      scheduleState = ref.watch(staffScheduleProvider(request));
      _eventsByDay = scheduleState.eventsByDay;
    } else {
      _eventsByDay = {};
    }
    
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
            child: _buildScheduleList(
              context,
              scheduleState,
              request,
            ),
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
        eventLoader: _eventsForDay,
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

  Widget _buildScheduleList(
    BuildContext context,
    StaffScheduleState scheduleState,
    StaffScheduleRequest? request,
  ) {
    final theme = Theme.of(context);
    final events = _eventsForDay(_selectedDay);

    if (scheduleState.isLoading && events.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (request == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'No staff information available for this schedule.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
        ),
      );
    }

    if (scheduleState.error != null && events.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 40, color: theme.colorScheme.error),
              const SizedBox(height: 12),
              Text(
                scheduleState.error!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () => ref
                    .read(staffScheduleProvider(request).notifier)
                    .reload(),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            DateFormat('MMMM d, yyyy').format(_selectedDay),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              await ref
                  .read(staffScheduleProvider(request).notifier)
                  .reload();
            },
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

  Widget _buildScheduleItem(BuildContext context, VisitServiceModel visit) {
    final theme = Theme.of(context);
    final start = _visitStartDateTime(visit)?.toLocal();
    final end = _visitEndDateTime(visit)?.toLocal();
    final timeRange = _formatTimeRange(start, end);
    final location = (visit.visitLocation ?? '').trim().isEmpty
        ? null
        : visit.visitLocation!.trim();
    final cost = visit.totalCost;
    final paid = visit.paidAmount;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 4,
          height: 48,
          decoration: BoxDecoration(
            color: _getEventColor(visit.serviceType),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        title: Text(
          visit.patientName.isNotEmpty ? visit.patientName : visit.serviceName,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(timeRange),
            if (visit.staffName.isNotEmpty)
              Text('Assigned to ${visit.staffName}'),
            if (location != null) ...[
              Text(location),
              FutureBuilder<double?>(
                future: _computeDistance(visit),
                builder: (context, snapshot) {
                  final distance = snapshot.data;
                  if (distance == null) {
                    return const SizedBox.shrink();
                  }
                  return Text(
                    '${distance.toStringAsFixed(1)} km away',
                    style: theme.textTheme.bodySmall,
                  );
                },
              ),
            ],
            if (cost != null)
              Text(
                _formatCost(cost, paid),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
        trailing: Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _buildEventStatusChip(context, visit.status),
            IconButton(
              icon: const Icon(Icons.map_outlined),
              tooltip: 'Open in maps',
              onPressed: () => _openMap(visit),
            ),
          ],
        ),
        onTap: () {
          // TODO: Navigate to visit detail once route is available
        },
      ),
    );
  }

  Widget _buildEventStatusChip(BuildContext context, String? status) {
    Color color;
    String label;
    
    if (status == null || status.isEmpty) {
      return const SizedBox.shrink();
    }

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


  DateTime? _visitStartDateTime(VisitServiceModel visit) {
    try {
      final start = visit.actualStartTime ?? visit.scheduledStartTime ?? '00:00:00';
      return DateTime.parse('${visit.visitDate}T$start');
    } catch (_) {
      return null;
    }
  }

  DateTime? _visitEndDateTime(VisitServiceModel visit) {
    try {
      final end = visit.actualEndTime ?? visit.scheduledEndTime ?? '00:00:00';
      return DateTime.parse('${visit.visitDate}T$end');
    } catch (_) {
      return null;
    }
  }

  String _formatTimeRange(DateTime? start, DateTime? end) {
    final formatter = DateFormat('MMM d • h:mm a');
    if (start == null && end == null) {
      return 'No scheduled time';
    }
    if (start != null && end != null) {
      return '${formatter.format(start)} - ${DateFormat('h:mm a').format(end)}';
    }
    return start != null
        ? formatter.format(start)
        : formatter.format(end!);
  }

  Future<double?> _computeDistance(VisitServiceModel visit) async {
    final coords = _parseCoordinates(visit.gpsCoordinates);
    if (coords == null) {
      return null;
    }
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return null;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
      final distance = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        coords[0],
        coords[1],
      );
      return distance / 1000;
    } catch (_) {
      return null;
    }
  }

  String _formatCost(double total, double? paid) {
    final formatter = NumberFormat.simpleCurrency();
    final paidAmount = paid ?? 0;
    final balance = (total - paidAmount).clamp(0, double.infinity);
    if (balance <= 0.01) {
      return 'Paid ${formatter.format(total)}';
    }
    return 'Amount due ${formatter.format(balance)} (Total ${formatter.format(total)})';
  }

  void _openMap(VisitServiceModel visit) async {
    final coords = _parseCoordinates(visit.gpsCoordinates);
    Uri? uri;
    if (coords != null) {
      uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=${coords[0]},${coords[1]}');
    } else if ((visit.visitLocation ?? '').isNotEmpty) {
      final query = Uri.encodeComponent(visit.visitLocation!);
      uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
    }
    if (uri != null) {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        _showSnackBar('Unable to launch maps');
      }
    } else {
      _showSnackBar('No location information available');
    }
  }

  List<double>? _parseCoordinates(String? coordinates) {
    if (coordinates == null || coordinates.isEmpty) {
      return null;
    }
    final parts = coordinates.split(',');
    if (parts.length < 2) {
      return null;
    }
    final lat = double.tryParse(parts[0].trim());
    final lng = double.tryParse(parts[1].trim());
    if (lat == null || lng == null) {
      return null;
    }
    return [lat, lng];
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

  List<VisitServiceModel> _eventsForDay(DateTime day) {
    final key = DateTime(day.year, day.month, day.day);
    return _eventsByDay[key] ?? const [];
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
