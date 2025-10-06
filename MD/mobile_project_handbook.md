# Geraye Healthcare Mobile – Comprehensive Flutter Development Handbook

This handbook is designed to help you master Flutter development through the lens of the Geraye Healthcare mobile application. It provides a structured approach to understanding the architecture, Flutter patterns, and integration with the Laravel backend.

---

## 1. Project Overview

### 1.1 Application Purpose
The Geraye Healthcare Mobile App is a comprehensive healthcare management system designed for hospitals, clinics, and healthcare facilities. It provides role-based access for Patients, Doctors, Staff, and Administrators with complete CRUD operations and real-time communication.

### 1.2 Technology Stack
- **Framework**: Flutter (Dart)
- **State Management**: Riverpod
- **Navigation**: go_router
- **Networking**: Dio + Retrofit
- **Dependency Injection**: get_it + injectable
- **Local Storage**: SharedPreferences, sqflite
- **Offline Sync**: Custom sync service with Workmanager
- **UI Components**: Material 3 Design

### 1.3 Integration with Web App
The mobile app communicates with the Laravel web application through a RESTful API. Both applications share the same data model and business logic, ensuring consistency across platforms.

---

## 2. Flutter Architecture Deep Dive

### 2.1 Clean Architecture Implementation

```
lib/
├── core/          # Cross-cutting concerns (DI, network, sync, storage, router, theme)
├── data/          # Data layer (API clients, models, repository implementations)
├── domain/        # Domain layer (entities, repository contracts, use cases)
├── presentation/  # Presentation layer (UI pages, providers, widgets)
└── main*.dart     # Entry points
```

### 2.2 Layer Responsibilities

#### Core Layer
- **Dependency Injection**: `core/di/` - Configures and registers all services
- **Networking**: `core/network/` - HTTP client configuration and error handling
- **Database**: `core/database/` - SQLite database management
- **Storage**: `core/storage/` - Local storage and secure storage
- **Sync**: `core/sync/` - Offline synchronization mechanisms
- **Routing**: `core/router/` - Application navigation
- **Theme**: `core/theme/` - UI theming and constants

#### Data Layer
- **Models**: `data/models/` - Data transfer objects with JSON serialization
- **Datasources**: `data/datasources/` - API clients using Retrofit
- **Repositories**: `data/repositories/` - Concrete implementations of domain repositories

#### Domain Layer
- **Entities**: `domain/entities/` - Business objects
- **Repositories**: `domain/repositories/` - Abstract repository contracts
- **Use Cases**: `domain/usecases/` - Business logic operations

#### Presentation Layer
- **Pages**: `presentation/pages/` - Screen-level UI components
- **Providers**: `presentation/providers/` - State management with Riverpod
- **Widgets**: `presentation/widgets/` - Reusable UI components

---

## 3. Flutter Fundamentals for This Project

### 3.1 Widget Composition
The app follows Flutter's composition pattern, building complex UIs by combining simpler widgets.

```dart
// Example of widget composition in patient_card.dart
class PatientCard extends StatelessWidget {
  final PatientModel patient;
  
  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Text(patient.initials),
        ),
        title: Text(patient.fullName),
        subtitle: Text(patient.primaryContact),
        trailing: StatusChip(status: patient.status),
      ),
    );
  }
}
```

### 3.2 State Management with Riverpod

#### Provider Types Used:
- **StateNotifierProvider**: For mutable state (lists, forms)
- **FutureProvider**: For asynchronous data loading
- **Provider**: For derived or simple state

#### Example Provider Implementation:
```dart
// patient_provider.dart
final patientListProvider = StateNotifierProvider<PatientListNotifier, PatientListState>((ref) {
  final repository = ref.read(healthcareRepositoryProvider);
  return PatientListNotifier(repository);
});

class PatientListNotifier extends StateNotifier<PatientListState> {
  final HealthcareRepository _repository;
  
  Future<void> loadPatients() async {
    state = state.copyWith(isLoading: true);
    final result = await _repository.getPatients();
    // Handle result and update state
  }
}
```

### 3.3 Navigation with go_router

The app uses declarative routing with route guards for authentication and role-based access.

```dart
// app_router.dart
GoRoute(
  path: AppRoutes.patients,
  builder: (context, state) => const PatientsPage(),
  routes: [
    GoRoute(
      path: ':id',
      builder: (context, state) {
        final patientId = state.pathParameters['id']!;
        return PatientDetailPage(patientId: patientId);
      },
    ),
  ],
);
```

---

## 4. API Integration Patterns

### 4.1 Retrofit Services
API endpoints are defined using Retrofit annotations:

```dart
// healthcare_api_service.dart
@RestApi()
abstract class HealthcareApiService {
  @GET('/patients')
  Future<ApiResponse<PaginationModel<PatientModel>>> getPatients({
    @Query('page') int? page,
    @Query('search') String? search,
  });
  
  @POST('/patients')
  Future<ApiResponse<PatientModel>> createPatient(@Body() Map<String, dynamic> patient);
}
```

### 4.2 Repository Pattern
Repositories abstract data sources and handle business logic:

```dart
// healthcare_repository.dart
class HealthcareRepository {
  final HealthcareApiService _apiService;
  final LocalStorageService _localStorage;
  
  Future<Either<Failure, PaginationModel<PatientModel>>> getPatients({
    int page = 1,
    int perPage = 20,
    String? search,
  }) async {
    try {
      final response = await _apiService.getPatients(
        page: page,
        perPage: perPage,
        search: search,
      );
      
      if (response.success) {
        // Cache data for offline use
        await _localStorage.cachePatients(response.data!);
        return Right(response.data!);
      } else {
        return Left(ServerFailure(response.message));
      }
    } catch (e) {
      // Try to load from cache if online request fails
      final cached = await _localStorage.getCachedPatients();
      if (cached != null) {
        return Right(cached);
      }
      return Left(NetworkFailure(e.toString()));
    }
  }
}
```

---

## 5. Offline Functionality

### 5.1 Local Storage
Data is cached locally using SharedPreferences and SQLite:

```dart
// local_storage_service.dart
class LocalStorageService {
  final SharedPreferences _prefs;
  final DatabaseService _database;
  
  Future<void> cachePatients(PaginationModel<PatientModel> patients) async {
    final json = jsonEncode(patients.toJson());
    await _prefs.setString('cached_patients', json);
  }
  
  Future<PaginationModel<PatientModel>?> getCachedPatients() async {
    final json = _prefs.getString('cached_patients');
    if (json != null) {
      final data = jsonDecode(json);
      return PaginationModel<PatientModel>.fromJson(data);
    }
    return null;
  }
}
```

### 5.2 Sync Queue
Operations are queued when offline and synced when connectivity is restored:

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
}
```

---

## 6. Key Flutter Concepts in Practice

### 6.1 Async Data Loading
Using Riverpod's AsyncValue for loading states:

```dart
// In UI widget
@override
Widget build(BuildContext context, WidgetRef ref) {
  final patientsAsync = ref.watch(patientListProvider);
  
  return patientsAsync.when(
    data: (state) => _buildPatientList(state.patients),
    loading: () => const Center(child: CircularProgressIndicator()),
    error: (error, stack) => ErrorMessage(message: error.toString()),
  );
}
```

### 6.2 Form Handling
Using Riverpod for form state management:

```dart
// patient_form_provider.dart
class PatientFormNotifier extends StateNotifier<PatientFormState> {
  void updateField(String field, String value) {
    state = state.copyWith(
      formData: {...state.formData, field: value},
    );
  }
  
  Future<void> submit() async {
    // Validate and submit form
  }
}
```

### 6.3 Error Handling
Consistent error handling across the application:

```dart
// error/failures.dart
abstract class Failure {
  final String message;
  const Failure(this.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(String message) : super(message);
}

class ServerFailure extends Failure {
  const ServerFailure(String message) : super(message);
}
```

---

## 7. Web App Integration

### 7.1 Shared Data Models
Both applications use compatible data models to ensure consistency:

```dart
// Patient model in Flutter
@JsonSerializable()
class PatientModel {
  final int id;
  final String fullName;
  final String? email;
  final String status;
  // ... other fields
}

// Patient model in Laravel (PHP)
class Patient extends Model {
    protected $fillable = [
        'full_name',
        'email',
        'status',
        // ... other fields
    ];
}
```

### 7.2 API Endpoints
The mobile app consumes the same API endpoints used by the web application:

```
GET    /api/v1/patients           # List patients
POST   /api/v1/patients           # Create patient
GET    /api/v1/patients/{id}      # Get patient
PATCH  /api/v1/patients/{id}      # Update patient
DELETE /api/v1/patients/{id}      # Delete patient

GET    /api/v1/visit-services     # List visits
POST   /api/v1/visit-services     # Create visit
POST   /api/v1/visit-services/{id}/check-in   # Check-in
POST   /api/v1/visit-services/{id}/check-out  # Check-out
```

### 7.3 Authentication
Both applications use Laravel Sanctum for authentication:

```dart
// auth_provider.dart
class AuthNotifier extends StateNotifier<AuthState> {
  Future<void> login(String email, String password) async {
    try {
      final response = await _apiService.login(email, password);
      if (response.success) {
        // Store token securely
        await _secureStorage.write(
          key: 'auth_token',
          value: response.data!['token'],
        );
        // Update auth state
        state = AuthState.authenticated(response.data!['user']);
      }
    } catch (e) {
      state = AuthState.unauthenticated();
    }
  }
}
```

---

## 8. Development Workflow

### 8.1 Setting Up the Environment
1. Install Flutter SDK
2. Install Android Studio or VS Code with Flutter extensions
3. Clone the repository
4. Run `flutter pub get`
5. Run `flutter pub run build_runner build` for code generation

### 8.2 Running the App
```bash
# Run on emulator/device
flutter run

# Run with specific environment
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000

# Run in release mode
flutter run --release
```

### 8.3 Code Generation
The project uses code generation for models, dependency injection, and API clients:

```bash
# Generate all code
flutter pub run build_runner build --delete-conflicting-outputs

# Watch for changes
flutter pub run build_runner watch
```

### 8.4 Testing
```bash
# Run unit tests
flutter test

# Run widget tests
flutter test test/widget_test.dart

# Run integration tests
flutter test integration_test/
```

---

## 9. Best Practices

### 9.1 Code Organization
- Follow the clean architecture structure
- Keep files focused and small
- Use meaningful names for classes, methods, and variables
- Group related functionality in the same directories

### 9.2 State Management
- Use Riverpod for state management
- Separate business logic from UI
- Handle loading and error states explicitly
- Cache data appropriately for offline use

### 9.3 UI/UX Guidelines
- Follow Material 3 design principles
- Use responsive layouts
- Provide feedback for user actions
- Handle accessibility considerations

### 9.4 Error Handling
- Catch and handle exceptions appropriately
- Provide user-friendly error messages
- Log errors for debugging
- Implement retry mechanisms for network operations

---

## 10. Extending the Application

### 10.1 Adding New Features
When adding a new module (e.g., "Pharmacy"):

1. **Create Data Models**: Add model in `data/models/`
2. **Define API Endpoints**: Add methods in `data/datasources/healthcare_api_service.dart`
3. **Implement Repository**: Extend `HealthcareRepository` with new methods
4. **Create Providers**: Add Riverpod providers in `presentation/providers/`
5. **Build UI**: Create pages and widgets in `presentation/pages/` and `presentation/widgets/`
6. **Add Routes**: Register new routes in `core/router/app_router.dart`
7. **Implement Offline Support**: Update sync service for caching and queueing
8. **Update Documentation**: Add module documentation to this handbook

### 10.2 Code Generation
After adding new models or API endpoints:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 10.3 Testing New Features
- Write unit tests for business logic
- Create widget tests for UI components
- Add integration tests for critical flows
- Test offline functionality

---

## 11. Troubleshooting Common Issues

### 11.1 Build Issues
- Run `flutter clean` and `flutter pub get`
- Check for missing dependencies
- Verify code generation with `build_runner`

### 11.2 Network Issues
- Verify API base URL configuration
- Check network connectivity
- Test backend endpoints with Postman or curl

### 11.3 Offline Sync Problems
- Check sync queue in database
- Verify conflict resolution logic
- Test with different network conditions

### 11.4 Performance Issues
- Use Flutter DevTools to profile the app
- Optimize widget rebuilds
- Implement lazy loading for large lists
- Use const constructors where possible

---

## 12. Learning Resources

### 12.1 Flutter Documentation
- [Flutter Official Docs](https://docs.flutter.dev)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)
- [Flutter Samples](https://flutter.github.io/samples)

### 12.2 State Management
- [Riverpod Documentation](https://riverpod.dev)
- [Flutter State Management Options](https://docs.flutter.dev/development/data-and-backend/state-mgmt/options)

### 12.3 Networking
- [Dio Package](https://pub.dev/packages/dio)
- [Retrofit for Flutter](https://pub.dev/packages/retrofit)

### 12.4 Architecture
- [Clean Architecture by Robert C. Martin](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
- [Flutter Architecture Samples](https://github.com/brianegan/flutter_architecture_samples)

---

## 13. Next Steps for Mastery

### 13.1 Deepen Flutter Knowledge
1. Master widget composition and lifecycle
2. Understand Flutter's rendering pipeline
3. Learn advanced state management patterns
4. Explore Flutter's testing frameworks

### 13.2 Improve Mobile App Features
1. Enhance offline capabilities
2. Implement push notifications
3. Add more comprehensive analytics
4. Improve accessibility features

### 13.3 Strengthen Web Integration
1. Align API endpoints with mobile needs
2. Implement real-time updates with WebSockets
3. Optimize data synchronization
4. Enhance security measures

This handbook should serve as your comprehensive guide to understanding and extending the Geraye Healthcare mobile application. As you work with the codebase, refer back to these patterns and principles to maintain consistency and quality.