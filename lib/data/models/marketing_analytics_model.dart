import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'marketing_analytics_model.g.dart';

@JsonSerializable()
class MarketingAnalyticsModel extends Equatable {
  final MarketingCampaignStats campaigns;
  final MarketingLeadStats leads;

  @JsonKey(name: 'top_campaigns')
  final List<MarketingCampaignSummary> topCampaigns;

  @JsonKey(name: 'lead_sources')
  final List<MarketingLeadSourceStat> leadSources;

  @JsonKey(name: 'monthly_trends')
  final List<MarketingMonthlyTrend> monthlyTrends;

  const MarketingAnalyticsModel({
    required this.campaigns,
    required this.leads,
    required this.topCampaigns,
    required this.leadSources,
    required this.monthlyTrends,
  });

  factory MarketingAnalyticsModel.fromJson(Map<String, dynamic> json) =>
      _$MarketingAnalyticsModelFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingAnalyticsModelToJson(this);

  @override
  List<Object?> get props => [
        campaigns,
        leads,
        topCampaigns,
        leadSources,
        monthlyTrends,
      ];
}

@JsonSerializable()
class MarketingCampaignStats extends Equatable {
  final int total;
  final int active;
  final int paused;
  final int completed;

  const MarketingCampaignStats({
    required this.total,
    required this.active,
    required this.paused,
    required this.completed,
  });

  factory MarketingCampaignStats.fromJson(Map<String, dynamic> json) =>
      _$MarketingCampaignStatsFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingCampaignStatsToJson(this);

  @override
  List<Object?> get props => [total, active, paused, completed];
}

@JsonSerializable()
class MarketingLeadStats extends Equatable {
  final int total;

  @JsonKey(name: 'new')
  final int newLeads;

  final int converted;

  @JsonKey(name: 'conversion_rate')
  final double conversionRate;

  @JsonKey(name: 'status_breakdown')
  final List<MarketingLeadStatusBreakdown> statusBreakdown;

  const MarketingLeadStats({
    required this.total,
    required this.newLeads,
    required this.converted,
    required this.conversionRate,
    required this.statusBreakdown,
  });

  factory MarketingLeadStats.fromJson(Map<String, dynamic> json) =>
      _$MarketingLeadStatsFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingLeadStatsToJson(this);

  @override
  List<Object?> get props => [
        total,
        newLeads,
        converted,
        conversionRate,
        statusBreakdown,
      ];
}

@JsonSerializable()
class MarketingLeadStatusBreakdown extends Equatable {
  final String status;
  final int count;

  const MarketingLeadStatusBreakdown({
    required this.status,
    required this.count,
  });

  factory MarketingLeadStatusBreakdown.fromJson(Map<String, dynamic> json) =>
      _$MarketingLeadStatusBreakdownFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingLeadStatusBreakdownToJson(this);

  @override
  List<Object?> get props => [status, count];
}

@JsonSerializable()
class MarketingCampaignSummary extends Equatable {
  final int id;

  @JsonKey(name: 'campaign_name')
  final String? campaignName;

  @JsonKey(name: 'campaign_code')
  final String? campaignCode;

  final String? status;

  @JsonKey(name: 'leads_count')
  final int leadsCount;

  @JsonKey(name: 'converted_leads_count')
  final int convertedLeadsCount;

  @JsonKey(name: 'conversion_rate')
  final double conversionRate;

  const MarketingCampaignSummary({
    required this.id,
    this.campaignName,
    this.campaignCode,
    this.status,
    required this.leadsCount,
    required this.convertedLeadsCount,
    required this.conversionRate,
  });

  factory MarketingCampaignSummary.fromJson(Map<String, dynamic> json) =>
      _$MarketingCampaignSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingCampaignSummaryToJson(this);

  @override
  List<Object?> get props => [
        id,
        campaignName,
        campaignCode,
        status,
        leadsCount,
        convertedLeadsCount,
        conversionRate,
      ];
}

@JsonSerializable()
class MarketingLeadSourceStat extends Equatable {
  final String source;
  final int count;

  const MarketingLeadSourceStat({
    required this.source,
    required this.count,
  });

  factory MarketingLeadSourceStat.fromJson(Map<String, dynamic> json) =>
      _$MarketingLeadSourceStatFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingLeadSourceStatToJson(this);

  @override
  List<Object?> get props => [source, count];
}

@JsonSerializable()
class MarketingMonthlyTrend extends Equatable {
  final String month;

  @JsonKey(name: 'leads_count')
  final int leadsCount;

  @JsonKey(name: 'conversions_count')
  final int conversionsCount;

  const MarketingMonthlyTrend({
    required this.month,
    required this.leadsCount,
    required this.conversionsCount,
  });

  factory MarketingMonthlyTrend.fromJson(Map<String, dynamic> json) =>
      _$MarketingMonthlyTrendFromJson(json);

  Map<String, dynamic> toJson() => _$MarketingMonthlyTrendToJson(this);

  @override
  List<Object?> get props => [month, leadsCount, conversionsCount];
}
