import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

import 'staff_model.dart';

part 'marketing_campaign_model.g.dart';

@JsonSerializable()
class MarketingCampaignModel extends Equatable {
  final int id;

  @JsonKey(name: 'campaign_code')
  final String? campaignCode;

  @JsonKey(name: 'campaign_name')
  final String? campaignName;

  @JsonKey(name: 'campaign_type')
  final String? campaignType;

  final String? status;
  final String? urgency;

  @JsonKey(name: 'target_audience')
  final List<dynamic>? targetAudience;

  @JsonKey(name: 'budget_allocated')
  final double? budgetAllocated;

  @JsonKey(name: 'budget_spent')
  final double? budgetSpent;

  @JsonKey(name: 'start_date')
  final String? startDate;

  @JsonKey(name: 'end_date')
  final String? endDate;

  @JsonKey(name: 'utm_campaign')
  final String? utmCampaign;

  @JsonKey(name: 'utm_source')
  final String? utmSource;

  @JsonKey(name: 'utm_medium')
  final String? utmMedium;

  @JsonKey(name: 'assigned_staff_id')
  final int? assignedStaffId;

  @JsonKey(name: 'responsible_staff_id')
  final int? responsibleStaffId;

  @JsonKey(name: 'created_by_staff_id')
  final int? createdByStaffId;

  final List<dynamic>? goals;

  @JsonKey(name: 'leads_count')
  final int leadsCount;

  @JsonKey(name: 'converted_leads_count')
  final int convertedLeadsCount;

  @JsonKey(name: 'conversion_rate')
  final double conversionRate;

  final MarketingPlatformModel? platform;

  @JsonKey(name: 'assigned_staff')
  final StaffModel? assignedStaff;

  @JsonKey(name: 'responsible_staff')
  final StaffModel? responsibleStaff;

  @JsonKey(name: 'created_by_staff')
  final StaffModel? createdByStaff;

  @JsonKey(name: 'created_at')
  final String? createdAt;

  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  const MarketingCampaignModel({
    required this.id,
    this.campaignCode,
    this.campaignName,
    this.campaignType,
    this.status,
    this.urgency,
    this.targetAudience,
    this.budgetAllocated,
    this.budgetSpent,
    this.startDate,
    this.endDate,
    this.utmCampaign,
    this.utmSource,
    this.utmMedium,
    this.assignedStaffId,
    this.responsibleStaffId,
    this.createdByStaffId,
    this.goals,
    required this.leadsCount,
    required this.convertedLeadsCount,
    required this.conversionRate,
    this.platform,
    this.assignedStaff,
    this.responsibleStaff,
    this.createdByStaff,
    this.createdAt,
    this.updatedAt,
  });

  factory MarketingCampaignModel.fromJson(Map<String, dynamic> json) =>
      _$MarketingCampaignModelFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingCampaignModelToJson(this);

  double get remainingBudget {
    if (budgetAllocated == null || budgetSpent == null) {
      return 0;
    }
    return (budgetAllocated ?? 0) - (budgetSpent ?? 0);
  }

  bool get isActive => status?.toLowerCase() == 'active';

  @override
  List<Object?> get props => [
        id,
        campaignCode,
        campaignName,
        campaignType,
        status,
        urgency,
        targetAudience,
        budgetAllocated,
        budgetSpent,
        startDate,
        endDate,
        utmCampaign,
        utmSource,
        utmMedium,
        assignedStaffId,
        responsibleStaffId,
        createdByStaffId,
        goals,
        leadsCount,
        convertedLeadsCount,
        conversionRate,
        platform,
        assignedStaff,
        responsibleStaff,
        createdByStaff,
        createdAt,
        updatedAt,
      ];
}

@JsonSerializable()
class MarketingPlatformModel extends Equatable {
  final int id;
  final String? name;

  @JsonKey(name: 'api_endpoint')
  final String? apiEndpoint;

  @JsonKey(name: 'is_active')
  final bool? isActive;

  const MarketingPlatformModel({
    required this.id,
    this.name,
    this.apiEndpoint,
    this.isActive,
  });

  factory MarketingPlatformModel.fromJson(Map<String, dynamic> json) =>
      _$MarketingPlatformModelFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingPlatformModelToJson(this);

  @override
  List<Object?> get props => [id, name, apiEndpoint, isActive];
}
