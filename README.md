# Geraye Healthcare - Mobile Application

## 📱 **Flutter Mobile App for Geraye Healthcare Management System**

This is the mobile application component of the Geraye Healthcare Management System, built with Flutter for cross-platform compatibility (iOS and Android).

---

## 🏗️ **Project Structure**

```
gerayehealthcare-mobile-app/
├── lib/
│   ├── core/                 # Core utilities and configurations
│   ├── data/                 # Data layer (repositories, data sources)
│   ├── domain/               # Domain layer (entities, use cases)
│   ├── presentation/         # UI layer (screens, widgets, providers)
│   ├── services/             # External services and APIs
│   └── main.dart            # Application entry point
├── android/                  # Android-specific configurations
├── ios/                      # iOS-specific configurations
├── test/                     # Unit and widget tests
└── pubspec.yaml             # Dependencies and project configuration
```

---

## 🚀 **Getting Started**

### **Prerequisites**
- Flutter SDK (3.0.0 or higher)
- Dart SDK (2.17.0 or higher)
- Android Studio / Xcode for platform-specific development
- VS Code with Flutter extension (recommended)

### **Installation** 

1. **Clone the repository**:
   ```bash
   git clone <repository-url>
   cd gerayehealthcare-mobile-app
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run the application**:
   ```bash
   # For development
   flutter run
   
   # For specific platform
   flutter run -d android
   flutter run -d ios
   ```

---

## 🔧 **Configuration**

### **API Configuration**
Update the API base URL in `lib/core/config/api_config.dart`:

```dart
class ApiConfig {
  static const String baseUrl = 'https://your-api-domain.com/api';
  static const String webSocketUrl = 'wss://your-api-domain.com';
}
```

### **Environment Setup**
Create environment-specific configuration files:

1. **Development**: `lib/config/env_dev.dart`
2. **Staging**: `lib/config/env_staging.dart`
3. **Production**: `lib/config/env_prod.dart`

---

## 📱 **Features**

### **Authentication & Authorization**
- ✅ Role-based login (Super Admin, CEO, COO, Admin, Staff, Guest)
- ✅ Biometric authentication support
- ✅ Secure token management
- ✅ Auto-logout on token expiry

### **Patient Management**
- ✅ Patient registration and profile management
- ✅ Medical history viewing and updates
- ✅ Appointment scheduling and management
- ✅ Prescription management

### **Staff Features**
- ✅ Staff dashboard with role-specific content
- ✅ Schedule management and availability
- ✅ Task assignments and tracking
- ✅ Earnings and performance metrics

### **Communication**
- ✅ Real-time messaging system
- ✅ Group chat functionality
- ✅ Push notifications
- ✅ Offline message synchronization

### **Clinical Tools**
- ✅ Medical record documentation
- ✅ Prescription writing and management
- ✅ Lab results viewing
- ✅ Visit service tracking

### **Offline Capabilities**
- ✅ Offline data storage
- ✅ Automatic synchronization when online
- ✅ Conflict resolution for data updates
- ✅ Cached content for better performance

---

## 🏛️ **Architecture**

### **Clean Architecture Pattern**
The app follows Clean Architecture principles with clear separation of concerns:

- **Presentation Layer**: UI components, state management
- **Domain Layer**: Business logic, entities, use cases
- **Data Layer**: API integration, local storage, repositories

### **State Management**
- **Provider**: For simple state management
- **Bloc/Cubit**: For complex business logic
- **Riverpod**: For dependency injection

### **Local Storage**
- **Hive**: For lightweight local database
- **Shared Preferences**: For simple key-value storage
- **Secure Storage**: For sensitive data (tokens, credentials)

---

## 🧪 **Testing**

### **Run Tests**
```bash
# Unit tests
flutter test

# Integration tests
flutter test integration_test/

# Widget tests
flutter test test/widget_test.dart
```

### **Test Coverage**
```bash
# Generate coverage report
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

---

## 📦 **Build & Deployment**

### **Android Build**
```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# App Bundle (for Play Store)
flutter build appbundle --release
```

### **iOS Build**
```bash
# Debug build
flutter build ios --debug

# Release build
flutter build ios --release
```

### **Code Signing**
- **Android**: Configure `android/key.properties`
- **iOS**: Configure signing in Xcode

---

## 🔐 **Security**

### **Data Protection**
- ✅ End-to-end encryption for sensitive data
- ✅ Secure API communication (HTTPS/WSS)
- ✅ Local data encryption
- ✅ Biometric authentication

### **API Security**
- ✅ JWT token authentication
- ✅ Refresh token mechanism
- ✅ Request/response encryption
- ✅ Certificate pinning

---

## 📚 **Documentation**

### **Code Documentation**
- All public APIs are documented
- Complex business logic includes inline comments
- Architecture decisions documented in `/docs`

### **User Guides**
- Role-specific user guides available
- Feature documentation with screenshots
- Troubleshooting guides for common issues

---

## 🐛 **Troubleshooting**

### **Common Issues**

#### **Build Issues**
```bash
# Clean build cache
flutter clean
flutter pub get

# Reset iOS pods
cd ios && pod deintegrate && pod install
```

#### **API Connection Issues**
- Check network connectivity
- Verify API base URL configuration
- Check SSL certificate validity

#### **Performance Issues**
- Enable performance profiling: `flutter run --profile`
- Check for memory leaks in debug mode
- Optimize image assets and reduce app size

---

## 🤝 **Contributing**

### **Development Workflow**
1. Create feature branch from `develop`
2. Implement feature with tests
3. Run code analysis: `flutter analyze`
4. Format code: `dart format .`
5. Create pull request

### **Code Standards**
- Follow Dart style guide
- Use meaningful variable and function names
- Write unit tests for business logic
- Document public APIs

---

## 📄 **License**

This project is proprietary software developed for Geraye Healthcare.

---

## 📞 **Support**

### **Technical Support**
- **Email**: mobile-support@gerayehealthcare.com
- **Documentation**: [Internal Wiki]
- **Issue Tracking**: [Internal Issue Tracker]

### **Development Team**
- **Mobile Lead**: [Name]
- **Backend Integration**: [Name]
- **QA Lead**: [Name]

---

## 🔄 **Version History**

### **v1.0.0** (Current)
- ✅ Initial release with core features
- ✅ Role-based authentication
- ✅ Patient and staff management
- ✅ Real-time messaging
- ✅ Offline capabilities

### **Upcoming Features**
- 🔄 Advanced analytics dashboard
- 🔄 Telemedicine integration
- 🔄 IoT device connectivity
- 🔄 AI-powered insights

---

**Built with ❤️ for Geraye Healthcare**
