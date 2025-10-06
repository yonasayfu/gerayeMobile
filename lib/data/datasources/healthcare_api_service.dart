import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:injectable/injectable.dart';

import '../models/patient_model.dart';
import '../models/visit_service_model.dart';
import '../models/staff_model.dart';
import '../models/api_response_model.dart';
import '../models/pagination_model.dart';
import '../models/inventory_item_model.dart';
import '../models/inventory_request_model.dart';
import '../models/marketing_campaign_model.dart';
import '../models/marketing_lead_model.dart';
import '../models/marketing_analytics_model.dart';

part 'healthcare_api_service.g.dart';

@RestApi()
abstract class HealthcareApiService {
  @factoryMethod
  factory HealthcareApiService(Dio dio, {String baseUrl}) =
      _HealthcareApiService;

  // Patient APIs
  @GET('/patients')
  Future<ApiResponse<PaginationModel<PatientModel>>> getPatients({
    @Query('page') int? page,
    @Query('per_page') int? perPage,
    @Query('search') String? search,
    @Query('status') String? status,
    @Query('sort_by') String? sortBy,
    @Query('sort_order') String? sortOrder,
  });

  @GET('/patients/{id}')
  Future<ApiResponse<PatientModel>> getPatient(@Path('id') int id);

  @POST('/patients')
  Future<ApiResponse<PatientModel>> createPatient(
    @Body() Map<String, dynamic> patient,
  );

  @PATCH('/patients/{id}')
  Future<ApiResponse<PatientModel>> updatePatient(
    @Path('id') int id,
    @Body() Map<String, dynamic> patient,
  );

  @DELETE('/patients/{id}')
  Future<ApiResponse<String>> deletePatient(@Path('id') int id);

  // Visit Service APIs
  @GET('/visit-services')
  Future<ApiResponse<PaginationModel<VisitServiceModel>>> getVisitServices({
    @Query('page') int? page,
    @Query('per_page') int? perPage,
    @Query('patient_id') int? patientId,
    @Query('staff_id') int? staffId,
    @Query('status') String? status,
    @Query('service_type') String? serviceType,
    @Query('priority') String? priority,
    @Query('start_date') String? startDate,
    @Query('end_date') String? endDate,
  });

  @GET('/visit-services/{id}')
  Future<ApiResponse<VisitServiceModel>> getVisitService(@Path('id') int id);

  @POST('/visit-services')
  Future<ApiResponse<VisitServiceModel>> createVisitService(
    @Body() Map<String, dynamic> visitService,
  );

  @PATCH('/visit-services/{id}')
  Future<ApiResponse<VisitServiceModel>> updateVisitService(
    @Path('id') int id,
    @Body() Map<String, dynamic> visitService,
  );

  @POST('/visit-services/{id}/check-in')
  Future<ApiResponse<VisitServiceModel>> checkInVisit(
    @Path('id') int id,
    @Body() Map<String, dynamic> checkInData,
  );

  @POST('/visit-services/{id}/check-out')
  Future<ApiResponse<VisitServiceModel>> checkOutVisit(
    @Path('id') int id,
    @Body() Map<String, dynamic> checkOutData,
  );

  @POST('/visit-services/{id}/complete')
  Future<ApiResponse<VisitServiceModel>> completeVisit(
    @Path('id') int id,
    @Body() Map<String, dynamic> completionData,
  );

  @POST('/visit-services/{id}/cancel')
  Future<ApiResponse<dynamic>> cancelVisit(
    @Path('id') int id,
    @Body() Map<String, dynamic> cancelData,
  );

  // Staff APIs
  @GET('/staff')
  Future<ApiResponse<PaginationModel<StaffModel>>> getStaff({
    @Query('page') int? page,
    @Query('per_page') int? perPage,
    @Query('search') String? search,
    @Query('specialization') String? specialization,
    @Query('status') String? status,
    @Query('availability_status') String? availabilityStatus,
  });

  @GET('/staff/{id}')
  Future<ApiResponse<StaffModel>> getStaffMember(@Path('id') int id);

  @PATCH('/staff/{id}')
  Future<ApiResponse<StaffModel>> updateStaffAvailability(
    @Path('id') int id,
    @Body() Map<String, dynamic> availabilityData,
  );

  @GET('/staff/{id}/schedule')
  Future<ApiResponse<List<VisitServiceModel>>> getStaffSchedule(
    @Path('id') int id,
    @Query('start_date') String startDate,
    @Query('end_date') String endDate,
  );

  // Marketing APIs
  @GET('/marketing/campaigns')
  Future<ApiResponse<PaginationModel<MarketingCampaignModel>>> getMarketingCampaigns({
    @Query('page') int? page,
    @Query('per_page') int? perPage,
    @Query('search') String? search,
    @Query('status') String? status,
    @Query('platform_id') int? platformId,
    @Query('assigned_staff_id') int? assignedStaffId,
    @Query('start_date') String? startDate,
    @Query('end_date') String? endDate,
    @Query('sort_by') String? sortBy,
    @Query('sort_order') String? sortOrder,
  });

  @GET('/marketing/leads')
  Future<ApiResponse<PaginationModel<MarketingLeadModel>>> getMarketingLeads({
    @Query('page') int? page,
    @Query('per_page') int? perPage,
    @Query('search') String? search,
    @Query('status') String? status,
    @Query('campaign_id') int? campaignId,
    @Query('source') String? source,
    @Query('converted') bool? converted,
  });

  @POST('/marketing/leads')
  Future<ApiResponse<MarketingLeadModel>> createLead(
    @Body() Map<String, dynamic> lead,
  );

  @POST('/marketing/leads/{id}/convert')
  Future<ApiResponse<dynamic>> convertLead(
    @Path('id') int id,
    @Body() Map<String, dynamic> conversionData,
  );

  @GET('/marketing/analytics')
  Future<ApiResponse<MarketingAnalyticsModel>> getMarketingAnalytics({
    @Query('start_date') String? startDate,
    @Query('end_date') String? endDate,
  });

  // Inventory APIs
  @GET('/inventory/items')
  Future<ApiResponse<PaginationModel<InventoryItemModel>>> getInventoryItems({
    @Query('page') int? page,
    @Query('per_page') int? perPage,
    @Query('search') String? search,
    @Query('category') String? category,
    @Query('status') String? status,
    @Query('low_stock') bool? lowStock,
  });

  @POST('/inventory/items/{id}/adjust-stock')
  Future<ApiResponse<dynamic>> adjustInventoryStock(
    @Path('id') int id,
    @Body() Map<String, dynamic> adjustmentData,
  );

  @GET('/inventory/requests')
  Future<ApiResponse<PaginationModel<InventoryRequestModel>>> getInventoryRequests({
    @Query('page') int? page,
    @Query('per_page') int? perPage,
    @Query('status') String? status,
    @Query('requester_id') int? requesterId,
    @Query('start_date') String? startDate,
    @Query('end_date') String? endDate,
  });

  @POST('/inventory/requests')
  Future<ApiResponse<dynamic>> createInventoryRequest(
    @Body() Map<String, dynamic> request,
  );

  // Insurance APIs
  @GET('/insurance/policies')
  Future<ApiResponse<PaginationModel<dynamic>>> getInsurancePolicies({
    @Query('page') int? page,
    @Query('per_page') int? perPage,
    @Query('patient_id') int? patientId,
    @Query('company_id') int? companyId,
    @Query('status') String? status,
  });

  @GET('/insurance/claims')
  Future<ApiResponse<PaginationModel<dynamic>>> getInsuranceClaims({
    @Query('page') int? page,
    @Query('per_page') int? perPage,
    @Query('patient_id') int? patientId,
    @Query('policy_id') int? policyId,
    @Query('status') String? status,
  });

  @POST('/insurance/claims')
  Future<ApiResponse<dynamic>> createInsuranceClaim(
    @Body() Map<String, dynamic> claim,
  );

  // Analytics APIs
  @GET('/analytics/dashboard')
  Future<ApiResponse<dynamic>> getDashboardAnalytics({
    @Query('period') String? period,
  });

  @GET('/analytics/patients')
  Future<ApiResponse<dynamic>> getPatientAnalytics({
    @Query('start_date') String? startDate,
    @Query('end_date') String? endDate,
  });

  @GET('/analytics/visits')
  Future<ApiResponse<dynamic>> getVisitAnalytics({
    @Query('start_date') String? startDate,
    @Query('end_date') String? endDate,
  });

  @GET('/analytics/revenue')
  Future<ApiResponse<dynamic>> getRevenueAnalytics({
    @Query('start_date') String? startDate,
    @Query('end_date') String? endDate,
  });

  @GET('/analytics/staff')
  Future<ApiResponse<dynamic>> getStaffAnalytics({
    @Query('start_date') String? startDate,
    @Query('end_date') String? endDate,
  });

  // Bulk Operations APIs
  @POST('/bulk/patients')
  Future<ApiResponse<dynamic>> bulkCreatePatients(
    @Body() Map<String, dynamic> data,
  );

  @PUT('/bulk/patients')
  Future<ApiResponse<dynamic>> bulkUpdatePatients(
    @Body() Map<String, dynamic> data,
  );

  @POST('/bulk/export')
  Future<ApiResponse<dynamic>> bulkExport(
    @Body() Map<String, dynamic> exportData,
  );

  // Messaging APIs
  @GET('/messages/threads')
  Future<ApiResponse<PaginationModel<dynamic>>> getMessageThreads({
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @GET('/messages/threads/{userId}')
  Future<ApiResponse<PaginationModel<dynamic>>> getMessageThread(
    @Path('userId') int userId,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  );

  @POST('/messages/threads/{userId}/messages')
  Future<ApiResponse<dynamic>> sendMessage(
    @Path('userId') int userId,
    @Body() Map<String, dynamic> message,
  );

  // Notification APIs
  @GET('/notifications')
  Future<ApiResponse<PaginationModel<dynamic>>> getNotifications({
    @Query('page') int? page,
    @Query('per_page') int? perPage,
    @Query('unread_only') bool? unreadOnly,
  });

  @POST('/notifications/{id}/read')
  Future<ApiResponse<String>> markNotificationAsRead(@Path('id') int id);

  @POST('/push-tokens')
  Future<ApiResponse<String>> registerPushToken(
    @Body() Map<String, dynamic> tokenData,
  );

  // File Upload APIs (temporarily disabled in interface for build)
}
