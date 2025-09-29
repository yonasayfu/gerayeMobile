import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/injection.dart';
import '../../data/models/patient_model.dart';
import '../../core/network/dio_client.dart';
import 'persona_provider.dart';

final patientProfileProvider = FutureProvider.autoDispose<PatientModel?>((ref) async {
  final persona = ref.watch(mobilePersonaProvider);
  if (persona != MobilePersona.patient) {
    return null;
  }

  final dioClient = getIt<DioClient>();

  try {
    final response = await dioClient.get('/patients/me');
    if (response.statusCode != null && response.statusCode! >= 400) {
      return null;
    }

    final body = _mapOrNull(response.data);
    if (body == null) {
      return null;
    }

    final data = body['data'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(body['data'] as Map)
        : body;

    return PatientModel.fromJson(data);
  } catch (e) {
    return null;
  }
});

Map<String, dynamic>? _mapOrNull(dynamic value) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    return value.map((key, value) => MapEntry(key.toString(), value));
  }
  return null;
}
