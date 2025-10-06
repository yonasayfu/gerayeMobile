import 'package:equatable/equatable.dart';

import 'package:geraye_healthcare_mobile/domain/entities/staff.dart';
import 'package:geraye_healthcare_mobile/domain/entities/visit_service.dart';

class Patient extends Equatable {
  final int id;
  final String? patientCode;
  final String? faydaId;
  final String? ethiopianDateOfBirth;
  final String fullName;
  final String? email;
  final String? phoneNumber;
  final String? dateOfBirth;
  final String? gender;
  final String? address;
  final String? city;
  final String? state;
  final String? country;
  final String? postalCode;
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final String? emergencyContactRelationship;
  final String? medicalHistory;
  final String? allergies;
  final String? currentMedications;
  final String? insuranceProvider;
  final String? insurancePolicyNumber;
  final String? preferredLanguage;
  final String? bloodType;
  final double? height;
  final double? weight;
  final String? leadSource;
  final int? marketingCampaignId;
  final int? assignedStaffId;
  final int? registeredByStaffId;
  final int? registeredByCaregiverId;
  final int? acquisitionSourceId;
  final int? leadId;
  final String? utmCampaign;
  final String? utmSource;
  final String? utmMedium;
  final double? acquisitionCost;
  final String? acquisitionDate;
  final String? source;
  final String? geolocation;
  final String status;
  final String? notes;
  final String createdAt;
  final String updatedAt;
  final Staff? assignedStaff;
  final List<VisitService>? visitServices;

  const Patient({
    required this.id,
    this.patientCode,
    this.faydaId,
    this.ethiopianDateOfBirth,
    required this.fullName,
    this.email,
    this.phoneNumber,
    this.dateOfBirth,
    this.gender,
    this.address,
    this.city,
    this.state,
    this.country,
    this.postalCode,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.emergencyContactRelationship,
    this.medicalHistory,
    this.allergies,
    this.currentMedications,
    this.insuranceProvider,
    this.insurancePolicyNumber,
    this.preferredLanguage,
    this.bloodType,
    this.height,
    this.weight,
    this.leadSource,
    this.marketingCampaignId,
    this.assignedStaffId,
    this.registeredByStaffId,
    this.registeredByCaregiverId,
    this.acquisitionSourceId,
    this.leadId,
    this.utmCampaign,
    this.utmSource,
    this.utmMedium,
    this.acquisitionCost,
    this.acquisitionDate,
    this.source,
    this.geolocation,
    required this.status,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.assignedStaff,
    this.visitServices,
  });

  @override
  List<Object?> get props => [
        id,
        patientCode,
        faydaId,
        ethiopianDateOfBirth,
        fullName,
        email,
        phoneNumber,
        dateOfBirth,
        gender,
        address,
        city,
        state,
        country,
        postalCode,
        emergencyContactName,
        emergencyContactPhone,
        emergencyContactRelationship,
        medicalHistory,
        allergies,
        currentMedications,
        insuranceProvider,
        insurancePolicyNumber,
        preferredLanguage,
        bloodType,
        height,
        weight,
        leadSource,
        marketingCampaignId,
        assignedStaffId,
        registeredByStaffId,
        registeredByCaregiverId,
        acquisitionSourceId,
        leadId,
        utmCampaign,
        utmSource,
        utmMedium,
        acquisitionCost,
        acquisitionDate,
        source,
        geolocation,
        status,
        notes,
        createdAt,
        updatedAt,
      ];
}
