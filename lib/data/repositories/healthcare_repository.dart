import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../core/constants/app_constants.dart';
import '../../core/error/failures.dart';
import '../../core/network/network_info.dart';
import '../../core/storage/local_storage_service.dart';
import '../../core/sync/background_sync_service.dart';
import '../../core/sync/sync_service.dart';
import '../datasources/healthcare_api_service.dart';
import '../models/patient_model.dart';
import '../models/visit_service_model.dart';
import '../models/staff_model.dart';
import '../models/api_response_model.dart';
import '../models/pagination_model.dart';
import '../models/notification_model.dart';
import '../models/inventory_item_model.dart';
import '../models/inventory_request_model.dart';
import '../models/marketing_campaign_model.dart';
import '../models/marketing_lead_model.dart';
import '../models/marketing_analytics_model.dart';

abstract class HealthcareRepository {
  // Patient operations
  Future<Either<Failure, PaginationModel<PatientModel>>> getPatients({
    int? page,
    int? perPage,
    String? search,
    String? status,
    String? sortBy,
    String? sortOrder,
  });

  Future<Either<Failure, PatientModel>> getPatient(int id);
  Future<Either<Failure, PatientModel>> createPatient(Map<String, dynamic> patient);
  Future<Either<Failure, PatientModel>> updatePatient(int id, Map<String, dynamic> patient);
  Future<Either<Failure, void>> deletePatient(int id);

  // Visit operations
  Future<Either<Failure, PaginationModel<VisitServiceModel>>> getVisitServices({
    int? page,
    int? perPage,
    int? patientId,
    int? staffId,
    String? status,
    String? serviceType,
    String? priority,
    String? startDate,
    String? endDate,
  });

  Future<Either<Failure, VisitServiceModel>> getVisitService(int id);
  Future<Either<Failure, VisitServiceModel>> createVisitService(Map<String, dynamic> visitService);
  Future<Either<Failure, VisitServiceModel>> updateVisitService(int id, Map<String, dynamic> visitService);
  Future<Either<Failure, VisitServiceModel>> checkInVisit(int id, Map<String, dynamic> checkInData);
  Future<Either<Failure, VisitServiceModel>> checkOutVisit(int id, Map<String, dynamic> checkOutData);
  Future<Either<Failure, VisitServiceModel>> completeVisit(int id, Map<String, dynamic> completionData);
  Future<Either<Failure, void>> cancelVisit(int id, {String? reason});

  // Staff operations
  Future<Either<Failure, PaginationModel<StaffModel>>> getStaff({
    int? page,
    int? perPage,
    String? search,
    String? specialization,
    String? status,
    String? availabilityStatus,
  });

  Future<Either<Failure, StaffModel>> getStaffMember(int id);
  Future<Either<Failure, StaffModel>> updateStaffAvailability(int id, Map<String, dynamic> availabilityData);
  Future<Either<Failure, List<VisitServiceModel>>> getStaffSchedule(int id, String startDate, String endDate);

  // Analytics operations
  Future<Either<Failure, Map<String, dynamic>>> getDashboardAnalytics({String? period});
  Future<Either<Failure, Map<String, dynamic>>> getPatientAnalytics({String? startDate, String? endDate});
  Future<Either<Failure, Map<String, dynamic>>> getVisitAnalytics({String? startDate, String? endDate});
  Future<Either<Failure, Map<String, dynamic>>> getRevenueAnalytics({String? startDate, String? endDate});
  Future<Either<Failure, Map<String, dynamic>>> getStaffAnalytics({String? startDate, String? endDate});

  // Marketing operations
  Future<Either<Failure, PaginationModel<MarketingCampaignModel>>> getMarketingCampaigns({
    int? page,
    int? perPage,
    String? search,
    String? status,
    int? platformId,
    int? assignedStaffId,
    String? startDate,
    String? endDate,
    String? sortBy,
    String? sortOrder,
  });

  Future<Either<Failure, PaginationModel<MarketingLeadModel>>> getMarketingLeads({
    int? page,
    int? perPage,
    String? search,
    String? status,
    int? campaignId,
    String? source,
    bool? converted,
  });

  Future<Either<Failure, MarketingLeadModel>> createLead(Map<String, dynamic> lead);
  Future<Either<Failure, PatientModel>> convertLead(int id, Map<String, dynamic> conversionData);
  Future<Either<Failure, MarketingAnalyticsModel>> getMarketingAnalytics({
    String? startDate,
    String? endDate,
  });

  // Inventory operations
  Future<Either<Failure, PaginationModel<InventoryItemModel>>> getInventoryItems({
    int? page,
    int? perPage,
    String? search,
    String? category,
    String? status,
    bool? lowStock,
  });

  Future<Either<Failure, InventoryItemModel>> adjustInventoryStock(int id, Map<String, dynamic> adjustmentData);
  Future<Either<Failure, PaginationModel<InventoryRequestModel>>> getInventoryRequests({
    int? page,
    int? perPage,
    String? status,
    int? requesterId,
    String? startDate,
    String? endDate,
  });

  Future<Either<Failure, InventoryRequestModel>> createInventoryRequest(Map<String, dynamic> request);

  // Insurance operations
  Future<Either<Failure, PaginationModel<dynamic>>> getInsurancePolicies({
    int? page,
    int? perPage,
    int? patientId,
    int? companyId,
    String? status,
  });

  Future<Either<Failure, PaginationModel<dynamic>>> getInsuranceClaims({
    int? page,
    int? perPage,
    int? patientId,
    int? policyId,
    String? status,
  });

  Future<Either<Failure, dynamic>> createInsuranceClaim(Map<String, dynamic> claim);

  // Messaging operations
  Future<Either<Failure, PaginationModel<dynamic>>> getMessageThreads({
    int? page,
    int? perPage,
  });

  Future<Either<Failure, PaginationModel<dynamic>>> getMessageThread(
    int userId, {
    int? page,
    int? perPage,
  });

  Future<Either<Failure, dynamic>> sendMessage(int userId, Map<String, dynamic> message);

  // Notification operations
  Future<Either<Failure, PaginationModel<NotificationModel>>> getNotifications({
    int? page,
    int? perPage,
    bool? unreadOnly,
  });

  Future<Either<Failure, void>> markNotificationAsRead(int id);
  Future<Either<Failure, void>> registerPushToken(Map<String, dynamic> tokenData);

  // Bulk operations
  Future<Either<Failure, Map<String, dynamic>>> bulkCreatePatients(Map<String, dynamic> data);
  Future<Either<Failure, Map<String, dynamic>>> bulkUpdatePatients(Map<String, dynamic> data);
  Future<Either<Failure, Map<String, dynamic>>> bulkExport(Map<String, dynamic> exportData);
}

@LazySingleton(as: HealthcareRepository)
class HealthcareRepositoryImpl implements HealthcareRepository {
  final HealthcareApiService _apiService;
  final NetworkInfo _networkInfo;
  final OfflineQueueManager _offlineQueueManager;
  final LocalStorageService _localStorage;
  static const String _offlineMessage = AppConstants.offlineQueueMessage;

  HealthcareRepositoryImpl(
    this._apiService,
    this._networkInfo,
    this._offlineQueueManager,
    this._localStorage,
  );

  @override
  Future<Either<Failure, PaginationModel<PatientModel>>> getPatients({
    int? page,
    int? perPage,
    String? search,
    String? status,
    String? sortBy,
    String? sortOrder,
  }) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.getPatients(
          page: page,
          perPage: perPage,
          search: search,
          status: status,
          sortBy: sortBy,
          sortOrder: sortOrder,
        );

        if (response.success && response.data != null) {
          try {
            final payload = jsonEncode(
              response.data!.toJson((patient) => patient.toJson()),
            );
            await _localStorage.cachePatients(payload);
          } catch (_) {}

          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to fetch patients'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    }

    final cached = _localStorage.getCachedPatients();
    if (cached != null) {
      try {
        final decoded = jsonDecode(cached) as Map<String, dynamic>;
        final cachedResult = PaginationModel.fromJson(
          decoded,
          (json) => PatientModel.fromJson(
            Map<String, dynamic>.from(json as Map),
          ),
        );
        return Right(cachedResult);
      } catch (_) {}
    }

    return Left(NetworkFailure('No internet connection'));
  }

  @override
  Future<Either<Failure, PatientModel>> getPatient(int id) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.getPatient(id);

        if (response.success && response.data != null) {
          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to fetch patient'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, PatientModel>> createPatient(Map<String, dynamic> patient) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.createPatient(patient);

        if (response.success && response.data != null) {
          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to create patient'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    }

    final queued = await _queuePatientCreate(patient);
    return Right(queued);
  }

  @override
  Future<Either<Failure, PatientModel>> updatePatient(int id, Map<String, dynamic> patient) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.updatePatient(id, patient);

        if (response.success && response.data != null) {
          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to update patient'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    }

    final queued = await _queuePatientUpdate(id, patient);
    return Right(queued);
  }

  @override
  Future<Either<Failure, void>> deletePatient(int id) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.deletePatient(id);

        if (response.success) {
          return const Right(null);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to delete patient'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    }

    await _offlineQueueManager.queueOfflineOperation(
      'patients',
      SyncOperation.delete,
      {'id': id},
    );
    return const Right(null);
  }

  @override
  Future<Either<Failure, PaginationModel<VisitServiceModel>>> getVisitServices({
    int? page,
    int? perPage,
    int? patientId,
    int? staffId,
    String? status,
    String? serviceType,
    String? priority,
    String? startDate,
    String? endDate,
  }) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.getVisitServices(
          page: page,
          perPage: perPage,
          patientId: patientId,
          staffId: staffId,
          status: status,
          serviceType: serviceType,
          priority: priority,
          startDate: startDate,
          endDate: endDate,
        );

        if (response.success && response.data != null) {
          try {
            final payload = jsonEncode(
              response.data!.toJson((visit) => visit.toJson()),
            );
            await _localStorage.cacheVisits(payload);
          } catch (_) {}

          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to fetch visits'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    }

    final cached = _localStorage.getCachedVisits();
    if (cached != null) {
      try {
        final decoded = jsonDecode(cached) as Map<String, dynamic>;
        final cachedResult = PaginationModel.fromJson(
          decoded,
          (json) => VisitServiceModel.fromJson(
            Map<String, dynamic>.from(json as Map),
          ),
        );
        return Right(cachedResult);
      } catch (_) {}
    }

    return Left(NetworkFailure('No internet connection'));
  }

  @override
  Future<Either<Failure, VisitServiceModel>> getVisitService(int id) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.getVisitService(id);

        if (response.success && response.data != null) {
          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to fetch visit'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, VisitServiceModel>> createVisitService(Map<String, dynamic> visitService) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.createVisitService(visitService);

        if (response.success && response.data != null) {
          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to create visit'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, VisitServiceModel>> updateVisitService(int id, Map<String, dynamic> visitService) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.updateVisitService(id, visitService);

        if (response.success && response.data != null) {
          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to update visit'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, VisitServiceModel>> checkInVisit(int id, Map<String, dynamic> checkInData) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.checkInVisit(id, checkInData);

        if (response.success && response.data != null) {
          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to check in'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, VisitServiceModel>> checkOutVisit(int id, Map<String, dynamic> checkOutData) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.checkOutVisit(id, checkOutData);

        if (response.success && response.data != null) {
          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to check out'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, VisitServiceModel>> completeVisit(int id, Map<String, dynamic> completionData) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.completeVisit(id, completionData);

        if (response.success && response.data != null) {
          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to complete visit'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, void>> cancelVisit(int id, {String? reason}) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.cancelVisit(id, {
          if (reason != null && reason.isNotEmpty) 'cancellation_reason': reason,
        });

        if (response.success) {
          return const Right(null);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to cancel visit'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    }

    return Left(NetworkFailure('No internet connection'));
  }

  // Staff operations implementation
  @override
  Future<Either<Failure, PaginationModel<StaffModel>>> getStaff({
    int? page,
    int? perPage,
    String? search,
    String? specialization,
    String? status,
    String? availabilityStatus,
  }) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.getStaff(
          page: page,
          perPage: perPage,
          search: search,
          specialization: specialization,
          status: status,
          availabilityStatus: availabilityStatus,
        );

        if (response.success && response.data != null) {
          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to fetch staff'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, StaffModel>> getStaffMember(int id) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.getStaffMember(id);

        if (response.success && response.data != null) {
          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to fetch staff member'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, StaffModel>> updateStaffAvailability(int id, Map<String, dynamic> availabilityData) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.updateStaffAvailability(id, availabilityData);

        if (response.success && response.data != null) {
          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to update availability'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    }

    await _offlineQueueManager.queueOfflineOperation(
      'staff',
      SyncOperation.update,
      {
        'id': id,
        ...availabilityData,
      },
    );

    return Left(NetworkFailure(_offlineMessage));
  }

  @override
  Future<Either<Failure, List<VisitServiceModel>>> getStaffSchedule(int id, String startDate, String endDate) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.getStaffSchedule(id, startDate, endDate);

        if (response.success && response.data != null) {
          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to fetch schedule'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return Left(NetworkFailure('No internet connection'));
    }
  }

  // Analytics operations implementation
  @override
  Future<Either<Failure, Map<String, dynamic>>> getDashboardAnalytics({String? period}) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.getDashboardAnalytics(period: period);

        if (response.success && response.data != null) {
          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to fetch analytics'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return Left(NetworkFailure('No internet connection'));
    }
  }

  // Implement remaining methods following the same pattern...
  // For brevity, I'll implement a few key ones and the rest follow the same structure

  @override
  Future<Either<Failure, Map<String, dynamic>>> getPatientAnalytics({String? startDate, String? endDate}) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.getPatientAnalytics(startDate: startDate, endDate: endDate);
        if (response.success && response.data != null) {
          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to fetch patient analytics'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getVisitAnalytics({String? startDate, String? endDate}) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.getVisitAnalytics(startDate: startDate, endDate: endDate);
        if (response.success && response.data != null) {
          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to fetch visit analytics'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getRevenueAnalytics({String? startDate, String? endDate}) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.getRevenueAnalytics(startDate: startDate, endDate: endDate);
        if (response.success && response.data != null) {
          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to fetch revenue analytics'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getStaffAnalytics({String? startDate, String? endDate}) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.getStaffAnalytics(startDate: startDate, endDate: endDate);
        if (response.success && response.data != null) {
          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to fetch staff analytics'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, PaginationModel<MarketingCampaignModel>>> getMarketingCampaigns({
    int? page,
    int? perPage,
    String? search,
    String? status,
    int? platformId,
    int? assignedStaffId,
    String? startDate,
    String? endDate,
    String? sortBy,
    String? sortOrder,
  }) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.getMarketingCampaigns(
          page: page,
          perPage: perPage,
          search: search,
          status: status,
          platformId: platformId,
          assignedStaffId: assignedStaffId,
          startDate: startDate,
          endDate: endDate,
          sortBy: sortBy,
          sortOrder: sortOrder,
        );

        if (response.success && response.data != null) {
          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to fetch marketing campaigns'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    }

    return Left(NetworkFailure('No internet connection'));
  }

  @override
  Future<Either<Failure, PaginationModel<MarketingLeadModel>>> getMarketingLeads({
    int? page,
    int? perPage,
    String? search,
    String? status,
    int? campaignId,
    String? source,
    bool? converted,
  }) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.getMarketingLeads(
          page: page,
          perPage: perPage,
          search: search,
          status: status,
          campaignId: campaignId,
          source: source,
          converted: converted,
        );

        if (response.success && response.data != null) {
          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to fetch marketing leads'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    }

    return Left(NetworkFailure('No internet connection'));
  }

  @override
  Future<Either<Failure, MarketingLeadModel>> createLead(Map<String, dynamic> lead) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.createLead(lead);
        if (response.success && response.data != null) {
          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to create lead'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    }

    return Left(NetworkFailure('No internet connection'));
  }

  @override
  Future<Either<Failure, PatientModel>> convertLead(int id, Map<String, dynamic> conversionData) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.convertLead(id, conversionData);

        if (response.success) {
          final Map<String, dynamic>? data = response.data ??
              (response.raw['data'] is Map<String, dynamic>
                  ? Map<String, dynamic>.from(response.raw['data'] as Map)
                  : null);

          if (data != null) {
            final patientPayload = data['patient'];
            if (patientPayload is Map<String, dynamic>) {
              return Right(PatientModel.fromJson(Map<String, dynamic>.from(patientPayload)));
            }
          }

          return Left(ServerFailure('Failed to parse converted patient data'));
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to convert lead'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    }

    return Left(NetworkFailure('No internet connection'));
  }

  @override
  Future<Either<Failure, MarketingAnalyticsModel>> getMarketingAnalytics({
    String? startDate,
    String? endDate,
  }) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.getMarketingAnalytics(
          startDate: startDate,
          endDate: endDate,
        );

        if (response.success && response.data != null) {
          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to fetch marketing analytics'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    }

    return Left(NetworkFailure('No internet connection'));
  }

  @override
  Future<Either<Failure, PaginationModel<InventoryItemModel>>> getInventoryItems({
    int? page,
    int? perPage,
    String? search,
    String? category,
    String? status,
    bool? lowStock,
  }) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.getInventoryItems(
          page: page,
          perPage: perPage,
          search: search,
          category: category,
          status: status,
          lowStock: lowStock,
        );

        if (response.success && response.data != null) {
          try {
            final payload = jsonEncode(
              response.data!.toJson((item) => item.toJson()),
            );
            await _localStorage.cacheInventoryItems(payload);
          } catch (_) {}

          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to fetch inventory items'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    }

    final cached = _localStorage.getCachedInventoryItems();
    if (cached != null) {
      try {
        final decoded = jsonDecode(cached) as Map<String, dynamic>;
        final cachedResult = PaginationModel.fromJson(
          decoded,
          (json) => InventoryItemModel.fromJson(
            Map<String, dynamic>.from(json as Map),
          ),
        );
        return Right(cachedResult);
      } catch (_) {}
    }

    return Left(NetworkFailure('No internet connection'));
  }

  @override
  Future<Either<Failure, InventoryItemModel>> adjustInventoryStock(
    int id,
    Map<String, dynamic> adjustmentData,
  ) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.adjustInventoryStock(id, adjustmentData);

        if (response.success) {
          final decoded = response.data ?? response.raw['data'];
          Map<String, dynamic>? itemJson;

          if (decoded is Map<String, dynamic>) {
            if (decoded['item'] is Map<String, dynamic>) {
              itemJson = Map<String, dynamic>.from(decoded['item'] as Map);
            } else {
              itemJson = Map<String, dynamic>.from(decoded);
            }
          } else if (response.raw['item'] is Map<String, dynamic>) {
            itemJson = Map<String, dynamic>.from(response.raw['item'] as Map);
          }

          if (itemJson != null) {
            return Right(InventoryItemModel.fromJson(itemJson));
          }

          return Left(ServerFailure('Failed to parse inventory item from response'));
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to adjust stock'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    }

    await _offlineQueueManager.queueOfflineOperation(
      'inventory_adjustments',
      SyncOperation.create,
      {
        'item_id': id,
        ...adjustmentData,
      },
    );

    return Left(NetworkFailure(_offlineMessage));
  }

  @override
  Future<Either<Failure, PaginationModel<InventoryRequestModel>>> getInventoryRequests({
    int? page,
    int? perPage,
    String? status,
    int? requesterId,
    String? startDate,
    String? endDate,
  }) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.getInventoryRequests(
          page: page,
          perPage: perPage,
          status: status,
          requesterId: requesterId,
          startDate: startDate,
          endDate: endDate,
        );

        if (response.success && response.data != null) {
          return Right(response.data!);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to fetch inventory requests'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    }

    return Left(NetworkFailure('No internet connection'));
  }

  @override
  Future<Either<Failure, InventoryRequestModel>> createInventoryRequest(
    Map<String, dynamic> request,
  ) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.createInventoryRequest(request);

        if (response.success) {
          final decoded = response.data ?? response.raw['data'];
          Map<String, dynamic>? requestJson;

          if (decoded is Map<String, dynamic>) {
            if (decoded['request'] is Map<String, dynamic>) {
              requestJson = Map<String, dynamic>.from(decoded['request'] as Map);
            } else {
              requestJson = Map<String, dynamic>.from(decoded);
            }
          } else if (response.raw['request'] is Map<String, dynamic>) {
            requestJson = Map<String, dynamic>.from(response.raw['request'] as Map);
          }

          if (requestJson != null) {
            return Right(InventoryRequestModel.fromJson(requestJson));
          }

          return Left(ServerFailure('Failed to parse inventory request from response'));
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to create inventory request'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    }

    final queued = await _queueInventoryRequest(request);
    return Right(queued);
  }

  @override
  Future<Either<Failure, PaginationModel<dynamic>>> getInsurancePolicies({int? page, int? perPage, int? patientId, int? companyId, String? status}) async {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, PaginationModel<dynamic>>> getInsuranceClaims({int? page, int? perPage, int? patientId, int? policyId, String? status}) async {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, dynamic>> createInsuranceClaim(Map<String, dynamic> claim) async {
    throw UnimplementedError();
  }

  Future<PatientModel> _queuePatientCreate(Map<String, dynamic> patient) async {
    final tempId = -DateTime.now().millisecondsSinceEpoch;
    final payload = _normalizePatientPayload(patient, id: tempId);

    await _offlineQueueManager.queueOfflineOperation(
      'patients',
      SyncOperation.create,
      payload,
    );

    return PatientModel.fromJson(payload);
  }

  Future<PatientModel> _queuePatientUpdate(int id, Map<String, dynamic> patient) async {
    final payload = _normalizePatientPayload(patient, id: id);

    await _offlineQueueManager.queueOfflineOperation(
      'patients',
      SyncOperation.update,
      payload,
    );

    return PatientModel.fromJson(payload);
  }

  Map<String, dynamic> _normalizePatientPayload(
    Map<String, dynamic> source, {
    required int id,
  }) {
    final nowIso = DateTime.now().toIso8601String();
    final payload = <String, dynamic>{...source};

    final fullName = (payload['full_name'] ?? payload['fullName'] ?? '').toString().trim();

    payload
      ..['id'] = id
      ..['full_name'] = fullName.isEmpty ? 'Unnamed Patient' : fullName
      ..['status'] = (payload['status'] ?? 'pending_sync').toString()
      ..['created_at'] = payload['created_at'] ?? nowIso
      ..['updated_at'] = nowIso;

    // Ensure numeric fields are cast to double where required
    if (payload['height'] is int) {
      payload['height'] = (payload['height'] as int).toDouble();
    }
    if (payload['weight'] is int) {
      payload['weight'] = (payload['weight'] as int).toDouble();
    }
    if (payload['acquisition_cost'] is int) {
      payload['acquisition_cost'] = (payload['acquisition_cost'] as int).toDouble();
    }

    return payload;
  }

  Future<InventoryRequestModel> _queueInventoryRequest(
    Map<String, dynamic> request,
  ) async {
    final tempId = -DateTime.now().millisecondsSinceEpoch;
    final nowIso = DateTime.now().toIso8601String();
    final payload = <String, dynamic>{...request, 'id': tempId};

    await _offlineQueueManager.queueOfflineOperation(
      'inventory_requests',
      SyncOperation.create,
      payload,
    );

    final items = (request['items'] as List?)?.cast<Map<String, dynamic>>();
    final item = items != null && items.isNotEmpty ? items.first : <String, dynamic>{};
    final itemId = item['inventory_item_id'] as int? ?? 0;
    final quantityRequested = item['quantity_requested'] as int? ?? 0;

    final requestJson = <String, dynamic>{
      'id': tempId,
      'item_id': itemId,
      'quantity_requested': quantityRequested,
      'quantity_approved': null,
      'reason': request['purpose'] ?? request['notes'],
      'status': (request['status'] ?? 'pending').toString(),
      'priority': (request['priority'] ?? 'normal').toString(),
      'requester_id': null,
      'approver_id': null,
      'needed_by_date': request['needed_by_date'],
      'approved_at': null,
      'fulfilled_at': null,
      'created_at': nowIso,
      'updated_at': nowIso,
      'item': null,
      'requester': null,
      'approver': null,
    };

    return InventoryRequestModel.fromJson(requestJson);
  }

  @override
  Future<Either<Failure, PaginationModel<dynamic>>> getMessageThreads({int? page, int? perPage}) async {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, PaginationModel<dynamic>>> getMessageThread(int userId, {int? page, int? perPage}) async {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, dynamic>> sendMessage(int userId, Map<String, dynamic> message) async {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, PaginationModel<NotificationModel>>> getNotifications({
    int? page,
    int? perPage,
    bool? unreadOnly,
  }) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.getNotifications(
          page: page,
          perPage: perPage,
          unreadOnly: unreadOnly,
        );

        if (response.success && response.data != null) {
          final pagination = response.data!;
          final notifications = pagination.data
              .map((item) => NotificationModel.fromJson(_ensureMap(item)))
              .toList();

          final mapped = PaginationModel<NotificationModel>(
            currentPage: pagination.currentPage,
            lastPage: pagination.lastPage,
            perPage: pagination.perPage,
            total: pagination.total,
            hasMore: pagination.hasMore,
            data: notifications,
          );

          return Right(mapped);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to fetch notifications'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, void>> markNotificationAsRead(int id) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.markNotificationAsRead(id);

        if (response.success) {
          return const Right(null);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to mark notification as read'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, void>> registerPushToken(Map<String, dynamic> tokenData) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _apiService.registerPushToken(tokenData);

        if (response.success) {
          return const Right(null);
        } else {
          return Left(ServerFailure(response.message ?? 'Failed to register push token'));
        }
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> bulkCreatePatients(Map<String, dynamic> data) async {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> bulkUpdatePatients(Map<String, dynamic> data) async {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> bulkExport(Map<String, dynamic> exportData) async {
    if (!await _networkInfo.isConnected) {
      return Left(NetworkFailure('No internet connection'));
    }

    try {
      final response = await _apiService.bulkExport(exportData);

      if (!response.success) {
        return Left(ServerFailure(response.message ?? 'Failed to export data'));
      }

      if (response.data is Map<String, dynamic>) {
        return Right(Map<String, dynamic>.from(response.data as Map));
      }

      return Right(_ensureMap(response.raw));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Map<String, dynamic> _ensureMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return value.map((key, value) => MapEntry(key.toString(), value));
    }
    return {};
  }
}
