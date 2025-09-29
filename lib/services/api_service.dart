import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Base URL - Change this to your actual backend URL
  static const String baseUrl = 'https://your-backend-api.com/api/v1';
  
  // API Endpoints
  static const String patientsEndpoint = '$baseUrl/patients';
  static const String appointmentsEndpoint = '$baseUrl/appointments';
  static const String staffEndpoint = '$baseUrl/staff';
  static const String messagesEndpoint = '$baseUrl/messages';
  static const String authEndpoint = '$baseUrl/auth';
  
  // Singleton pattern
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String? _authToken;
  
  // Set authentication token
  void setAuthToken(String token) {
    _authToken = token;
  }

  // Get headers with authentication
  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_authToken != null) 'Authorization': 'Bearer $_authToken',
  };

  // Generic HTTP methods
  Future<Map<String, dynamic>> _get(String url) async {
    try {
      final response = await http.get(Uri.parse(url), headers: _headers);
      return _handleResponse(response);
    } catch (e) {
      throw ApiException('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> _post(String url, Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: _headers,
        body: json.encode(data),
      );
      return _handleResponse(response);
    } catch (e) {
      throw ApiException('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> _put(String url, Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse(url),
        headers: _headers,
        body: json.encode(data),
      );
      return _handleResponse(response);
    } catch (e) {
      throw ApiException('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> _delete(String url) async {
    try {
      final response = await http.delete(Uri.parse(url), headers: _headers);
      return _handleResponse(response);
    } catch (e) {
      throw ApiException('Network error: $e');
    }
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    final data = json.decode(response.body);
    
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    } else {
      throw ApiException(data['message'] ?? 'Unknown error occurred');
    }
  }

  // AUTHENTICATION
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _post('$authEndpoint/login', {
      'email': email,
      'password': password,
    });
    
    if (response['token'] != null) {
      setAuthToken(response['token']);
    }
    
    return response;
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    return await _post('$authEndpoint/register', userData);
  }

  Future<void> logout() async {
    await _post('$authEndpoint/logout', {});
    _authToken = null;
  }

  // PATIENTS
  Future<List<Map<String, dynamic>>> getPatients() async {
    final response = await _get(patientsEndpoint);
    return List<Map<String, dynamic>>.from(response['data'] ?? []);
  }

  Future<Map<String, dynamic>> getPatient(String id) async {
    final response = await _get('$patientsEndpoint/$id');
    return response['data'];
  }

  Future<Map<String, dynamic>> createPatient(Map<String, dynamic> patientData) async {
    final response = await _post(patientsEndpoint, patientData);
    return response['data'];
  }

  Future<Map<String, dynamic>> updatePatient(String id, Map<String, dynamic> patientData) async {
    final response = await _put('$patientsEndpoint/$id', patientData);
    return response['data'];
  }

  Future<void> deletePatient(String id) async {
    await _delete('$patientsEndpoint/$id');
  }

  // APPOINTMENTS
  Future<List<Map<String, dynamic>>> getAppointments() async {
    final response = await _get(appointmentsEndpoint);
    return List<Map<String, dynamic>>.from(response['data'] ?? []);
  }

  Future<Map<String, dynamic>> createAppointment(Map<String, dynamic> appointmentData) async {
    final response = await _post(appointmentsEndpoint, appointmentData);
    return response['data'];
  }

  Future<Map<String, dynamic>> updateAppointment(String id, Map<String, dynamic> appointmentData) async {
    final response = await _put('$appointmentsEndpoint/$id', appointmentData);
    return response['data'];
  }

  Future<void> cancelAppointment(String id) async {
    await _put('$appointmentsEndpoint/$id/cancel', {});
  }

  // STAFF
  Future<List<Map<String, dynamic>>> getStaff() async {
    final response = await _get(staffEndpoint);
    return List<Map<String, dynamic>>.from(response['data'] ?? []);
  }

  Future<Map<String, dynamic>> createStaff(Map<String, dynamic> staffData) async {
    final response = await _post(staffEndpoint, staffData);
    return response['data'];
  }

  Future<Map<String, dynamic>> updateStaff(String id, Map<String, dynamic> staffData) async {
    final response = await _put('$staffEndpoint/$id', staffData);
    return response['data'];
  }

  // MESSAGES
  Future<List<Map<String, dynamic>>> getMessages() async {
    final response = await _get(messagesEndpoint);
    return List<Map<String, dynamic>>.from(response['data'] ?? []);
  }

  Future<Map<String, dynamic>> sendMessage(Map<String, dynamic> messageData) async {
    final response = await _post(messagesEndpoint, messageData);
    return response['data'];
  }

  Future<void> markMessageAsRead(String messageId) async {
    await _put('$messagesEndpoint/$messageId/read', {});
  }

  // PRESCRIPTIONS
  Future<List<Map<String, dynamic>>> getPrescriptions(String patientId) async {
    final response = await _get('$patientsEndpoint/$patientId/prescriptions');
    return List<Map<String, dynamic>>.from(response['data'] ?? []);
  }

  Future<Map<String, dynamic>> createPrescription(Map<String, dynamic> prescriptionData) async {
    final response = await _post('$patientsEndpoint/${prescriptionData['patient_id']}/prescriptions', prescriptionData);
    return response['data'];
  }

  // MEDICAL HISTORY
  Future<List<Map<String, dynamic>>> getMedicalHistory(String patientId) async {
    final response = await _get('$patientsEndpoint/$patientId/history');
    return List<Map<String, dynamic>>.from(response['data'] ?? []);
  }

  Future<Map<String, dynamic>> addMedicalRecord(String patientId, Map<String, dynamic> recordData) async {
    final response = await _post('$patientsEndpoint/$patientId/history', recordData);
    return response['data'];
  }

  // SYSTEM ANALYTICS
  Future<Map<String, dynamic>> getSystemAnalytics() async {
    final response = await _get('$baseUrl/analytics');
    return response['data'];
  }

  Future<Map<String, dynamic>> getSystemHealth() async {
    final response = await _get('$baseUrl/system/health');
    return response['data'];
  }

  // FILE UPLOAD
  Future<Map<String, dynamic>> uploadFile(String filePath, String endpoint) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/$endpoint'));
      request.headers.addAll(_headers);
      request.files.add(await http.MultipartFile.fromPath('file', filePath));
      
      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return json.decode(responseData);
      } else {
        throw ApiException('File upload failed');
      }
    } catch (e) {
      throw ApiException('File upload error: $e');
    }
  }

  // BACKUP & RESTORE
  Future<Map<String, dynamic>> createBackup() async {
    final response = await _post('$baseUrl/backup', {});
    return response['data'];
  }

  Future<void> restoreBackup(String backupId) async {
    await _post('$baseUrl/restore', {'backup_id': backupId});
  }

  // NOTIFICATIONS
  Future<void> sendNotification(Map<String, dynamic> notificationData) async {
    await _post('$baseUrl/notifications', notificationData);
  }

  // SEARCH
  Future<Map<String, dynamic>> search(String query, String type) async {
    final response = await _get('$baseUrl/search?q=$query&type=$type');
    return response['data'];
  }
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  
  @override
  String toString() => 'ApiException: $message';
}

// API Response Models
class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? message;
  final int? statusCode;

  ApiResponse({
    required this.success,
    this.data,
    this.message,
    this.statusCode,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json, T Function(dynamic) fromJson) {
    return ApiResponse<T>(
      success: json['success'] is bool ? json['success'] as bool : true,
      data: json['data'] != null ? fromJson(json['data']) : null,
      message: json['message']?.toString(),
      statusCode: json['status_code'] as int?,
    );
  }
}

// Configuration for different environments
class ApiConfig {
  static const String development = 'http://localhost:3000/api/v1';
  static const String staging = 'https://staging-api.gerayehealthcare.com/api/v1';
  static const String production = 'https://api.gerayehealthcare.com/api/v1';
  
  static String get currentBaseUrl {
    // You can change this based on your build configuration
    const environment = String.fromEnvironment('ENVIRONMENT', defaultValue: 'development');
    
    switch (environment) {
      case 'production':
        return production;
      case 'staging':
        return staging;
      default:
        return development;
    }
  }
}
