import 'package:flutter/material.dart';
import '../../../data/models/visit_service_model.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/database/database_service.dart';
import '../../../core/di/injection.dart';
import '../../../core/utils/responsive_utils.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';

class VisitCard extends StatelessWidget {
  static final Map<String, Future<_VisitLocationContext?>> _locationContextCache = {};

  final VisitServiceModel visit;
  final VoidCallback? onTap;
  final VoidCallback? onCheckIn;
  final VoidCallback? onCheckOut;
  final VoidCallback? onComplete;
  final VoidCallback? onCancel;
  final bool showActions;
  final bool isCompact;
  final Future<_VisitLocationContext?> _locationContextFuture;

  VisitCard({
    super.key,
    required this.visit,
    this.onTap,
    this.onCheckIn,
    this.onCheckOut,
    this.onComplete,
    this.onCancel,
    this.showActions = true,
    this.isCompact = false,
  }) : _locationContextFuture = _locationContextCache.putIfAbsent(
          _cacheKeyFor(visit),
          () => _buildLocationContext(visit).catchError(
            (error, stackTrace) {
              _locationContextCache.remove(_cacheKeyFor(visit));
              throw error;
            },
          ),
        );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    // Use responsive utilities
    final isCompact = ResponsiveUtils.isSmallScreen(context) ? this.isCompact : false;
    final padding = ResponsiveUtils.getPadding(context);
    final iconSize = ResponsiveUtils.getIconSize(context);
    final scheduleContext = _resolveScheduleContext();
    final checkInDisplay = _formatTimeLabel(visit.checkInTime);
    final checkOutDisplay = _formatTimeLabel(visit.checkOutTime);

    return Card(
      margin: EdgeInsets.symmetric(
        horizontal: isCompact ? 8 : padding,
        vertical: isCompact ? 4 : 8,
      ),
      // Use appropriate card decoration based on theme
      color: isDarkMode ? const Color(0xFF1E1E1E) : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
        child: Padding(
          padding: EdgeInsets.all(isCompact ? 12 : padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with patient info and status
              Row(
                children: [
                  // Service type icon with responsive size
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getServiceTypeColor(visit.serviceType).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getServiceTypeIcon(visit.serviceType),
                      color: _getServiceTypeColor(visit.serviceType),
                      size: isCompact ? 16 : iconSize * 0.75,
                    ),
                  ),
                  
                  SizedBox(width: ResponsiveUtils.getSpacing(context, small: 8, medium: 12, large: 16)),
                  
                  // Visit Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          visit.patientName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            // Ensure text is visible in both light and dark modes
                            color: isDarkMode ? Colors.white : theme.textTheme.titleMedium?.color,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        
                        SizedBox(height: ResponsiveUtils.getSpacing(context, small: 2, medium: 4, large: 6)),
                        Text(
                          visit.serviceName,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: isDarkMode 
                                ? theme.textTheme.bodyMedium?.color?.withOpacity(0.7)
                                : theme.colorScheme.onSurface.withOpacity(0.7),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  
                  // Status and priority indicators
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _buildStatusChip(context, isDarkMode),
                      // Pending sync indicator for offline actions
                      FutureBuilder<List<Map<String, dynamic>>>(
                        future: getIt<DatabaseService>().query(
                          'sync_queue',
                          where: 'table_name = ? AND record_id = ?',
                          whereArgs: ['visit_actions', visit.id],
                          limit: 1,
                        ),
                        builder: (context, snapshot) {
                          final hasPending = (snapshot.data?.isNotEmpty ?? false);
                          if (!hasPending) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.sync, size: 14, color: isDarkMode ? Colors.orange.shade300 : Colors.orange),
                                SizedBox(width: 4),
                                Text(
                                  'Pending sync', 
                                  style: TextStyle(
                                    fontSize: 10, 
                                    color: isDarkMode ? Colors.orange.shade300 : Colors.orange
                                  )
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      if (visit.isHighPriority || visit.isUrgent || visit.isEmergency) ...[
                        SizedBox(height: ResponsiveUtils.getSpacing(context, small: 2, medium: 4, large: 6)),
                        _buildPriorityChip(context, isDarkMode),
                      ],
                    ],
                  ),
                ],
              ),

              if (!isCompact) ...[
                SizedBox(height: ResponsiveUtils.getSpacing(context, small: 8, medium: 12, large: 16)),

                // Visit schedule details
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.schedule_outlined,
                      size: iconSize * 0.6,
                      color: isDarkMode
                          ? theme.colorScheme.onSurface.withOpacity(0.7)
                          : theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                    SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            scheduleContext.primaryLabel,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isDarkMode
                                  ? theme.textTheme.bodySmall?.color?.withOpacity(0.75)
                                  : theme.colorScheme.onSurface.withOpacity(0.7),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (scheduleContext.secondaryLabel != null) ...[
                            SizedBox(height: 2),
                            Text(
                              scheduleContext.secondaryLabel!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: isDarkMode
                                    ? theme.textTheme.bodySmall?.color?.withOpacity(0.6)
                                    : theme.colorScheme.onSurface.withOpacity(0.6),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: ResponsiveUtils.getSpacing(context, small: 6, medium: 8, large: 12)),

                // Duration row
                Row(
                  children: [
                    Icon(
                      Icons.timer_outlined,
                      size: iconSize * 0.6,
                      color: isDarkMode
                          ? theme.colorScheme.onSurface.withOpacity(0.7)
                          : theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                    SizedBox(width: 4),
                    Text(
                      scheduleContext.durationLabel,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isDarkMode
                            ? theme.textTheme.bodySmall?.color?.withOpacity(0.7)
                            : theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),

                if (visit.staffName.isNotEmpty) ...[
                  SizedBox(height: ResponsiveUtils.getSpacing(context, small: 6, medium: 8, large: 12)),
                  Row(
                    children: [
                      Icon(
                        Icons.person_outlined,
                        size: iconSize * 0.6,
                        color: isDarkMode 
                            ? theme.colorScheme.onSurface.withOpacity(0.7)
                            : theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Assigned to: ${visit.staffName}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isDarkMode 
                              ? theme.textTheme.bodySmall?.color?.withOpacity(0.7)
                              : theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ],

                if (_hasLocationData()) ...[
                  SizedBox(height: ResponsiveUtils.getSpacing(context, small: 6, medium: 8, large: 12)),
                  _buildLocationRow(context, iconSize, isDarkMode),
                ],
                
                // Check-in/out status
                if (visit.isCheckedIn || visit.isCheckedOut) ...[
                  SizedBox(height: ResponsiveUtils.getSpacing(context, small: 6, medium: 8, large: 12)),
                  Row(
                    children: [
                      if (visit.isCheckedIn) ...[
                        Icon(
                          Icons.login,
                          size: iconSize * 0.6,
                          color: isDarkMode ? Colors.green.shade300 : Colors.green,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Checked in: ${checkInDisplay ?? visit.checkInTime ?? '-'}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isDarkMode ? Colors.green.shade300 : Colors.green,
                          ),
                        ),
                      ],
                      
                      if (visit.isCheckedOut) ...[
                        if (visit.isCheckedIn) SizedBox(width: ResponsiveUtils.getSpacing(context, small: 8, medium: 12, large: 16)),
                        Icon(
                          Icons.logout,
                          size: iconSize * 0.6,
                          color: isDarkMode ? Colors.blue.shade300 : Colors.blue,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Checked out: ${checkOutDisplay ?? visit.checkOutTime ?? '-'}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isDarkMode ? Colors.blue.shade300 : Colors.blue,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
                
                // Action buttons
                if (showActions && _shouldShowActions()) ...[
                  SizedBox(height: ResponsiveUtils.getSpacing(context, small: 10, medium: 12, large: 16)),
                  Row(
                    children: [
                      if (visit.isScheduled && !visit.isCheckedIn && onCheckIn != null) ...[
                        _buildActionButton(
                          context,
                          Icons.login,
                          'Check In',
                          onCheckIn!,
                          color: isDarkMode ? Colors.green.shade300 : Colors.green,
                          isDarkMode: isDarkMode,
                        ),
                        SizedBox(width: 8),
                      ],
                      
                      if (visit.isCheckedIn && !visit.isCheckedOut && onCheckOut != null) ...[
                        _buildActionButton(
                          context,
                          Icons.logout,
                          'Check Out',
                          onCheckOut!,
                          color: isDarkMode ? Colors.blue.shade300 : Colors.blue,
                          isDarkMode: isDarkMode,
                        ),
                        SizedBox(width: 8),
                      ],
                      
                      if (visit.isInProgress && onComplete != null) ...[
                        _buildActionButton(
                          context,
                          Icons.check_circle_outline,
                          'Complete',
                          onComplete!,
                          color: isDarkMode ? Colors.green.shade300 : Colors.green,
                          isDarkMode: isDarkMode,
                        ),
                        SizedBox(width: 8),
                      ],
                      
                      const Spacer(),
                      
                      if ((visit.isScheduled || visit.isInProgress) && onCancel != null)
                        _buildActionButton(
                          context,
                          Icons.cancel_outlined,
                          'Cancel',
                          onCancel!,
                          color: isDarkMode ? Colors.red.shade300 : Colors.red,
                          isOutlined: true,
                          isDarkMode: isDarkMode,
                        ),
                    ],
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context, bool isDarkMode) {
    final theme = Theme.of(context);
    Color color;
    Color textColor;
    
    switch (visit.statusKey) {
      case 'scheduled':
        color = isDarkMode ? Colors.blue.shade300 : Colors.blue;
        textColor = isDarkMode ? Colors.blue.shade900 : Colors.white;
        break;
      case 'in_progress':
        color = isDarkMode ? Colors.orange.shade300 : Colors.orange;
        textColor = isDarkMode ? Colors.orange.shade900 : Colors.white;
        break;
      case 'completed':
        color = isDarkMode ? Colors.green.shade300 : Colors.green;
        textColor = isDarkMode ? Colors.green.shade900 : Colors.white;
        break;
      case 'cancelled':
        color = isDarkMode ? Colors.red.shade300 : Colors.red;
        textColor = isDarkMode ? Colors.red.shade900 : Colors.white;
        break;
      case 'no_show':
        color = isDarkMode ? Colors.grey.shade400 : Colors.grey;
        textColor = isDarkMode ? Colors.grey.shade900 : Colors.white;
        break;
      default:
        color = isDarkMode ? theme.colorScheme.primary.withOpacity(0.7) : theme.colorScheme.primary;
        textColor = isDarkMode ? theme.colorScheme.primary.withOpacity(0.9) : Colors.white;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        visit.statusDisplay.toUpperCase(),
        style: TextStyle(
          color: isDarkMode ? color : textColor,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildPriorityChip(BuildContext context, bool isDarkMode) {
    Color color;
    Color textColor;
    
    if (visit.isEmergency) {
      color = isDarkMode ? Colors.red.shade300 : Colors.red;
      textColor = isDarkMode ? Colors.red.shade900 : Colors.white;
    } else if (visit.isUrgent) {
      color = isDarkMode ? Colors.orange.shade300 : Colors.orange;
      textColor = isDarkMode ? Colors.orange.shade900 : Colors.white;
    } else {
      color = isDarkMode ? Colors.amber.shade300 : Colors.amber;
      textColor = isDarkMode ? Colors.amber.shade900 : Colors.black87;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        visit.priorityDisplay.toUpperCase(),
        style: TextStyle(
          color: isDarkMode ? color : textColor,
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onPressed, {
    Color? color,
    bool isOutlined = false,
    bool isDarkMode = false,
  }) {
    final theme = Theme.of(context);
    final buttonColor = color ?? theme.colorScheme.primary;
    final iconSize = ResponsiveUtils.getIconSize(context) * 0.6;
    
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: ResponsiveUtils.getSpacing(context, small: 10, medium: 12, large: 16), 
          vertical: ResponsiveUtils.getSpacing(context, small: 6, medium: 8, large: 10)
        ),
        decoration: BoxDecoration(
          color: isOutlined 
              ? Colors.transparent 
              : (isDarkMode 
                  ? buttonColor.withOpacity(0.2) 
                  : buttonColor.withOpacity(0.1)),
          border: Border.all(
            color: isOutlined 
                ? (isDarkMode 
                    ? buttonColor.withOpacity(0.5) 
                    : buttonColor.withOpacity(0.3)) 
                : Colors.transparent,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: iconSize,
              color: isDarkMode ? buttonColor : buttonColor,
            ),
            SizedBox(width: 4),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: isDarkMode ? buttonColor : buttonColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _shouldShowActions() {
    return visit.isScheduled || visit.isInProgress || visit.isCheckedIn;
  }

  IconData _getServiceTypeIcon(String serviceType) {
    switch (serviceType.toLowerCase()) {
      case 'consultation':
        return Icons.medical_services_outlined;
      case 'checkup':
        return Icons.health_and_safety_outlined;
      case 'treatment':
        return Icons.healing_outlined;
      case 'emergency':
        return Icons.emergency_outlined;
      case 'follow_up':
        return Icons.follow_the_signs_outlined;
      default:
        return Icons.local_hospital_outlined;
    }
  }

  Color _getServiceTypeColor(String serviceType) {
    switch (serviceType.toLowerCase()) {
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

  static String _cacheKeyFor(VisitServiceModel visit) {
    final buffer = StringBuffer()
      ..write(visit.id)
      ..write('_')
      ..write(visit.updatedAt)
      ..write('_')
      ..write(visit.gpsCoordinates ?? '')
      ..write('_')
      ..write(visit.visitLocation ?? '')
      ..write('_')
      ..write(visit.checkInLocation ?? '')
      ..write('_')
      ..write(visit.checkOutLocation ?? '');
    return buffer.toString();
  }

  _VisitScheduleContext _resolveScheduleContext() {
    final start = _determineStartDateTime();
    final end = _determineEndDateTime(start);
    final dateLabel = _formatDateLabel(start) ?? _formatVisitDateFallback();
    final timeLabel = _formatTimeRange(start, end);
    final durationLabel = _formatDurationLabel(start, end);

    return _VisitScheduleContext(
      start: start,
      end: end,
      primaryLabel: dateLabel ?? 'Date not specified',
      secondaryLabel: timeLabel,
      durationLabel: durationLabel,
    );
  }

  DateTime? _determineStartDateTime() {
    return _parseDateTimeValue(visit.visitDate, visit.actualStartTime) ??
        _parseDateTimeValue(visit.visitDate, visit.checkInTime) ??
        _parseDateTimeValue(visit.visitDate, visit.scheduledStartTime);
  }

  DateTime? _determineEndDateTime(DateTime? start) {
    final directEnd = _parseDateTimeValue(visit.visitDate, visit.actualEndTime) ??
        _parseDateTimeValue(visit.visitDate, visit.checkOutTime) ??
        _parseDateTimeValue(visit.visitDate, visit.scheduledEndTime);

    if (directEnd != null) return directEnd;

    final startPoint = start;
    final minutes = visit.totalDuration ?? visit.scheduledDuration;
    if (startPoint != null && minutes != null && minutes > 0) {
      return startPoint.add(Duration(minutes: minutes));
    }

    return null;
  }

  String? _formatDateLabel(DateTime? start) {
    final date = start ?? _parseDateOnly(visit.visitDate);
    if (date == null) return null;
    return DateFormat('EEE, MMM d').format(date);
  }

  String? _formatVisitDateFallback() {
    final visitDateOnly = _parseDateOnly(visit.visitDate);
    if (visitDateOnly == null) return null;
    return DateFormat('EEE, MMM d').format(visitDateOnly);
  }

  String? _formatTimeRange(DateTime? start, DateTime? end) {
    final timeFormat = DateFormat('h:mm a');
    if (start != null && end != null) {
      final startLabel = timeFormat.format(start);
      final sameDay = start.year == end.year && start.month == end.month && start.day == end.day;
      final endLabel = timeFormat.format(end);
      if (sameDay) {
        return '$startLabel - $endLabel';
      }
      final endWithDate = DateFormat('MMM d h:mm a').format(end);
      return '$startLabel - $endWithDate';
    }

    if (start != null) {
      return 'Starts at ${timeFormat.format(start)}';
    }

    if (end != null) {
      return 'Ends at ${timeFormat.format(end)}';
    }

    return null;
  }

  String _formatDurationLabel(DateTime? start, DateTime? end) {
    final rangeMinutes = (start != null && end != null) ? end.difference(start).inMinutes : null;
    final minutes = rangeMinutes ?? visit.totalDuration ?? visit.scheduledDuration;
    if (minutes == null || minutes <= 0) {
      return 'Duration not specified';
    }

    final hours = minutes ~/ 60;
    final mins = minutes % 60;

    if (hours > 0 && mins > 0) {
      return 'Duration: ${hours}h ${mins}m';
    }
    if (hours > 0) {
      return 'Duration: ${hours}h';
    }
    return 'Duration: ${mins}m';
  }

  String? _formatTimeLabel(String? time) {
    final parsed = _parseDateTimeValue(visit.visitDate, time);
    if (parsed != null) {
      return DateFormat('h:mm a').format(parsed);
    }
    if (time == null) return null;
    final trimmed = time.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  bool _hasLocationData() {
    return _cleanLabel(visit.visitLocation) != null ||
        _cleanLabel(visit.patientLocation) != null ||
        _cleanLabel(visit.checkInLocation) != null ||
        _cleanLabel(visit.checkOutLocation) != null ||
        _extractCoordinates(visit) != null;
  }

  Widget _buildLocationRow(BuildContext context, double iconSize, bool isDarkMode) {
    final theme = Theme.of(context);
    final baseLabel = _resolveBaseLocationLabel();
    final fallbackCoordinates = _extractCoordinates(visit);
    final fallbackUri = _buildMapsUri(fallbackCoordinates, baseLabel);

    return FutureBuilder<_VisitLocationContext?>(
      future: _locationContextFuture,
      builder: (context, snapshot) {
        final locationContext = snapshot.data;
        final hasError = snapshot.hasError;
        final displayLabel = hasError
            ? 'Location unavailable'
            : locationContext?.displayAddress ?? baseLabel ?? 'Location not provided';
        final distanceMeters = locationContext?.distanceMeters;
        final distanceLabel = distanceMeters != null ? _formatDistance(distanceMeters) : null;
        final isLoading = snapshot.connectionState == ConnectionState.waiting && !hasError && distanceLabel == null;
        final Uri? targetUri = locationContext?.mapUri ?? fallbackUri;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.location_on_outlined,
              size: iconSize * 0.6,
              color: isDarkMode
                  ? theme.colorScheme.onSurface.withOpacity(0.7)
                  : theme.colorScheme.onSurface.withOpacity(0.6),
            ),
            SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isDarkMode
                          ? theme.textTheme.bodySmall?.color?.withOpacity(hasError ? 0.5 : 0.7)
                          : theme.colorScheme.onSurface.withOpacity(hasError ? 0.5 : 0.65),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (isLoading) ...[
                    SizedBox(height: 2),
                    Row(
                      children: [
                        SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.6,
                            valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
                          ),
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Locating...',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isDarkMode
                                ? theme.textTheme.bodySmall?.color?.withOpacity(0.6)
                                : theme.colorScheme.onSurface.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ] else if (distanceLabel != null) ...[
                    SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.near_me_outlined,
                          size: iconSize * 0.5,
                          color: isDarkMode
                              ? theme.colorScheme.onSurface.withOpacity(0.65)
                              : theme.colorScheme.onSurface.withOpacity(0.65),
                        ),
                        SizedBox(width: 4),
                        Text(
                          distanceLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isDarkMode
                                ? theme.textTheme.bodySmall?.color?.withOpacity(0.65)
                                : theme.colorScheme.onSurface.withOpacity(0.65),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (targetUri != null) ...[
              SizedBox(width: 8),
              InkWell(
                onTap: () => _handleOpenMap(context, locationContext, targetUri),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isDarkMode
                        ? theme.colorScheme.primary.withOpacity(0.12)
                        : theme.colorScheme.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.map_outlined,
                    size: iconSize * 0.55,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  String? _resolveBaseLocationLabel() {
    final candidates = [
      visit.visitLocation,
      visit.patientLocation,
      visit.checkInLocation,
      visit.checkOutLocation,
    ];

    for (final candidate in candidates) {
      final value = _cleanLabel(candidate);
      if (value != null) {
        return value;
      }
    }

    final coordinates = _extractCoordinates(visit);
    if (coordinates != null) {
      return _formatCoordinateLabel(coordinates);
    }

    return null;
  }

  static Future<_VisitLocationContext?> _buildLocationContext(VisitServiceModel visit) async {
    final coordinates = _extractCoordinates(visit);
    final label = _cleanLabel(visit.visitLocation) ??
        _cleanLabel(visit.patientLocation) ??
        _cleanLabel(visit.checkInLocation) ??
        _cleanLabel(visit.checkOutLocation);

    if (coordinates == null && label == null) {
      return null;
    }

    double? distanceMeters;
    if (coordinates != null) {
      try {
        final serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (serviceEnabled) {
          var permission = await Geolocator.checkPermission();
          if (permission == LocationPermission.denied) {
            permission = await Geolocator.requestPermission();
          }

          if (permission != LocationPermission.denied &&
              permission != LocationPermission.deniedForever) {
            Position? position = await Geolocator.getLastKnownPosition();
            position ??= await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.low);
            distanceMeters = Geolocator.distanceBetween(
              position.latitude,
              position.longitude,
              coordinates.latitude,
              coordinates.longitude,
            );
          }
        }
      } catch (_) {
        distanceMeters = null;
      }
    }

    final displayLabel = label ?? (coordinates != null ? _formatCoordinateLabel(coordinates) : 'Location pending');
    final mapUri = _buildMapsUri(coordinates, displayLabel);

    return _VisitLocationContext(
      displayAddress: displayLabel,
      coordinates: coordinates,
      distanceMeters: distanceMeters,
      mapUri: mapUri,
    );
  }

  static _LatLng? _extractCoordinates(VisitServiceModel visit) {
    final candidates = [
      visit.gpsCoordinates,
      visit.checkInLocation,
      visit.checkOutLocation,
      visit.patientLocation,
    ];

    for (final candidate in candidates) {
      final parsed = _parseCoordinates(candidate);
      if (parsed != null) {
        return parsed;
      }
    }

    return null;
  }

  static _LatLng? _parseCoordinates(String? raw) {
    final value = _cleanLabel(raw);
    if (value == null) return null;

    final match = RegExp(r'(-?\d+(?:\.\d+)?)[,\s]+(-?\d+(?:\.\d+)?)').firstMatch(value);
    if (match == null) return null;

    final lat = double.tryParse(match.group(1)!);
    final lng = double.tryParse(match.group(2)!);

    if (lat == null || lng == null) return null;
    return _LatLng(lat, lng);
  }

  static String? _cleanLabel(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.toLowerCase() == 'null') return null;
    return trimmed;
  }

  static String _formatCoordinateLabel(_LatLng coords) {
    return '${coords.latitude.toStringAsFixed(5)}, ${coords.longitude.toStringAsFixed(5)}';
  }

  static DateTime? _parseDateTimeValue(String baseDate, String? value) {
    final cleaned = _cleanLabel(value);
    if (cleaned == null) return null;

    final candidates = <String>[cleaned];
    if (!cleaned.contains('T')) {
      candidates
        ..add('${baseDate}T$cleaned')
        ..add('$baseDate $cleaned');
    }

    for (final candidate in candidates) {
      try {
        return DateTime.parse(candidate).toLocal();
      } catch (_) {
        continue;
      }
    }

    return null;
  }

  static DateTime? _parseDateOnly(String? value) {
    final cleaned = _cleanLabel(value);
    if (cleaned == null) return null;
    try {
      return DateTime.parse(cleaned).toLocal();
    } catch (_) {
      return null;
    }
  }

  static Uri? _buildMapsUri(_LatLng? coordinates, String? label) {
    if (coordinates != null) {
      return Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=${coordinates.latitude},${coordinates.longitude}',
      );
    }
    final cleaned = _cleanLabel(label);
    if (cleaned == null) return null;
    final encoded = Uri.encodeComponent(cleaned);
    return Uri.parse('https://www.google.com/maps/search/?api=1&query=$encoded');
  }

  static String _formatDistance(double meters) {
    if (meters >= 1000) {
      final km = meters / 1000;
      final precision = km >= 10 ? 0 : 1;
      return '${km.toStringAsFixed(precision)} km away';
    }
    final precision = meters >= 100 ? 0 : 1;
    return '${meters.toStringAsFixed(precision)} m away';
  }

  Future<void> _handleOpenMap(
    BuildContext context,
    _VisitLocationContext? locationContext,
    Uri? fallbackUri,
  ) async {
    final uri = locationContext?.mapUri ?? fallbackUri;
    if (uri == null) {
      _showSnackBar(context, 'No map location available for this visit yet.');
      return;
    }

    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        _showSnackBar(context, 'Could not open your maps application.');
      }
    } catch (_) {
      _showSnackBar(context, 'Could not open your maps application.');
    }
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class _VisitScheduleContext {
  const _VisitScheduleContext({
    required this.start,
    required this.end,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.durationLabel,
  });

  final DateTime? start;
  final DateTime? end;
  final String primaryLabel;
  final String? secondaryLabel;
  final String durationLabel;
}

class _VisitLocationContext {
  const _VisitLocationContext({
    required this.displayAddress,
    required this.coordinates,
    required this.distanceMeters,
    required this.mapUri,
  });

  final String displayAddress;
  final _LatLng? coordinates;
  final double? distanceMeters;
  final Uri? mapUri;
}

class _LatLng {
  const _LatLng(this.latitude, this.longitude);

  final double latitude;
  final double longitude;
}
