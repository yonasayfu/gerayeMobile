import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class DataService {
  static const String _patientsKey = 'patients';
  static const String _appointmentsKey = 'appointments';
  static const String _staffKey = 'staff';
  static const String _messagesKey = 'messages';
  static const String _prescriptionsKey = 'prescriptions';
  static const String _medicalHistoryKey = 'medical_history';

  // Singleton pattern
  static final DataService _instance = DataService._internal();
  factory DataService() => _instance;
  DataService._internal();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _initializeDefaultData();
  }

  // Initialize with default data if empty
  Future<void> _initializeDefaultData() async {
    if (_prefs!.getString(_patientsKey) == null) {
      await _saveDefaultPatients();
    }
    if (_prefs!.getString(_appointmentsKey) == null) {
      await _saveDefaultAppointments();
    }
    if (_prefs!.getString(_staffKey) == null) {
      await _saveDefaultStaff();
    }
    if (_prefs!.getString(_messagesKey) == null) {
      await _saveDefaultMessages();
    }
  }

  // PATIENTS
  Future<List<Map<String, dynamic>>> getPatients() async {
    final String? patientsJson = _prefs!.getString(_patientsKey);
    if (patientsJson == null) return [];
    final List<dynamic> patientsList = json.decode(patientsJson);
    return patientsList.cast<Map<String, dynamic>>();
  }

  Future<void> savePatients(List<Map<String, dynamic>> patients) async {
    await _prefs!.setString(_patientsKey, json.encode(patients));
  }

  Future<void> addPatient(Map<String, dynamic> patient) async {
    final patients = await getPatients();
    patient['id'] = DateTime.now().millisecondsSinceEpoch.toString();
    patient['created_at'] = DateTime.now().toIso8601String();
    patients.add(patient);
    await savePatients(patients);
  }

  Future<void> updatePatient(String id, Map<String, dynamic> updatedPatient) async {
    final patients = await getPatients();
    final index = patients.indexWhere((p) => p['id'] == id);
    if (index != -1) {
      patients[index] = {...patients[index], ...updatedPatient};
      await savePatients(patients);
    }
  }

  Future<void> deletePatient(String id) async {
    final patients = await getPatients();
    patients.removeWhere((p) => p['id'] == id);
    await savePatients(patients);
  }

  // APPOINTMENTS
  Future<List<Map<String, dynamic>>> getAppointments() async {
    final String? appointmentsJson = _prefs!.getString(_appointmentsKey);
    if (appointmentsJson == null) return [];
    final List<dynamic> appointmentsList = json.decode(appointmentsJson);
    return appointmentsList.cast<Map<String, dynamic>>();
  }

  Future<void> saveAppointments(List<Map<String, dynamic>> appointments) async {
    await _prefs!.setString(_appointmentsKey, json.encode(appointments));
  }

  Future<void> addAppointment(Map<String, dynamic> appointment) async {
    final appointments = await getAppointments();
    appointment['id'] = DateTime.now().millisecondsSinceEpoch.toString();
    appointment['created_at'] = DateTime.now().toIso8601String();
    appointments.add(appointment);
    await saveAppointments(appointments);
  }

  Future<void> updateAppointment(String id, Map<String, dynamic> updatedAppointment) async {
    final appointments = await getAppointments();
    final index = appointments.indexWhere((a) => a['id'] == id);
    if (index != -1) {
      appointments[index] = {...appointments[index], ...updatedAppointment};
      await saveAppointments(appointments);
    }
  }

  // STAFF
  Future<List<Map<String, dynamic>>> getStaff() async {
    final String? staffJson = _prefs!.getString(_staffKey);
    if (staffJson == null) return [];
    final List<dynamic> staffList = json.decode(staffJson);
    return staffList.cast<Map<String, dynamic>>();
  }

  Future<void> saveStaff(List<Map<String, dynamic>> staff) async {
    await _prefs!.setString(_staffKey, json.encode(staff));
  }

  Future<void> addStaff(Map<String, dynamic> staffMember) async {
    final staff = await getStaff();
    staffMember['id'] = DateTime.now().millisecondsSinceEpoch.toString();
    staffMember['created_at'] = DateTime.now().toIso8601String();
    staff.add(staffMember);
    await saveStaff(staff);
  }

  Future<void> updateStaff(String id, Map<String, dynamic> updatedStaff) async {
    final staff = await getStaff();
    final index = staff.indexWhere((s) => s['id'] == id);
    if (index != -1) {
      staff[index] = {...staff[index], ...updatedStaff};
      await saveStaff(staff);
    }
  }

  // MESSAGES
  Future<List<Map<String, dynamic>>> getMessages() async {
    final String? messagesJson = _prefs!.getString(_messagesKey);
    if (messagesJson == null) return [];
    final List<dynamic> messagesList = json.decode(messagesJson);
    return messagesList.cast<Map<String, dynamic>>();
  }

  Future<void> saveMessages(List<Map<String, dynamic>> messages) async {
    await _prefs!.setString(_messagesKey, json.encode(messages));
  }

  Future<void> addMessage(Map<String, dynamic> message) async {
    final messages = await getMessages();
    message['id'] = DateTime.now().millisecondsSinceEpoch.toString();
    message['timestamp'] = DateTime.now().toIso8601String();
    messages.add(message);
    await saveMessages(messages);
  }

  // PRESCRIPTIONS
  Future<List<Map<String, dynamic>>> getPrescriptions() async {
    final String? prescriptionsJson = _prefs!.getString(_prescriptionsKey);
    if (prescriptionsJson == null) return [];
    final List<dynamic> prescriptionsList = json.decode(prescriptionsJson);
    return prescriptionsList.cast<Map<String, dynamic>>();
  }

  Future<void> addPrescription(Map<String, dynamic> prescription) async {
    final prescriptions = await getPrescriptions();
    prescription['id'] = DateTime.now().millisecondsSinceEpoch.toString();
    prescription['created_at'] = DateTime.now().toIso8601String();
    prescriptions.add(prescription);
    await _prefs!.setString(_prescriptionsKey, json.encode(prescriptions));
  }

  // MEDICAL HISTORY
  Future<List<Map<String, dynamic>>> getMedicalHistory(String patientId) async {
    final String? historyJson = _prefs!.getString('${_medicalHistoryKey}_$patientId');
    if (historyJson == null) return [];
    final List<dynamic> historyList = json.decode(historyJson);
    return historyList.cast<Map<String, dynamic>>();
  }

  Future<void> addMedicalRecord(String patientId, Map<String, dynamic> record) async {
    final history = await getMedicalHistory(patientId);
    record['id'] = DateTime.now().millisecondsSinceEpoch.toString();
    record['date'] = DateTime.now().toIso8601String();
    history.add(record);
    await _prefs!.setString('${_medicalHistoryKey}_$patientId', json.encode(history));
  }

  // Default data initialization
  Future<void> _saveDefaultPatients() async {
    final defaultPatients = [
      {
        'id': '1',
        'name': 'John Smith',
        'email': 'john.smith@email.com',
        'phone': '+1-555-0101',
        'age': 45,
        'blood_type': 'O+',
        'allergies': 'Penicillin',
        'conditions': 'Hypertension',
        'status': 'Active',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '2',
        'name': 'Mary Johnson',
        'email': 'mary.johnson@email.com',
        'phone': '+1-555-0102',
        'age': 32,
        'blood_type': 'A+',
        'allergies': 'None',
        'conditions': 'Diabetes',
        'status': 'Active',
        'created_at': DateTime.now().toIso8601String(),
      },
    ];
    await savePatients(defaultPatients);
  }

  Future<void> _saveDefaultAppointments() async {
    final defaultAppointments = [
      {
        'id': '1',
        'patient_name': 'John Smith',
        'doctor': 'Dr. Sarah Smith',
        'date': DateTime.now().add(const Duration(days: 1)).toIso8601String(),
        'time': '10:30 AM',
        'type': 'General Checkup',
        'status': 'Scheduled',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '2',
        'patient_name': 'Mary Johnson',
        'doctor': 'Dr. Michael Brown',
        'date': DateTime.now().add(const Duration(days: 2)).toIso8601String(),
        'time': '2:00 PM',
        'type': 'Follow-up',
        'status': 'Scheduled',
        'created_at': DateTime.now().toIso8601String(),
      },
    ];
    await saveAppointments(defaultAppointments);
  }

  Future<void> _saveDefaultStaff() async {
    final defaultStaff = [
      {
        'id': '1',
        'name': 'Dr. Sarah Smith',
        'role': 'Doctor',
        'department': 'Cardiology',
        'phone': '+1-555-0201',
        'email': 'dr.smith@gerayehealthcare.com',
        'status': 'Active',
        'shift': 'Morning',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '2',
        'name': 'Nurse Johnson',
        'role': 'Nurse',
        'department': 'Emergency',
        'phone': '+1-555-0202',
        'email': 'nurse.johnson@gerayehealthcare.com',
        'status': 'Active',
        'shift': 'Night',
        'created_at': DateTime.now().toIso8601String(),
      },
    ];
    await saveStaff(defaultStaff);
  }

  Future<void> _saveDefaultMessages() async {
    final defaultMessages = [
      {
        'id': '1',
        'sender': 'Dr. Sarah Smith',
        'receiver': 'John Smith',
        'message': 'Your test results are ready for review',
        'timestamp': DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
        'read': false,
      },
      {
        'id': '2',
        'sender': 'System',
        'receiver': 'John Smith',
        'message': 'Appointment reminder: Tomorrow at 10:30 AM',
        'timestamp': DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(),
        'read': false,
      },
    ];
    await saveMessages(defaultMessages);
  }

  // Clear all data (for testing)
  Future<void> clearAllData() async {
    await _prefs!.clear();
  }

  // Export data (for backup)
  Future<Map<String, dynamic>> exportAllData() async {
    return {
      'patients': await getPatients(),
      'appointments': await getAppointments(),
      'staff': await getStaff(),
      'messages': await getMessages(),
      'prescriptions': await getPrescriptions(),
      'export_date': DateTime.now().toIso8601String(),
    };
  }

  // Import data (for restore)
  Future<void> importAllData(Map<String, dynamic> data) async {
    if (data['patients'] != null) await savePatients(List<Map<String, dynamic>>.from(data['patients']));
    if (data['appointments'] != null) await saveAppointments(List<Map<String, dynamic>>.from(data['appointments']));
    if (data['staff'] != null) await saveStaff(List<Map<String, dynamic>>.from(data['staff']));
    if (data['messages'] != null) await saveMessages(List<Map<String, dynamic>>.from(data['messages']));
  }
}
