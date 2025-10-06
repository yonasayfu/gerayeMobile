import 'package:equatable/equatable.dart';

class VisitService extends Equatable {
  final int id;
  final int patientId;
  final int? assignedStaffId;
  final int? serviceId;
  final String visitDate;
  final String? scheduledStartTime;
  final String? scheduledEndTime;
  final String? actualStartTime;
  final String? actualEndTime;
  final int? actualDuration;
  final String serviceType;
  final String status;
  final String priority;
  final String? visitLocation;
  final String? patientLocation;
  final String? gpsCoordinates;
  final String? checkInTime;
  final String? checkOutTime;
  final String? checkInLocation;
  final String? checkOutLocation;
  final String? serviceNotes;
  final String? patientCondition;
  final String? treatmentProvided;
  final String? medicationsAdministered;
  final bool followUpRequired;
  final String? followUpDate;
  final String? followUpNotes;
  final double? totalCost;
  final double? paidAmount;
  final String? paymentStatus;
  final String? paymentMethod;
  final int? insuranceClaimId;
  final double? rating;
  final String? feedback;
  final String? cancellationReason;
  final String? cancelledAt;
  final int? cancelledBy;
  final String createdAt;
  final String updatedAt;

  const VisitService({
    required this.id,
    required this.patientId,
    this.assignedStaffId,
    this.serviceId,
    required this.visitDate,
    this.scheduledStartTime,
    this.scheduledEndTime,
    this.actualStartTime,
    this.actualEndTime,
    this.actualDuration,
    required this.serviceType,
    required this.status,
    required this.priority,
    this.visitLocation,
    this.patientLocation,
    this.gpsCoordinates,
    this.checkInTime,
    this.checkOutTime,
    this.checkInLocation,
    this.checkOutLocation,
    this.serviceNotes,
    this.patientCondition,
    this.treatmentProvided,
    this.medicationsAdministered,
    required this.followUpRequired,
    this.followUpDate,
    this.followUpNotes,
    this.totalCost,
    this.paidAmount,
    this.paymentStatus,
    this.paymentMethod,
    this.insuranceClaimId,
    this.rating,
    this.feedback,
    this.cancellationReason,
    this.cancelledAt,
    this.cancelledBy,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        patientId,
        assignedStaffId,
        serviceId,
        visitDate,
        scheduledStartTime,
        scheduledEndTime,
        actualStartTime,
        actualEndTime,
        actualDuration,
        serviceType,
        status,
        priority,
        visitLocation,
        patientLocation,
        gpsCoordinates,
        checkInTime,
        checkOutTime,
        checkInLocation,
        checkOutLocation,
        serviceNotes,
        patientCondition,
        treatmentProvided,
        medicationsAdministered,
        followUpRequired,
        followUpDate,
        followUpNotes,
        totalCost,
        paidAmount,
        paymentStatus,
        paymentMethod,
        insuranceClaimId,
        rating,
        feedback,
        cancellationReason,
        cancelledAt,
        cancelledBy,
        createdAt,
        updatedAt,
      ];
}
