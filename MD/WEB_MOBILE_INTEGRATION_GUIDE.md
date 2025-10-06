# Web-Mobile Integration Guide for Geraye Healthcare

This guide explains how the Flutter mobile application integrates with the Laravel web application, covering API communication, data synchronization, authentication, and shared business logic.

---

## 1. Architecture Overview

### 1.1 System Components
```
┌─────────────────────┐    REST API    ┌────────────────────────┐
│  Flutter Mobile App │ ◄─────────────► │   Laravel Web App      │
│                     │                │                        │
│  - Dart/Flutter     │                │  - PHP/Laravel         │
│  - Riverpod         │                │  - MySQL/PostgreSQL    │
│  - go_router        │                │  - Vue.js/Inertia      │
│  - Retrofit/Dio     │                │                        │
└─────────────────────┘                └────────────────────────┘
                                                  │
                                           ┌──────▼──────┐
                                           │   Database  │
                                           │             │
                                           │ - Patients  │
                                           │ - Visits    │
                                           │ - Staff     │
                                           │ - ...       │
                                           └─────────────┘
```

### 1.2 Data Flow
1. **Mobile App** makes API requests to **Laravel Backend**
2. **Laravel** processes requests and interacts with **Database**
3. **Database** returns data to **Laravel**
4. **Laravel** returns JSON responses to **Mobile App**
5. **Mobile App** displays data and handles user interactions
6. **Offline changes** are queued and synced when online

---

## 2. API Integration

### 2.1 API Endpoints Structure
The mobile app uses the same API endpoints as the web application:

```
/api/v1/
├── auth/                 # Authentication endpoints
│   ├── login             # POST /api/v1/login
│   └── logout            # POST /api/v1/logout
├── patients/             # Patient management
│   ├── index             # GET /api/v1/patients
│   ├── show              # GET /api/v1/patients/{id}
│   ├── store             # POST /api/v1/patients
│   ├── update            # PATCH /api/v1/patients/{id}
│   └── destroy           # DELETE /api/v1/patients/{id}
├── visit-services/       # Visit/Service management
│   ├── index             # GET /api/v1/visit-services
│   ├── show              # GET /api/v1/visit-services/{id}
│   ├── store             # POST /api/v1/visit-services
│   ├── update            # PATCH /api/v1/visit-services/{id}
│   ├── check-in          # POST /api/v1/visit-services/{id}/check-in
│   └── check-out         # POST /api/v1/visit-services/{id}/check-out
├── staff/                # Staff management
├── inventory/            # Inventory management
├── marketing/            # Marketing features
├── messages/             # Messaging system
└── notifications/        # Notification system
```

### 2.2 API Client Implementation
The mobile app uses Retrofit for type-safe API calls:

```dart
// healthcare_api_service.dart
@RestApi()
abstract class HealthcareApiService {
  @factoryMethod
  factory HealthcareApiService(Dio dio, {String baseUrl}) = _HealthcareApiService;

  // Patient endpoints
  @GET('/patients')
  Future<ApiResponse<PaginationModel<PatientModel>>> getPatients({
    @Query('page') int? page,
    @Query('per_page') int? perPage,
    @Query('search') String? search,
    @Query('status') String? status,
  });

  @GET('/patients/{id}')
  Future<ApiResponse<PatientModel>> getPatient(@Path('id') int id);

  @POST('/patients')
  Future<ApiResponse<PatientModel>> createPatient(@Body() Map<String, dynamic> patient);

  @PATCH('/patients/{id}')
  Future<ApiResponse<PatientModel>> updatePatient(
    @Path('id') int id,
    @Body() Map<String, dynamic> patient,
  );

  @DELETE('/patients/{id}')
  Future<ApiResponse<String>> deletePatient(@Path('id') int id);

  // Visit service endpoints
  @GET('/visit-services')
  Future<ApiResponse<PaginationModel<VisitServiceModel>>> getVisitServices({
    @Query('page') int? page,
    @Query('per_page') int? perPage,
    @Query('patient_id') int? patientId,
    @Query('staff_id') int? staffId,
    @Query('status') String? status,
  });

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
}
```

### 2.3 Response Format
All API responses follow a consistent format:

```json
{
  "success": true,
  "message": "Operation completed successfully",
  "data": {
    // Resource data
  },
  "meta": {
    // Pagination metadata (for lists)
  }
}
```

Error responses:
```json
{
  "success": false,
  "message": "Error description",
  "errors": {
    // Validation errors (if applicable)
  }
}
```

---

## 3. Authentication Integration

### 3.1 Laravel Sanctum Authentication
The mobile app uses Laravel Sanctum for API authentication:

```php
// Laravel AuthController.php
class AuthController extends Controller
{
    public function login(Request $request)
    {
        $request->validate([
            'email' => 'required|email',
            'password' => 'required',
        ]);

        if (Auth::attempt($request->only('email', 'password'))) {
            $user = Auth::user();
            $token = $user->createToken('mobile-app')->plainTextToken;
            
            return response()->json([
                'success' => true,
                'message' => 'Login successful',
                'data' => [
                    'user' => new UserResource($user),
                    'token' => $token,
                ],
            ]);
        }

        return response()->json([
            'success' => false,
            'message' => 'Invalid credentials',
        ], 401);
    }
}
```

### 3.2 Mobile Authentication Flow
The Flutter app handles authentication with secure token storage:

```dart
// auth_provider.dart
class AuthNotifier extends StateNotifier<AuthState> {
  final HealthcareApiService _apiService;
  final SecureStorageService _secureStorage;

  Future<void> login(String email, String password) async {
    try {
      state = state.copyWith(isLoading: true);
      
      final response = await _apiService.login({
        'email': email,
        'password': password,
      });

      if (response.success) {
        // Store token securely
        await _secureStorage.write(
          key: 'auth_token',
          value: response.data!['token'],
        );
        
        // Store user data
        await _secureStorage.write(
          key: 'user_data',
          value: jsonEncode(response.data!['user']),
        );
        
        // Update auth state
        final user = UserModel.fromJson(
          Map<String, dynamic>.from(response.data!['user']),
        );
        state = AuthState.authenticated(user);
      } else {
        state = state.copyWith(error: response.message);
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> logout() async {
    try {
      await _apiService.logout();
    } catch (e) {
      // Ignore logout errors
    } finally {
      // Clear secure storage
      await _secureStorage.deleteAll();
      state = const AuthState.unauthenticated();
    }
  }
}
```

### 3.3 Token Management
Tokens are automatically included in API requests:

```dart
// dio_client.dart
class DioClient {
  final Dio _dio;
  final SecureStorageService _secureStorage;

  DioClient(this._dio, this._secureStorage) {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Add auth token to requests
        final token = await _secureStorage.read(key: 'auth_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onResponse: (response, handler) {
        handler.next(response);
      },
      onError: (DioError e, handler) async {
        // Handle 401 Unauthorized
        if (e.response?.statusCode == 401) {
          // Token expired, logout user
          // This would trigger a state change in the auth provider
        }
        handler.next(e);
      },
    ));
  }
}
```

---

## 4. Data Models and Serialization

### 4.1 Shared Data Structures
Both applications use compatible data models:

**Laravel Model (PHP):**
```php
// Patient.php
class Patient extends Model
{
    protected $fillable = [
        'full_name',
        'email',
        'phone_number',
        'date_of_birth',
        'gender',
        'address',
        'city',
        'state',
        'country',
        'postal_code',
        'emergency_contact_name',
        'emergency_contact_phone',
        'emergency_contact_relationship',
        'medical_history',
        'allergies',
        'current_medications',
        'insurance_provider',
        'insurance_policy_number',
        'preferred_language',
        'blood_type',
        'height',
        'weight',
        'status',
        'notes',
    ];

    protected $casts = [
        'date_of_birth' => 'date',
        'height' => 'float',
        'weight' => 'float',
        'acquisition_cost' => 'float',
    ];
}
```

**Flutter Model (Dart):**
```dart
// patient_model.dart
@JsonSerializable()
class PatientModel extends Equatable {
  final int id;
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
  // ... other fields
  
  const PatientModel({
    required this.id,
    required this.fullName,
    this.email,
    this.phoneNumber,
    this.dateOfBirth,
    this.gender,
    this.address,
    // ... other fields
  });

  factory PatientModel.fromJson(Map<String, dynamic> json) =>
      _$PatientModelFromJson(json);

  Map<String, dynamic> toJson() => _$PatientModelToJson(this);
}
```

### 4.2 JSON Serialization
The Flutter app uses json_serializable for automatic serialization:

```yaml
# pubspec.yaml
dependencies:
  json_annotation: ^4.8.0

dev_dependencies:
  build_runner: ^2.4.0
  json_serializable: ^6.7.0
```

```dart
// Generate serialization code
flutter pub run build_runner build --delete-conflicting-outputs
```

---

## 5. Offline Synchronization

### 5.1 Sync Queue Implementation
Offline changes are queued in SQLite:

```sql
CREATE TABLE sync_queue (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  table_name TEXT NOT NULL,
  operation TEXT NOT NULL, -- create, update, delete
  data TEXT NOT NULL,      -- JSON encoded data
  created_at TEXT NOT NULL,
  retry_count INTEGER DEFAULT 0,
  last_retry_at TEXT,
  error_message TEXT
);
```

### 5.2 Queue Operations
```dart
// sync_service.dart
class SyncService {
  Future<void> queueOperation({
    required String tableName,
    required String operation,
    required Map<String, dynamic> data,
  }) async {
    await _databaseService.insert('sync_queue', {
      'table_name': tableName,
      'operation': operation,
      'data': jsonEncode(data),
      'created_at': DateTime.now().toIso8601String(),
      'retry_count': 0,
    });
  }

  Future<void> _processSyncOperation(Map<String, dynamic> operation) async {
    try {
      final tableName = operation['table_name'] as String;
      final operationType = operation['operation'] as String;
      final rawData = jsonDecode(operation['data'] as String);
      final data = Map<String, dynamic>.from(rawData);

      switch (operationType) {
        case 'create':
          await _syncCreateOperation(tableName, data);
          break;
        case 'update':
          await _syncUpdateOperation(tableName, data);
          break;
        case 'delete':
          await _syncDeleteOperation(tableName, data);
          break;
      }

      // Remove from sync queue on success
      await _databaseService.delete(
        'sync_queue',
        where: 'id = ?',
        whereArgs: [operation['id']],
      );
    } catch (e) {
      // Update retry count and error message
      await _databaseService.update(
        'sync_queue',
        {
          'retry_count': (operation['retry_count'] as int) + 1,
          'last_retry_at': DateTime.now().toIso8601String(),
          'error_message': e.toString(),
        },
        where: 'id = ?',
        whereArgs: [operation['id']],
      );
      rethrow;
    }
  }
}
```

### 5.3 Conflict Resolution
Conflicts between local and server data are handled with last-write-wins strategy:

```dart
// conflict_resolution_service.dart
class ConflictResolutionService {
  Future<Map<String, dynamic>> resolveConflict({
    required String tableName,
    required Map<String, dynamic> localData,
    required Map<String, dynamic> serverData,
    required DateTime localUpdatedAt,
    required DateTime serverUpdatedAt,
  }) async {
    // Last-write-wins strategy
    if (localUpdatedAt.isAfter(serverUpdatedAt)) {
      return localData;
    } else {
      return serverData;
    }
  }
}
```

---

## 6. Real-time Features

### 6.1 Push Notifications
The mobile app integrates with Laravel's notification system:

**Laravel Notification:**
```php
// VisitReminderNotification.php
class VisitReminderNotification extends Notification
{
    public function via($notifiable): array
    {
        return ['database', 'broadcast'];
    }

    public function toArray($notifiable): array
    {
        return [
            'title' => 'Upcoming Visit',
            'body' => "You have a visit scheduled for today",
            'visit_id' => $this->visit->id,
            'type' => 'visit_reminder',
        ];
    }

    public function toBroadcast($notifiable): BroadcastMessage
    {
        return new BroadcastMessage([
            'title' => 'Upcoming Visit',
            'body' => "You have a visit scheduled for today",
            'visit_id' => $this->visit->id,
            'type' => 'visit_reminder',
        ]);
    }
}
```

**Flutter Push Notification Handling:**
```dart
// notification_service.dart
class NotificationService {
  Future<void> initialize() async {
    // Initialize notification channels
    await _createNotificationChannel();
    
    // Listen for background messages
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    
    // Listen for foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _handleForegroundMessage(message);
    });
  }

  static Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
    // Handle background messages
    await Firebase.initializeApp();
    _handleNotification(message);
  }

  static void _handleNotification(RemoteMessage message) {
    // Process notification data
    final data = message.data;
    final title = data['title'] ?? 'Notification';
    final body = data['body'] ?? '';
    final type = data['type'] ?? 'generic';
    
    // Show notification
    // Update local notification list
  }
}
```

### 6.2 Messaging System
Real-time messaging between users:

**Laravel Broadcast Event:**
```php
// NewMessage.php
class NewMessage implements ShouldBroadcast
{
    use Dispatchable, InteractsWithSockets, SerializesModels;

    public function __construct(
        public Message $message,
        public User $sender,
        public User $recipient
    ) {}

    public function broadcastOn(): array
    {
        return [
            new PrivateChannel('messages.' . $this->recipient->id),
        ];
    }

    public function broadcastWith(): array
    {
        return [
            'message' => new MessageResource($this->message),
            'sender' => new UserResource($this->sender),
        ];
    }
}
```

**Flutter WebSocket Integration:**
```dart
// message_service.dart
class MessageService {
  final IOWebSocketChannel? _channel;
  
  void connectToChat(int userId) {
    final token = _secureStorage.read(key: 'auth_token');
    _channel = IOWebSocketChannel.connect(
      'ws://localhost:6001/app/websocket',
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
    
    _channel!.stream.listen((message) {
      final data = jsonDecode(message);
      _handleIncomingMessage(data);
    });
  }
  
  void _handleIncomingMessage(Map<String, dynamic> data) {
    // Process incoming message
    // Update UI or local storage
  }
}
```

---

## 7. Role-Based Access Control

### 7.1 Shared Permissions
Both applications use the same permission system:

**Laravel Permissions:**
```php
// Permission definitions
Permission::create(['name' => 'view patients']);
Permission::create(['name' => 'create patients']);
Permission::create(['name' => 'edit patients']);
Permission::create(['name' => 'delete patients']);

Permission::create(['name' => 'view visit services']);
Permission::create(['name' => 'create visit services']);
Permission::create(['name' => 'edit visit services']);
Permission::create(['name' => 'delete visit services']);
```

**Flutter Role Mapping:**
```dart
// mobile_access_control.dart
enum MobilePersona {
  patient,
  doctor,
  staff,
  admin,
  unsupported,
}

class MobileAccessControl {
  static bool canAccessModule(MobilePersona persona, String moduleKey) {
    switch (persona) {
      case MobilePersona.patient:
        return _patientModules.contains(moduleKey);
      case MobilePersona.doctor:
        return _doctorModules.contains(moduleKey);
      case MobilePersona.staff:
        return _staffModules.contains(moduleKey);
      case MobilePersona.admin:
        return true; // Admins can access everything
      case MobilePersona.unsupported:
        return false;
    }
  }
  
  static const _patientModules = {
    'my_visits',
    'my_documents',
    'my_invoices',
    'messaging',
    'profile',
  };
  
  static const _doctorModules = {
    'patients',
    'visits',
    'messaging',
    'prescriptions',
    'profile',
  };
  
  // ... other role definitions
}
```

### 7.2 Route Guards
Navigation is protected based on user roles:

```dart
// app_router.dart
redirect: (context, state) {
  final isAuthenticated = authState.isAuthenticated;
  final persona = ref.watch(mobilePersonaProvider);
  final modules = authState.user?.modules ?? const [];
  
  // Define required modules for each route
  final requiredModuleKey = _moduleKeyForLocation(state.matchedLocation);
  if (requiredModuleKey != null &&
      !_hasModuleAccess(modules, requiredModuleKey)) {
    return AppRoutes.home; // Redirect to home if no access
  }
  
  // ... other redirect logic
}
```

---

## 8. Data Synchronization Patterns

### 8.1 Incremental Sync
The system uses incremental synchronization to minimize data transfer:

**Laravel Sync Endpoint:**
```php
// SyncController.php
class SyncController extends Controller
{
    public function changes(Request $request)
    {
        $lastSync = $request->query('since');
        $timestamp = $lastSync ? Carbon::parse($lastSync) : now()->subDays(7);
        
        $changes = [
            'patients' => Patient::where('updated_at', '>', $timestamp)->get(),
            'visit_services' => VisitService::where('updated_at', '>', $timestamp)->get(),
            'staff' => Staff::where('updated_at', '>', $timestamp)->get(),
            // ... other entities
        ];
        
        return response()->json([
            'success' => true,
            'data' => $changes,
            'timestamp' => now()->toISOString(),
        ]);
    }
}
```

**Flutter Sync Implementation:**
```dart
// sync_service.dart
Future<void> _downloadServerChanges() async {
  final lastSync = await _localStorage.getString('last_sync_timestamp');
  
  try {
    final response = await _dioClient.get('/sync/changes', queryParameters: {
      'since': lastSync,
    });
    
    if (response.statusCode == 200) {
      final data = response.data['data'];
      
      // Process each entity type
      await _processPatients(data['patients']);
      await _processVisitServices(data['visit_services']);
      await _processStaff(data['staff']);
      
      // Update last sync timestamp
      await _localStorage.setString(
        'last_sync_timestamp',
        response.data['timestamp'],
      );
    }
  } catch (e) {
    // Handle sync errors
    rethrow;
  }
}
```

### 8.2 Conflict Detection
Conflicts are detected by comparing timestamps:

```dart
// sync_service.dart
Future<void> _processPatients(List<dynamic> patientsData) async {
  for (final patientData in patientsData) {
    final serverId = patientData['id'];
    final serverUpdatedAt = DateTime.parse(patientData['updated_at']);
    
    // Check if we have a local version
    final localPatient = await _localStorage.getPatient(serverId);
    if (localPatient != null) {
      final localUpdatedAt = DateTime.parse(localPatient.updatedAt);
      
      // Check for conflict
      if (localUpdatedAt.isAfter(serverUpdatedAt)) {
        // Local is newer, queue for upload
        await _syncService.queueOperation(
          tableName: 'patients',
          operation: 'update',
          data: localPatient.toJson(),
        );
      } else if (serverUpdatedAt.isAfter(localUpdatedAt)) {
        // Server is newer, update local
        final patient = PatientModel.fromJson(
          Map<String, dynamic>.from(patientData),
        );
        await _localStorage.savePatient(patient);
      }
      // If equal, no action needed
    } else {
      // New patient from server
      final patient = PatientModel.fromJson(
        Map<String, dynamic>.from(patientData),
      );
      await _localStorage.savePatient(patient);
    }
  }
}
```

---

## 9. Performance Optimization

### 9.1 Caching Strategy
Data is cached locally to reduce API calls:

```dart
// local_storage_service.dart
class LocalStorageService {
  // Cache patients with expiration
  Future<void> cachePatients(PaginationModel<PatientModel> patients) async {
    final cacheData = {
      'data': patients.toJson(),
      'timestamp': DateTime.now().toIso8601String(),
      'expires_at': DateTime.now().add(Duration(hours: 1)).toIso8601String(),
    };
    
    final json = jsonEncode(cacheData);
    await _prefs.setString('cached_patients', json);
  }
  
  Future<PaginationModel<PatientModel>?> getCachedPatients() async {
    final json = _prefs.getString('cached_patients');
    if (json != null) {
      final cacheData = jsonDecode(json);
      final expiresAt = DateTime.parse(cacheData['expires_at']);
      
      // Check if cache is still valid
      if (DateTime.now().isBefore(expiresAt)) {
        final data = cacheData['data'];
        return PaginationModel<PatientModel>.fromJson(
          Map<String, dynamic>.from(data),
        );
      } else {
        // Cache expired, remove it
        await _prefs.remove('cached_patients');
      }
    }
    return null;
  }
}
```

### 9.2 Pagination
Large datasets are paginated to improve performance:

```dart
// patient_provider.dart
Future<void> loadPatients({int page = 1, bool refresh = false}) async {
  if (!refresh && !state.hasMore) return;
  
  final result = await _repository.getPatients(
    page: page,
    perPage: 20, // Page size
    search: state.searchQuery,
  );
  
  result.fold(
    (failure) => _handleFailure(failure),
    (pagination) => _handleSuccess(pagination, refresh: refresh),
  );
}
```

### 9.3 Lazy Loading
Widgets are loaded only when needed:

```dart
// patients_page.dart
ListView.builder(
  itemCount: state.patients.length + (state.hasMore ? 1 : 0),
  itemBuilder: (context, index) {
    if (index == state.patients.length) {
      // Load more indicator
      if (state.isLoadingMore) {
        return Center(child: CircularProgressIndicator());
      } else {
        // Trigger load more
        ref.read(patientListProvider.notifier).loadMore();
        return SizedBox.shrink();
      }
    }
    
    // Patient item
    return PatientCard(patient: state.patients[index]);
  },
)
```

---

## 10. Security Considerations

### 10.1 Data Encryption
Sensitive data is encrypted at rest:

```dart
// secure_storage_service.dart
class SecureStorageService {
  final FlutterSecureStorage _secureStorage;
  
  Future<void> write({required String key, required String value}) async {
    // For highly sensitive data, encrypt before storing
    if (_isHighlySensitive(key)) {
      final encrypted = await _encrypt(value);
      await _secureStorage.write(key: key, value: encrypted);
    } else {
      await _secureStorage.write(key: key, value: value);
    }
  }
  
  Future<String?> read({required String key}) async {
    final value = await _secureStorage.read(key: key);
    if (value != null && _isHighlySensitive(key)) {
      return await _decrypt(value);
    }
    return value;
  }
  
  bool _isHighlySensitive(String key) {
    return ['auth_token', 'user_data', 'medical_data'].contains(key);
  }
}
```

### 10.2 API Security
API calls are secured with proper authentication:

```dart
// dio_client.dart
class DioClient {
  DioClient(this._dio, this._secureStorage) {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Add auth token
        final token = await _secureStorage.read(key: 'auth_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        
        // Add user agent
        options.headers['User-Agent'] = 'GerayeHealthcare-Mobile/1.0';
        
        // Add request ID for tracing
        options.headers['X-Request-ID'] = Uuid().v4();
        
        handler.next(options);
      },
      // ... other interceptors
    ));
  }
}
```

### 10.3 Input Validation
Data is validated both on client and server:

```dart
// patient_form_provider.dart
Future<void> submit() async {
  // Client-side validation
  final errors = _validateForm();
  if (errors.isNotEmpty) {
    state = state.copyWith(errors: errors);
    return;
  }
  
  // Server-side validation will also occur
  // But client validation improves UX
  state = state.copyWith(isSubmitting: true);
  
  try {
    final result = await _repository.createPatient(state.formData);
    result.fold(
      (failure) => state = state.copyWith(
        isSubmitting: false,
        errors: {'general': failure.message},
      ),
      (patient) {
        // Success
        state = PatientFormState.initial();
        // Navigate to patient detail page
      },
    );
  } catch (e) {
    state = state.copyWith(
      isSubmitting: false,
      errors: {'general': 'An unexpected error occurred'},
    );
  }
}
```

---

## 11. Testing Integration

### 11.1 API Contract Testing
Ensure mobile and web APIs remain compatible:

```dart
// test/api_contract_test.dart
void main() {
  group('API Contract Tests', () {
    late Dio dio;
    
    setUp(() {
      dio = Dio(BaseOptions(
        baseUrl: 'http://localhost:8000/api/v1',
      ));
    });
    
    test('Patient list endpoint returns expected structure', () async {
      final response = await dio.get('/patients');
      
      expect(response.statusCode, 200);
      expect(response.data, contains('success'));
      expect(response.data, contains('data'));
      
      final data = response.data['data'];
      expect(data, contains('data'));
      expect(data, contains('meta'));
      
      // Check first patient structure
      if (data['data'].isNotEmpty) {
        final patient = data['data'][0];
        expect(patient, contains('id'));
        expect(patient, contains('full_name'));
        expect(patient, contains('email'));
      }
    });
  });
}
```

### 11.2 End-to-End Testing
Test complete workflows across both applications:

```dart
// integration_test/patient_workflow_test.dart
void main() {
  group('Patient Management Workflow', () {
    testWidgets('Create patient in mobile, verify in web', (tester) async {
      // 1. Login to mobile app
      await tester.pumpWidget(MyApp());
      await loginToApp(tester, 'doctor@example.com', 'password');
      
      // 2. Navigate to patient creation
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      
      // 3. Fill patient form
      await tester.enterText(find.byType(TextFormField).at(0), 'John Doe');
      await tester.enterText(find.byType(TextFormField).at(1), 'john@example.com');
      // ... fill other fields
      
      // 4. Submit form
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      
      // 5. Verify patient was created
      expect(find.text('John Doe'), findsOneWidget);
      
      // 6. Verify API call was made (mock)
      verify(apiService.createPatient(any)).called(1);
    });
  });
}
```

---

## 12. Deployment and Monitoring

### 12.1 Environment Configuration
Different environments use different configurations:

```dart
// app_constants.dart
class AppConstants {
  static String get apiBaseUrl {
    return const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://localhost:8000',
    );
  }
  
  static bool get isDebugMode {
    return const bool.fromEnvironment('DEBUG', defaultValue: false);
  }
  
  static String get appVersion {
    return const String.fromEnvironment('APP_VERSION', defaultValue: '1.0.0');
  }
}
```

Build commands:
```bash
# Development build
flutter build apk --debug --dart-define=API_BASE_URL=http://10.0.2.2:8000

# Staging build
flutter build apk --release --dart-define=API_BASE_URL=https://staging.gerayehealthcare.com

# Production build
flutter build apk --release --dart-define=API_BASE_URL=https://api.gerayehealthcare.com
```

### 12.2 Error Monitoring
Errors are tracked across both applications:

```dart
// error_reporting_service.dart
class ErrorReportingService {
  Future<void> reportError(Object error, StackTrace stackTrace) async {
    // Send to error tracking service (e.g., Sentry, Crashlytics)
    await Sentry.captureException(
      error,
      stackTrace: stackTrace,
      withScope: (scope) {
        scope.setTag('platform', 'mobile');
        scope.setTag('version', AppConstants.appVersion);
        scope.setExtra('user_id', _currentUserId);
      },
    );
    
    // Log locally for debugging
    Logger().e('Error occurred', error, stackTrace);
  }
}
```

### 12.3 Performance Monitoring
Performance is monitored to ensure optimal user experience:

```dart
// performance_monitoring_service.dart
class PerformanceMonitoringService {
  Future<void> startTrace(String name) async {
    // Start performance trace
    await FirebasePerformance.instance
        .newTrace(name)
        .start();
  }
  
  Future<void> stopTrace(String name) async {
    // Stop performance trace
    final trace = await FirebasePerformance.instance.getTrace(name);
    await trace.stop();
  }
  
  Future<void> recordNetworkRequest(String url, int responseTime) async {
    // Record network performance
    final metric = FirebasePerformance.instance.newHttpMetric(
      url,
      HttpMethod.Get,
    );
    await metric.start();
    metric.responseTimeMillis = responseTime;
    await metric.stop();
  }
}
```

---

## 13. Best Practices for Integration

### 13.1 API Design Consistency
- Use consistent naming conventions across both applications
- Maintain backward compatibility when updating APIs
- Document all API endpoints with examples
- Use proper HTTP status codes

### 13.2 Data Consistency
- Ensure data models are synchronized between applications
- Implement proper validation on both client and server
- Handle data conflicts gracefully
- Maintain audit trails for important operations

### 13.3 Error Handling
- Implement comprehensive error handling on both sides
- Provide user-friendly error messages
- Log errors for debugging and monitoring
- Implement retry mechanisms for network operations

### 13.4 Security
- Use secure communication (HTTPS)
- Implement proper authentication and authorization
- Encrypt sensitive data
- Regularly update dependencies and libraries

### 13.5 Performance
- Optimize API responses with pagination and filtering
- Implement caching strategies
- Use efficient data serialization
- Monitor and optimize performance regularly

---

## 14. Troubleshooting Common Issues

### 14.1 Authentication Problems
**Issue**: User can't log in from mobile app
**Solutions**:
- Verify API base URL configuration
- Check if Sanctum middleware is properly configured
- Ensure CORS settings allow mobile app origin
- Test with Postman to isolate the issue

### 14.2 Data Sync Issues
**Issue**: Data not syncing between mobile and web
**Solutions**:
- Check network connectivity
- Verify sync service is running
- Check for conflicts in the sync queue
- Review server logs for errors

### 14.3 Performance Problems
**Issue**: Slow API responses or UI lag
**Solutions**:
- Add database indexes for frequently queried fields
- Implement API response caching
- Optimize Flutter widget rebuilds
- Use pagination for large datasets

### 14.4 Offline Functionality
**Issue**: Offline features not working properly
**Solutions**:
- Verify local database is properly initialized
- Check sync queue processing logic
- Test with different network conditions
- Implement proper conflict resolution

---

This integration guide provides a comprehensive overview of how the Flutter mobile application works with the Laravel web application. By following these patterns and best practices, you can ensure a seamless, secure, and performant healthcare management system that works consistently across both platforms.