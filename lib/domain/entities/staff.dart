import 'package:equatable/equatable.dart';

class Staff extends Equatable {
  final int id;
  final int userId;
  final String? phone;
  final String specialization;
  final String? qualification;
  final int? experienceYears;
  final double? hourlyRate;
  final String status;
  final String availabilityStatus;
  final Map<String, dynamic>? workSchedule;
  final String? location;
  final String? department;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  const Staff({
    required this.id,
    required this.userId,
    this.phone,
    required this.specialization,
    this.qualification,
    this.experienceYears,
    this.hourlyRate,
    required this.status,
    required this.availabilityStatus,
    this.workSchedule,
    this.location,
    this.department,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        phone,
        specialization,
        qualification,
        experienceYears,
        hourlyRate,
        status,
        availabilityStatus,
        workSchedule,
        location,
        department,
        notes,
        createdAt,
        updatedAt,
      ];
}
