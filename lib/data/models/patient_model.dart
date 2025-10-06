import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';
import 'staff_model.dart';
import 'visit_service_model.dart';
import 'package:geraye_healthcare_mobile/domain/entities/patient.dart';

part 'patient_model.g.dart';

@JsonSerializable()
class PatientModel extends Equatable {
  final int id;

  @JsonKey(name: 'patient_code')
  final String? patientCode;

  @JsonKey(name: 'fayda_id')
  final String? faydaId;

  @JsonKey(name: 'ethiopian_date_of_birth')
  final String? ethiopianDateOfBirth;
  
  @JsonKey(name: 'full_name')
  final String fullName;
  
  final String? email;
  
  @JsonKey(name: 'phone_number')
  final String? phoneNumber;
  
  @JsonKey(name: 'date_of_birth')
  final String? dateOfBirth;
  
  final String? gender;
  final String? address;
  final String? city;
  final String? state;
  final String? country;
  
  @JsonKey(name: 'postal_code')
  final String? postalCode;
  
  @JsonKey(name: 'emergency_contact_name')
  final String? emergencyContactName;
  
  @JsonKey(name: 'emergency_contact_phone')
  final String? emergencyContactPhone;
  
  @JsonKey(name: 'emergency_contact_relationship')
  final String? emergencyContactRelationship;
  
  @JsonKey(name: 'medical_history')
  final String? medicalHistory;
  
  final String? allergies;
  
  @JsonKey(name: 'current_medications')
  final String? currentMedications;
  
  @JsonKey(name: 'insurance_provider')
  final String? insuranceProvider;
  
  @JsonKey(name: 'insurance_policy_number')
  final String? insurancePolicyNumber;
  
  @JsonKey(name: 'preferred_language')
  final String? preferredLanguage;
  
  @JsonKey(name: 'blood_type')
  final String? bloodType;
  
  final double? height;
  final double? weight;
  
  @JsonKey(name: 'lead_source')
  final String? leadSource;

  final String? source;

  final String? geolocation;

  @JsonKey(name: 'marketing_campaign_id')
  final int? marketingCampaignId;

  @JsonKey(name: 'assigned_staff_id')
  final int? assignedStaffId;

  @JsonKey(name: 'registered_by_staff_id')
  final int? registeredByStaffId;

  @JsonKey(name: 'registered_by_caregiver_id')
  final int? registeredByCaregiverId;

  @JsonKey(name: 'acquisition_source_id')
  final int? acquisitionSourceId;

  @JsonKey(name: 'lead_id')
  final int? leadId;

  @JsonKey(name: 'utm_campaign')
  final String? utmCampaign;

  @JsonKey(name: 'utm_source')
  final String? utmSource;

  @JsonKey(name: 'utm_medium')
  final String? utmMedium;

  @JsonKey(name: 'acquisition_cost')
  final double? acquisitionCost;

  @JsonKey(name: 'acquisition_date')
  final String? acquisitionDate;

  final String status;
  final String? notes;
  
  @JsonKey(name: 'created_at')
  final String createdAt;
  
  @JsonKey(name: 'updated_at')
  final String updatedAt;
  
  // Relationships
  @JsonKey(name: 'assigned_staff', includeFromJson: false, includeToJson: false)
  final StaffModel? assignedStaff;

  @JsonKey(name: 'visit_services', includeFromJson: false, includeToJson: false)
  final List<VisitServiceModel>? visitServices;

  @JsonKey(name: 'insurance_policies', includeFromJson: false, includeToJson: false)
  final List<InsurancePolicyModel>? insurancePolicies;

  const PatientModel({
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
    this.source,
    this.geolocation,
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
    required this.status,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.assignedStaff,
    this.visitServices,
    this.insurancePolicies,
  });

  factory PatientModel.fromJson(Map<String, dynamic> json) =>
      _$PatientModelFromJson(json);

  Map<String, dynamic> toJson() => _$PatientModelToJson(this);

  Patient toEntity() {
    return Patient(
      id: id,
      patientCode: patientCode,
      fullName: fullName,
      faydaId: faydaId,
      ethiopianDateOfBirth: ethiopianDateOfBirth,
      email: email,
      phoneNumber: phoneNumber,
      dateOfBirth: dateOfBirth,
      gender: gender,
      address: address,
      city: city,
      state: state,
      country: country,
      postalCode: postalCode,
      emergencyContactName: emergencyContactName,
      emergencyContactPhone: emergencyContactPhone,
      emergencyContactRelationship: emergencyContactRelationship,
      medicalHistory: medicalHistory,
      allergies: allergies,
      currentMedications: currentMedications,
      insuranceProvider: insuranceProvider,
      insurancePolicyNumber: insurancePolicyNumber,
      preferredLanguage: preferredLanguage,
      bloodType: bloodType,
      height: height,
      weight: weight,
      leadSource: leadSource,
      source: source,
      geolocation: geolocation,
      marketingCampaignId: marketingCampaignId,
      assignedStaffId: assignedStaffId,
      registeredByStaffId: registeredByStaffId,
      registeredByCaregiverId: registeredByCaregiverId,
      acquisitionSourceId: acquisitionSourceId,
      leadId: leadId,
      utmCampaign: utmCampaign,
      utmSource: utmSource,
      utmMedium: utmMedium,
      acquisitionCost: acquisitionCost,
      acquisitionDate: acquisitionDate,
      status: status,
      notes: notes,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  // Helper methods
  String get displayName => fullName;
  
  String get initials {
    final names = fullName.split(' ');
    if (names.length >= 2) {
      return '${names.first[0]}${names.last[0]}'.toUpperCase();
    }
    return fullName.isNotEmpty ? fullName[0].toUpperCase() : '?';
  }
  
  String get primaryContact => phoneNumber ?? email ?? 'No contact';
  
  bool get hasEmergencyContact => 
      emergencyContactName != null && emergencyContactPhone != null;
  
  bool get hasInsurance => 
      insuranceProvider != null && insurancePolicyNumber != null;
  
  bool get isActive => status.toLowerCase() == 'active';
  
  int? get age {
    if (dateOfBirth == null) return null;
    try {
      final birthDate = DateTime.parse(dateOfBirth!);
      final now = DateTime.now();
      int age = now.year - birthDate.year;
      if (now.month < birthDate.month || 
          (now.month == birthDate.month && now.day < birthDate.day)) {
        age--;
      }
      return age;
    } catch (e) {
      return null;
    }
  }
  
  String get ageDisplay => age != null ? '$age years' : 'Unknown';
  
  double? get bmi {
    if (height == null || weight == null || height == 0) return null;
    final heightInMeters = height! / 100; // Convert cm to meters
    return weight! / (heightInMeters * heightInMeters);
  }
  
  String get bmiCategory {
    final bmiValue = bmi;
    if (bmiValue == null) return 'Unknown';
    
    if (bmiValue < 18.5) return 'Underweight';
    if (bmiValue < 25) return 'Normal';
    if (bmiValue < 30) return 'Overweight';
    return 'Obese';
  }
  
  bool get hasCompleteProfile {
    return email != null &&
           phoneNumber != null &&
           dateOfBirth != null &&
           gender != null &&
           address != null;
  }
  
  // Get formatted address
  String get formattedAddress {
    final parts = <String>[];
    if (address != null) parts.add(address!);
    if (city != null) parts.add(city!);
    if (state != null) parts.add(state!);
    if (country != null) parts.add(country!);
    return parts.join(', ');
  }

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
        source,
        geolocation,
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
        status,
        notes,
        createdAt,
        updatedAt,
      ];

  PatientModel copyWith({
    int? id,
    String? patientCode,
    String? faydaId,
    String? ethiopianDateOfBirth,
    String? fullName,
    String? email,
    String? phoneNumber,
    String? dateOfBirth,
    String? gender,
    String? address,
    String? city,
    String? state,
    String? country,
    String? postalCode,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? emergencyContactRelationship,
    String? medicalHistory,
    String? allergies,
    String? currentMedications,
    String? insuranceProvider,
    String? insurancePolicyNumber,
    String? preferredLanguage,
    String? bloodType,
    double? height,
    double? weight,
    String? leadSource,
    String? source,
    String? geolocation,
    int? marketingCampaignId,
    int? assignedStaffId,
    int? registeredByStaffId,
    int? registeredByCaregiverId,
    int? acquisitionSourceId,
    int? leadId,
    String? utmCampaign,
    String? utmSource,
    String? utmMedium,
    double? acquisitionCost,
    String? acquisitionDate,
    String? status,
    String? notes,
    String? createdAt,
    String? updatedAt,
    StaffModel? assignedStaff,
    List<VisitServiceModel>? visitServices,
    List<InsurancePolicyModel>? insurancePolicies,
  }) {
    return PatientModel(
      id: id ?? this.id,
      patientCode: patientCode ?? this.patientCode,
      faydaId: faydaId ?? this.faydaId,
      ethiopianDateOfBirth: ethiopianDateOfBirth ?? this.ethiopianDateOfBirth,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      postalCode: postalCode ?? this.postalCode,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactPhone: emergencyContactPhone ?? this.emergencyContactPhone,
      emergencyContactRelationship: emergencyContactRelationship ?? this.emergencyContactRelationship,
      medicalHistory: medicalHistory ?? this.medicalHistory,
      allergies: allergies ?? this.allergies,
      currentMedications: currentMedications ?? this.currentMedications,
      insuranceProvider: insuranceProvider ?? this.insuranceProvider,
      insurancePolicyNumber: insurancePolicyNumber ?? this.insurancePolicyNumber,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      bloodType: bloodType ?? this.bloodType,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      leadSource: leadSource ?? this.leadSource,
      source: source ?? this.source,
      geolocation: geolocation ?? this.geolocation,
      marketingCampaignId: marketingCampaignId ?? this.marketingCampaignId,
      assignedStaffId: assignedStaffId ?? this.assignedStaffId,
      registeredByStaffId: registeredByStaffId ?? this.registeredByStaffId,
      registeredByCaregiverId: registeredByCaregiverId ?? this.registeredByCaregiverId,
      acquisitionSourceId: acquisitionSourceId ?? this.acquisitionSourceId,
      leadId: leadId ?? this.leadId,
      utmCampaign: utmCampaign ?? this.utmCampaign,
      utmSource: utmSource ?? this.utmSource,
      utmMedium: utmMedium ?? this.utmMedium,
      acquisitionCost: acquisitionCost ?? this.acquisitionCost,
      acquisitionDate: acquisitionDate ?? this.acquisitionDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      assignedStaff: assignedStaff ?? this.assignedStaff,
      visitServices: visitServices ?? this.visitServices,
      insurancePolicies: insurancePolicies ?? this.insurancePolicies,
    );
  }
}

// Placeholder for InsurancePolicyModel (not fully modeled here)
class InsurancePolicyModel {}
