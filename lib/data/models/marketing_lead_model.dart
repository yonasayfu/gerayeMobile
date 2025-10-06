import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

import 'marketing_campaign_model.dart';
import 'patient_model.dart';
import 'staff_model.dart';

part 'marketing_lead_model.g.dart';

@JsonSerializable()
class MarketingLeadModel extends Equatable {
  final int id;

  @JsonKey(name: 'lead_code')
  final String? leadCode;

  @JsonKey(name: 'source_campaign_id')
  final int? sourceCampaignId;

  @JsonKey(name: 'first_name')
  final String firstName;

  @JsonKey(name: 'last_name')
  final String lastName;

  @JsonKey(name: 'full_name')
  final String? fullName;

  final String? email;
  final String? phone;
  final String? country;

  @JsonKey(name: 'utm_source')
  final String? utmSource;

  @JsonKey(name: 'utm_campaign')
  final String? utmCampaign;

  @JsonKey(name: 'utm_medium')
  final String? utmMedium;

  @JsonKey(name: 'lead_score')
  final int? leadScore;

  final String status;
  final String? notes;

  @JsonKey(name: 'assigned_staff_id')
  final int? assignedStaffId;

  @JsonKey(name: 'converted_patient_id')
  final int? convertedPatientId;

  @JsonKey(name: 'converted_to_patient')
  final bool convertedToPatient;

  @JsonKey(name: 'converted_at')
  final String? convertedAt;

  @JsonKey(name: 'created_at')
  final String? createdAt;

  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  final String? source;

  @JsonKey(name: 'source_campaign')
  final MarketingCampaignModel? sourceCampaign;

  @JsonKey(name: 'landing_page')
  final MarketingLandingPageModel? landingPage;

  @JsonKey(name: 'assigned_staff')
  final StaffModel? assignedStaff;

  @JsonKey(name: 'converted_patient')
  final PatientModel? convertedPatient;

  const MarketingLeadModel({
    required this.id,
    this.leadCode,
    this.sourceCampaignId,
    required this.firstName,
    required this.lastName,
    this.fullName,
    this.email,
    this.phone,
    this.country,
    this.utmSource,
    this.utmCampaign,
    this.utmMedium,
    this.leadScore,
    required this.status,
    this.notes,
    this.assignedStaffId,
    this.convertedPatientId,
    required this.convertedToPatient,
    this.convertedAt,
    this.createdAt,
    this.updatedAt,
    this.source,
    this.sourceCampaign,
    this.landingPage,
    this.assignedStaff,
    this.convertedPatient,
  });

  factory MarketingLeadModel.fromJson(Map<String, dynamic> json) =>
      _$MarketingLeadModelFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingLeadModelToJson(this);

  String get displayName =>
      (fullName != null && fullName!.isNotEmpty)
          ? fullName!
          : '${firstName.trim()} ${lastName.trim()}'.trim();

  bool get isConverted => convertedToPatient || convertedPatientId != null;

  @override
  List<Object?> get props => [
        id,
        leadCode,
        sourceCampaignId,
        firstName,
        lastName,
        fullName,
        email,
        phone,
        country,
        utmSource,
        utmCampaign,
        utmMedium,
        leadScore,
        status,
        notes,
        assignedStaffId,
        convertedPatientId,
        convertedToPatient,
        convertedAt,
        createdAt,
        updatedAt,
        source,
        sourceCampaign,
        landingPage,
        assignedStaff,
        convertedPatient,
      ];
}

@JsonSerializable()
class MarketingLandingPageModel extends Equatable {
  final int id;

  @JsonKey(name: 'page_code')
  final String? pageCode;

  @JsonKey(name: 'page_title')
  final String? pageTitle;

  @JsonKey(name: 'page_url')
  final String? pageUrl;

  @JsonKey(name: 'template_used')
  final String? templateUsed;

  final String? language;

  @JsonKey(name: 'form_fields')
  final dynamic formFields;

  @JsonKey(name: 'conversion_goal')
  final String? conversionGoal;

  final int? views;
  final int? submissions;

  @JsonKey(name: 'conversion_rate')
  final double? conversionRate;

  @JsonKey(name: 'is_active')
  final bool? isActive;

  final String? notes;

  const MarketingLandingPageModel({
    required this.id,
    this.pageCode,
    this.pageTitle,
    this.pageUrl,
    this.templateUsed,
    this.language,
    this.formFields,
    this.conversionGoal,
    this.views,
    this.submissions,
    this.conversionRate,
    this.isActive,
    this.notes,
  });

  factory MarketingLandingPageModel.fromJson(Map<String, dynamic> json) =>
      _$MarketingLandingPageModelFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingLandingPageModelToJson(this);

  @override
  List<Object?> get props => [
        id,
        pageCode,
        pageTitle,
        pageUrl,
        templateUsed,
        language,
        formFields,
        conversionGoal,
        views,
        submissions,
        conversionRate,
        isActive,
        notes,
      ];
}
