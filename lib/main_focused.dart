import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'doctor_profile_admin.dart';

void main() {
  runApp(const ProviderScope(child: GerayeHealthcareApp()));
}

class GerayeHealthcareApp extends StatelessWidget {
  const GerayeHealthcareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Geraye Healthcare',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32), // Healthcare green
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: true,
          backgroundColor: Colors.transparent,
          foregroundColor: Color(0xFF2E7D32),
        ),
        cardTheme: const CardTheme(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          margin: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          filled: true,
          fillColor: Colors.grey.withOpacity(0.1),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32),
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: true,
          backgroundColor: Colors.transparent,
        ),
        cardTheme: const CardTheme(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          margin: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        ),
      ),
      themeMode: ThemeMode.system,
      debugShowCheckedModeBanner: false,
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoggedIn = false;
  String _userRole = 'guest'; // guest, patient, doctor, admin

  @override
  Widget build(BuildContext context) {
    if (!_isLoggedIn) {
      return LoginPage(
        onLogin: (role) {
          setState(() {
            _isLoggedIn = true;
            _userRole = role;
          });
        },
      );
    }

    switch (_userRole) {
      case 'patient':
        return const PatientDashboard();
      case 'doctor':
        return const DoctorDashboard();
      case 'admin':
        return const AdminDashboard();
      default:
        return const GuestDashboard();
    }
  }
}

class LoginPage extends StatefulWidget {
  final Function(String) onLogin;
  
  const LoginPage({super.key, required this.onLogin});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isRegistering = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(0.1),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                // Logo and Title
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.local_hospital,
                    size: 60,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Geraye Healthcare',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _isRegistering ? 'Create your account' : 'Welcome back',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 40),

              // Guest Access Button
              if (!_isRegistering) ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => widget.onLogin('guest'),
                    icon: const Icon(Icons.person_outline),
                    label: const Text('Continue as Guest'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[100],
                      foregroundColor: Colors.grey[700],
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Row(
                  children: [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('OR'),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 16),
              ],

              // Login/Register Form
              if (_isRegistering) ...[
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    prefixIcon: Icon(Icons.phone),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),

              // Login/Register Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _handleAuth(),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(_isRegistering ? 'Register' : 'Login'),
                ),
              ),
              const SizedBox(height: 16),

              // Switch between Login/Register
              TextButton(
                onPressed: () => setState(() => _isRegistering = !_isRegistering),
                child: Text(
                  _isRegistering 
                    ? 'Already have an account? Login'
                    : 'Don\'t have an account? Register',
                ),
              ),

              // Quick Login for Demo
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Text(
                      'Quick Demo Login:',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        _buildDemoButton(context, 'Patient', Icons.person, () => widget.onLogin('patient')),
                        _buildDemoButton(context, 'Doctor', Icons.medical_services, () => widget.onLogin('doctor')),
                        _buildDemoButton(context, 'Admin', Icons.admin_panel_settings, () => widget.onLogin('admin')),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDemoButton(BuildContext context, String label, IconData icon, VoidCallback onPressed) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  void _handleAuth() {
    // Simulate authentication
    String role = 'patient'; // Default role
    
    // Simple role detection based on email domain (for demo)
    final email = _emailController.text.toLowerCase();
    if (email.contains('doctor') || email.contains('dr.')) {
      role = 'doctor';
    } else if (email.contains('admin')) {
      role = 'admin';
    }
    
    widget.onLogin(role);
  }
}

// Guest Dashboard - For unregistered users
class GuestDashboard extends StatefulWidget {
  const GuestDashboard({super.key});

  @override
  State<GuestDashboard> createState() => _GuestDashboardState();
}

class _GuestDashboardState extends State<GuestDashboard> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const GuestHomePage(),
    const ServicesPage(),
    const AppointmentBookingPage(),
    const ContactPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Geraye Healthcare'),
        actions: [
          TextButton.icon(
            onPressed: () {
              // Navigate to login
            },
            icon: const Icon(Icons.login),
            label: const Text('Login'),
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.medical_services), label: 'Services'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Book'),
          BottomNavigationBarItem(icon: Icon(Icons.contact_phone), label: 'Contact'),
        ],
      ),
    );
  }
}

class GuestHomePage extends StatelessWidget {
  const GuestHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Icon(Icons.local_hospital, size: 48, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 16),
                  Text(
                    'Welcome to Geraye Healthcare',
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Quality healthcare services at your fingertips',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {},
                    child: const Text('Register Now'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Our Services', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _buildServiceCard(context, 'General Medicine', Icons.medical_services, Colors.blue),
                _buildServiceCard(context, 'Emergency Care', Icons.emergency, Colors.red),
                _buildServiceCard(context, 'Pediatrics', Icons.child_care, Colors.green),
                _buildServiceCard(context, 'Cardiology', Icons.favorite, Colors.pink),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard(BuildContext context, String title, IconData icon, Color color) {
    return Card(
      child: InkWell(
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(height: 8),
              Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}

class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ListView(
        children: [
          Text('Our Medical Services', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 24),
          _buildServiceCategory(context, 'Emergency Services', [
            _buildServiceItem(context, 'Emergency Room', '24/7 emergency care', Icons.emergency, Colors.red),
            _buildServiceItem(context, 'Trauma Center', 'Level 1 trauma care', Icons.local_hospital, Colors.red),
            _buildServiceItem(context, 'Ambulance Service', 'Emergency transport', Icons.airport_shuttle, Colors.red),
          ]),
          const SizedBox(height: 24),
          _buildServiceCategory(context, 'Specialized Care', [
            _buildServiceItem(context, 'Cardiology', 'Heart and cardiovascular care', Icons.favorite, Colors.pink),
            _buildServiceItem(context, 'Neurology', 'Brain and nervous system', Icons.psychology, Colors.purple),
            _buildServiceItem(context, 'Orthopedics', 'Bone and joint care', Icons.accessibility, Colors.blue),
            _buildServiceItem(context, 'Pediatrics', 'Children\'s healthcare', Icons.child_care, Colors.green),
          ]),
          const SizedBox(height: 24),
          _buildServiceCategory(context, 'Diagnostic Services', [
            _buildServiceItem(context, 'Radiology', 'X-ray, MRI, CT scans', Icons.camera_alt, Colors.orange),
            _buildServiceItem(context, 'Laboratory', 'Blood tests and analysis', Icons.science, Colors.teal),
            _buildServiceItem(context, 'Pathology', 'Disease diagnosis', Icons.biotech, Colors.indigo),
          ]),
          const SizedBox(height: 24),
          _buildServiceCategory(context, 'Surgical Services', [
            _buildServiceItem(context, 'General Surgery', 'Comprehensive surgical care', Icons.medical_services, Colors.blue),
            _buildServiceItem(context, 'Minimally Invasive', 'Laparoscopic procedures', Icons.precision_manufacturing, Colors.green),
            _buildServiceItem(context, 'Day Surgery', 'Same-day procedures', Icons.schedule, Colors.orange),
          ]),
        ],
      ),
    );
  }

  Widget _buildServiceCategory(BuildContext context, String title, List<Widget> services) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...services,
          ],
        ),
      ),
    );
  }

  Widget _buildServiceItem(BuildContext context, String title, String description, IconData icon, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.2),
          child: Icon(icon, color: color),
        ),
        title: Text(title),
        subtitle: Text(description),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () => _showServiceDetails(context, title, description),
      ),
    );
  }

  void _showServiceDetails(BuildContext context, String title, String description) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(description),
            const SizedBox(height: 16),
            const Text('Available Hours:'),
            const Text('Monday - Friday: 8:00 AM - 6:00 PM'),
            const Text('Saturday: 9:00 AM - 4:00 PM'),
            const Text('Sunday: Emergency only'),
            const SizedBox(height: 16),
            const Text('To book an appointment or learn more, please contact us or register for an account.'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please register to book appointments')),
              );
            },
            child: const Text('Book Appointment'),
          ),
        ],
      ),
    );
  }
}

class AppointmentBookingPage extends StatefulWidget {
  const AppointmentBookingPage({super.key});

  @override
  State<AppointmentBookingPage> createState() => _AppointmentBookingPageState();
}

class _AppointmentBookingPageState extends State<AppointmentBookingPage> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  String? _selectedDepartment;
  String? _selectedDoctor;
  DateTime? _selectedDate;
  String? _selectedTime;

  final List<String> _departments = [
    'General Medicine',
    'Cardiology',
    'Pediatrics',
    'Orthopedics',
    'Neurology',
    'Emergency',
  ];

  final Map<String, List<String>> _doctors = {
    'General Medicine': ['Dr. John Smith', 'Dr. Mary Johnson'],
    'Cardiology': ['Dr. Sarah Wilson', 'Dr. Michael Brown'],
    'Pediatrics': ['Dr. Emily Davis', 'Dr. James Miller'],
    'Orthopedics': ['Dr. Lisa Anderson', 'Dr. Robert Taylor'],
    'Neurology': ['Dr. Jennifer White', 'Dr. David Garcia'],
    'Emergency': ['Dr. Emergency Staff'],
  };

  final List<String> _timeSlots = [
    '9:00 AM', '10:00 AM', '11:00 AM', '2:00 PM', '3:00 PM', '4:00 PM'
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Book an Appointment', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            const Text('Please fill in your details to book an appointment with our medical professionals.'),
            const SizedBox(height: 24),

            // Personal Information
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Personal Information', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Full Name *',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _phoneController,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number *',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                        labelText: 'Email Address',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Appointment Details
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Appointment Details', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Department *',
                        border: OutlineInputBorder(),
                      ),
                      value: _selectedDepartment,
                      items: _departments.map((dept) => DropdownMenuItem(value: dept, child: Text(dept))).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedDepartment = value;
                          _selectedDoctor = null; // Reset doctor selection
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Doctor *',
                        border: OutlineInputBorder(),
                      ),
                      value: _selectedDoctor,
                      items: _selectedDepartment != null
                          ? _doctors[_selectedDepartment]!.map((doctor) => DropdownMenuItem(value: doctor, child: Text(doctor))).toList()
                          : [],
                      onChanged: (value) {
                        setState(() {
                          _selectedDoctor = value;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _selectDate(context),
                            icon: const Icon(Icons.calendar_today),
                            label: Text(_selectedDate != null
                                ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                                : 'Select Date *'),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            decoration: const InputDecoration(
                              labelText: 'Time *',
                              border: OutlineInputBorder(),
                            ),
                            value: _selectedTime,
                            items: _timeSlots.map((time) => DropdownMenuItem(value: time, child: Text(time))).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedTime = value;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const TextField(
                      decoration: InputDecoration(
                        labelText: 'Reason for Visit (Optional)',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Book Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _bookAppointment,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Book Appointment'),
              ),
            ),
            const SizedBox(height: 16),

            // Note
            Card(
              color: Colors.blue.withOpacity(0.1),
              child: const Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Important Notes:', style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    Text('• Please arrive 15 minutes before your appointment'),
                    Text('• Bring a valid ID and insurance card'),
                    Text('• For emergencies, call 911 or visit our emergency room'),
                    Text('• Cancellations must be made 24 hours in advance'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _bookAppointment() {
    if (_nameController.text.isEmpty ||
        _phoneController.text.isEmpty ||
        _selectedDepartment == null ||
        _selectedDoctor == null ||
        _selectedDate == null ||
        _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all required fields')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Appointment Booked!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Your appointment has been successfully booked.'),
            const SizedBox(height: 16),
            Text('Name: ${_nameController.text}'),
            Text('Doctor: $_selectedDoctor'),
            Text('Department: $_selectedDepartment'),
            Text('Date: ${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'),
            Text('Time: $_selectedTime'),
            const SizedBox(height: 16),
            const Text('You will receive a confirmation call within 24 hours.'),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _clearForm();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _clearForm() {
    setState(() {
      _nameController.clear();
      _phoneController.clear();
      _emailController.clear();
      _selectedDepartment = null;
      _selectedDoctor = null;
      _selectedDate = null;
      _selectedTime = null;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }
}

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ListView(
        children: [
          Text('Contact Us', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          const Text('Get in touch with Geraye Healthcare for any inquiries or assistance.'),
          const SizedBox(height: 24),

          // Emergency Contact
          Card(
            color: Colors.red.withOpacity(0.1),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.emergency, color: Colors.red),
                      const SizedBox(width: 8),
                      Text('Emergency', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.red)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildContactItem(Icons.call, 'Emergency Hotline', '911', () => _makeCall(context, '911')),
                  _buildContactItem(Icons.local_hospital, 'Emergency Room', '24/7 Available', () {}),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // General Contact
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('General Contact', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  _buildContactItem(Icons.call, 'Main Reception', '+1 (555) 123-4567', () => _makeCall(context, '+1 (555) 123-4567')),
                  _buildContactItem(Icons.email, 'Email', 'info@gerayehealthcare.com', () => _sendEmail(context, 'info@gerayehealthcare.com')),
                  _buildContactItem(Icons.fax, 'Fax', '+1 (555) 123-4568', () {}),
                  _buildContactItem(Icons.schedule, 'Hours', 'Mon-Fri: 8AM-6PM, Sat: 9AM-4PM', () {}),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Departments
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Department Contacts', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  _buildContactItem(Icons.favorite, 'Cardiology', '+1 (555) 123-4570', () => _makeCall(context, '+1 (555) 123-4570')),
                  _buildContactItem(Icons.child_care, 'Pediatrics', '+1 (555) 123-4571', () => _makeCall(context, '+1 (555) 123-4571')),
                  _buildContactItem(Icons.psychology, 'Neurology', '+1 (555) 123-4572', () => _makeCall(context, '+1 (555) 123-4572')),
                  _buildContactItem(Icons.accessibility, 'Orthopedics', '+1 (555) 123-4573', () => _makeCall(context, '+1 (555) 123-4573')),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Location
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Location', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  _buildContactItem(Icons.location_on, 'Address', '123 Healthcare Ave, Medical District, City 12345', () => _openMaps(context)),
                  _buildContactItem(Icons.directions_car, 'Parking', 'Free parking available', () {}),
                  _buildContactItem(Icons.accessible, 'Accessibility', 'Wheelchair accessible', () {}),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Social Media
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Follow Us', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildSocialButton(Icons.facebook, 'Facebook', () {}),
                      _buildSocialButton(Icons.alternate_email, 'Twitter', () {}),
                      _buildSocialButton(Icons.camera_alt, 'Instagram', () {}),
                      _buildSocialButton(Icons.video_library, 'YouTube', () {}),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Feedback Form
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Send us a Message', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  const TextField(
                    decoration: InputDecoration(
                      labelText: 'Your Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const TextField(
                    decoration: InputDecoration(
                      labelText: 'Email Address',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const TextField(
                    decoration: InputDecoration(
                      labelText: 'Subject',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const TextField(
                    decoration: InputDecoration(
                      labelText: 'Message',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 4,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _sendMessage(context),
                      child: const Text('Send Message'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactItem(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.arrow_forward_ios),
      onTap: onTap,
    );
  }

  Widget _buildSocialButton(IconData icon, String label, VoidCallback onTap) {
    return Column(
      children: [
        IconButton(
          onPressed: onTap,
          icon: Icon(icon, size: 32),
          style: IconButton.styleFrom(
            backgroundColor: Colors.blue.withOpacity(0.1),
            padding: const EdgeInsets.all(16),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  void _makeCall(BuildContext context, String number) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Make Call'),
        content: Text('Calling $number...'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Calling $number...')),
              );
            },
            child: const Text('Call'),
          ),
        ],
      ),
    );
  }

  void _sendEmail(BuildContext context, String email) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening email to $email...')),
    );
  }

  void _openMaps(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Opening maps...')),
    );
  }

  void _sendMessage(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Message Sent'),
        content: const Text('Thank you for your message. We will get back to you within 24 hours.'),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

// Placeholder classes for other dashboards
class PatientDashboard extends StatefulWidget {
  const PatientDashboard({super.key});

  @override
  State<PatientDashboard> createState() => _PatientDashboardState();
}

class _PatientDashboardState extends State<PatientDashboard> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const PatientHomePage(),
    const MyAppointmentsPage(),
    const MedicalHistoryPage(),
    const MessagesPage(),
    const PatientProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Health'),
        actions: [
          IconButton(
            onPressed: () => _showNotifications(context),
            icon: const Icon(Icons.notifications),
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Appointments'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
          BottomNavigationBarItem(icon: Icon(Icons.message), label: 'Messages'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  void _showNotifications(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Notifications'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.calendar_today, color: Colors.blue),
              title: Text('Appointment Reminder'),
              subtitle: Text('Tomorrow at 2:00 PM with Dr. Smith'),
            ),
            ListTile(
              leading: Icon(Icons.medication, color: Colors.green),
              title: Text('Medication Reminder'),
              subtitle: Text('Take your morning medication'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }
}

class PatientHomePage extends StatelessWidget {
  const PatientHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    child: Icon(Icons.person, size: 30),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Welcome back, John!', style: Theme.of(context).textTheme.titleLarge),
                        const Text('How are you feeling today?'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Quick Actions
          Text('Quick Actions', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildQuickAction(context, 'Book Appointment', Icons.calendar_today, Colors.blue),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildQuickAction(context, 'Emergency', Icons.emergency, Colors.red),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Upcoming Appointments
          Text('Upcoming Appointments', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.medical_services, color: Colors.blue),
              title: const Text('Dr. Sarah Smith'),
              subtitle: const Text('Tomorrow, 2:00 PM - General Checkup'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {},
            ),
          ),
          const SizedBox(height: 16),

          // Recent Prescriptions
          Text('Recent Prescriptions', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.medication, color: Colors.green),
              title: const Text('Amoxicillin 500mg'),
              subtitle: const Text('Take 2 times daily - 3 days remaining'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {},
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAction(BuildContext context, String title, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withOpacity(0.1),
                color.withOpacity(0.05),
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 28, color: color),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MyAppointmentsPage extends StatelessWidget {
  const MyAppointmentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          ElevatedButton.icon(
            onPressed: () => _showBookAppointment(context),
            icon: const Icon(Icons.add),
            label: const Text('Book New Appointment'),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              children: [
                _buildAppointmentCard(context, 'Dr. Sarah Smith', 'Tomorrow, 2:00 PM', 'General Checkup', 'Confirmed'),
                _buildAppointmentCard(context, 'Dr. Michael Brown', 'Jan 25, 10:00 AM', 'Follow-up', 'Pending'),
                _buildAppointmentCard(context, 'Dr. Emily Davis', 'Jan 20, 3:00 PM', 'Consultation', 'Completed'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentCard(BuildContext context, String doctor, String dateTime, String type, String status) {
    Color statusColor = status == 'Confirmed' ? Colors.green :
                       status == 'Pending' ? Colors.orange : Colors.grey;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.medical_services)),
        title: Text(doctor),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(dateTime),
            Text(type),
          ],
        ),
        trailing: Chip(
          label: Text(status),
          backgroundColor: statusColor.withOpacity(0.2),
          labelStyle: TextStyle(color: statusColor),
        ),
        onTap: () => _showAppointmentDetails(context, doctor, dateTime, type, status),
      ),
    );
  }

  void _showBookAppointment(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Book Appointment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Select Doctor'),
              items: const [
                DropdownMenuItem(value: 'dr1', child: Text('Dr. Sarah Smith')),
                DropdownMenuItem(value: 'dr2', child: Text('Dr. Michael Brown')),
              ],
              onChanged: (value) {},
            ),
            const SizedBox(height: 16),
            const TextField(decoration: InputDecoration(labelText: 'Preferred Date')),
            const SizedBox(height: 16),
            const TextField(decoration: InputDecoration(labelText: 'Reason for visit')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Book')),
        ],
      ),
    );
  }

  void _showAppointmentDetails(BuildContext context, String doctor, String dateTime, String type, String status) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Appointment Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Doctor: $doctor'),
            Text('Date & Time: $dateTime'),
            Text('Type: $type'),
            Text('Status: $status'),
            const SizedBox(height: 16),
            if (status == 'Confirmed') ...[
              const Text('Preparation Instructions:'),
              const Text('• Bring your ID and insurance card'),
              const Text('• Arrive 15 minutes early'),
              const Text('• Bring list of current medications'),
            ],
          ],
        ),
        actions: [
          if (status == 'Confirmed')
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel Appointment'),
            ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class MedicalHistoryPage extends StatelessWidget {
  const MedicalHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ListView(
        children: [
          _buildHistorySection(context, 'Recent Visits', [
            _buildHistoryItem(context, 'General Checkup', 'Dr. Sarah Smith', 'Jan 15, 2024'),
            _buildHistoryItem(context, 'Blood Test', 'Dr. Michael Brown', 'Jan 10, 2024'),
          ]),
          const SizedBox(height: 24),
          _buildHistorySection(context, 'Prescriptions', [
            _buildPrescriptionItem(context, 'Amoxicillin 500mg', 'Take 2 times daily', 'Active'),
            _buildPrescriptionItem(context, 'Ibuprofen 200mg', 'As needed for pain', 'Completed'),
          ]),
          const SizedBox(height: 24),
          _buildHistorySection(context, 'Test Results', [
            _buildTestResultItem(context, 'Blood Test', 'Normal', 'Jan 10, 2024'),
            _buildTestResultItem(context, 'X-Ray Chest', 'Normal', 'Dec 20, 2023'),
          ]),
        ],
      ),
    );
  }

  Widget _buildHistorySection(BuildContext context, String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        ...items,
      ],
    );
  }

  Widget _buildHistoryItem(BuildContext context, String title, String doctor, String date) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.medical_services),
        title: Text(title),
        subtitle: Text('$doctor • $date'),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {},
      ),
    );
  }

  Widget _buildPrescriptionItem(BuildContext context, String medication, String instructions, String status) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.medication),
        title: Text(medication),
        subtitle: Text(instructions),
        trailing: Chip(
          label: Text(status),
          backgroundColor: status == 'Active' ? Colors.green.withOpacity(0.2) : Colors.grey.withOpacity(0.2),
        ),
        onTap: () {},
      ),
    );
  }

  Widget _buildTestResultItem(BuildContext context, String test, String result, String date) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.assignment),
        title: Text(test),
        subtitle: Text(date),
        trailing: Chip(
          label: Text(result),
          backgroundColor: result == 'Normal' ? Colors.green.withOpacity(0.2) : Colors.orange.withOpacity(0.2),
        ),
        onTap: () {},
      ),
    );
  }
}

class MessagesPage extends StatelessWidget {
  const MessagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Search bar
          TextField(
            decoration: const InputDecoration(
              labelText: 'Search conversations...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              children: [
                _buildMessageItem(context, 'Dr. Sarah Smith', 'Your test results are ready for review', '2 min ago', true),
                _buildMessageItem(context, 'Geraye Healthcare', 'Appointment reminder: Tomorrow at 2:00 PM', '1 hour ago', false),
                _buildMessageItem(context, 'Dr. Michael Brown', 'Please take your medication as prescribed', '1 day ago', false),
                _buildMessageItem(context, 'Pharmacy', 'Your prescription is ready for pickup', '2 days ago', false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageItem(BuildContext context, String sender, String message, String time, bool unread) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: unread ? Theme.of(context).colorScheme.primary : Colors.grey,
          child: Text(sender[0]),
        ),
        title: Text(
          sender,
          style: TextStyle(fontWeight: unread ? FontWeight.bold : FontWeight.normal),
        ),
        subtitle: Text(
          message,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontWeight: unread ? FontWeight.w500 : FontWeight.normal),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(time, style: const TextStyle(fontSize: 12)),
            if (unread) ...[
              const SizedBox(height: 4),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
        onTap: () => _openChat(context, sender),
      ),
    );
  }

  void _openChat(BuildContext context, String sender) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatPage(sender: sender),
      ),
    );
  }
}

class ChatPage extends StatefulWidget {
  final String sender;

  const ChatPage({super.key, required this.sender});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, dynamic>> _messages = [
    {'text': 'Hello! Your test results are ready.', 'isMe': false, 'time': '10:30 AM'},
    {'text': 'Thank you doctor. What do they show?', 'isMe': true, 'time': '10:32 AM'},
    {'text': 'Everything looks normal. Your blood pressure and cholesterol levels are within healthy ranges.', 'isMe': false, 'time': '10:35 AM'},
    {'text': 'That\'s great news! Thank you.', 'isMe': true, 'time': '10:36 AM'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.sender),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.videocam)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.call)),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _buildMessageBubble(message);
              },
            ),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> message) {
    final isMe = message['isMe'] as bool;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isMe ? Theme.of(context).colorScheme.primary : Colors.grey[300],
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(20),
              topRight: const Radius.circular(20),
              bottomLeft: isMe ? const Radius.circular(20) : const Radius.circular(4),
              bottomRight: isMe ? const Radius.circular(4) : const Radius.circular(20),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                message['text'],
                style: TextStyle(
                  color: isMe ? Colors.white : Colors.black87,
                  fontSize: 16,
                ),
                softWrap: true,
              ),
              const SizedBox(height: 6),
              Text(
                message['time'],
                style: TextStyle(
                  fontSize: 12,
                  color: isMe ? Colors.white70 : Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: Colors.grey.withOpacity(0.3),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: 40,
                  maxHeight: 120,
                ),
                child: TextField(
                  controller: _messageController,
                  maxLines: null,
                  textInputAction: TextInputAction.newline,
                  decoration: InputDecoration(
                    hintText: 'Type a message...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: Colors.grey.withOpacity(0.3)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: Colors.grey.withOpacity(0.3)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: Theme.of(context).colorScheme.primary),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    filled: true,
                    fillColor: Colors.grey.withOpacity(0.1),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                onPressed: _sendMessage,
                icon: const Icon(Icons.send, color: Colors.white),
                iconSize: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _sendMessage() {
    if (_messageController.text.trim().isNotEmpty) {
      setState(() {
        _messages.add({
          'text': _messageController.text.trim(),
          'isMe': true,
          'time': 'Now',
        });
      });
      _messageController.clear();
    }
  }
}

class PatientProfilePage extends StatelessWidget {
  const PatientProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ListView(
        children: [
          // Profile Header
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 50,
                    child: Icon(Icons.person, size: 50),
                  ),
                  const SizedBox(height: 16),
                  Text('John Doe', style: Theme.of(context).textTheme.headlineSmall),
                  const Text('Patient ID: P001234'),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit Profile'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Personal Information
          _buildInfoSection(context, 'Personal Information', [
            _buildInfoItem('Email', 'john.doe@email.com'),
            _buildInfoItem('Phone', '+1 (555) 123-4567'),
            _buildInfoItem('Date of Birth', 'January 15, 1985'),
            _buildInfoItem('Blood Type', 'O+'),
            _buildInfoItem('Emergency Contact', 'Jane Doe - (555) 987-6543'),
          ]),
          const SizedBox(height: 16),

          // Medical Information
          _buildInfoSection(context, 'Medical Information', [
            _buildInfoItem('Allergies', 'Penicillin, Peanuts'),
            _buildInfoItem('Chronic Conditions', 'Hypertension'),
            _buildInfoItem('Current Medications', 'Lisinopril 10mg'),
            _buildInfoItem('Insurance', 'Blue Cross Blue Shield'),
          ]),
          const SizedBox(height: 16),

          // Settings
          _buildInfoSection(context, 'Settings', [
            ListTile(
              leading: const Icon(Icons.notifications),
              title: const Text('Notifications'),
              trailing: Switch(value: true, onChanged: (value) {}),
            ),
            ListTile(
              leading: const Icon(Icons.security),
              title: const Text('Privacy Settings'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.help),
              title: const Text('Help & Support'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: () {},
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildInfoSection(BuildContext context, String title, List<Widget> items) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...items,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class DoctorDashboard extends StatefulWidget {
  const DoctorDashboard({super.key});

  @override
  State<DoctorDashboard> createState() => _DoctorDashboardState();
}

class _DoctorDashboardState extends State<DoctorDashboard> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const DoctorHomePage(),
    const DoctorPatientsPage(),
    const DoctorSchedulePage(),
    const MessagesPage(),
    const DoctorProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dr. Dashboard'),
        actions: [
          IconButton(
            onPressed: () => _showEmergencyAlert(context),
            icon: const Icon(Icons.emergency, color: Colors.red),
          ),
          IconButton(
            onPressed: () => _showNotifications(context),
            icon: const Icon(Icons.notifications),
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Patients'),
          BottomNavigationBarItem(icon: Icon(Icons.schedule), label: 'Schedule'),
          BottomNavigationBarItem(icon: Icon(Icons.message), label: 'Messages'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  void _showEmergencyAlert(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.emergency, color: Colors.red),
            SizedBox(width: 8),
            Text('Emergency Alert'),
          ],
        ),
        content: const Text('Send emergency alert to all staff?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Emergency alert sent to all staff')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Send Alert'),
          ),
        ],
      ),
    );
  }

  void _showNotifications(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Notifications'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.person_add, color: Colors.blue),
              title: Text('New Patient Assigned'),
              subtitle: Text('John Smith - Room 205'),
            ),
            ListTile(
              leading: Icon(Icons.warning, color: Colors.orange),
              title: Text('Lab Results Ready'),
              subtitle: Text('Patient: Mary Johnson'),
            ),
            ListTile(
              leading: Icon(Icons.schedule, color: Colors.green),
              title: Text('Next Appointment'),
              subtitle: Text('In 30 minutes - Room 101'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }
}

class DoctorHomePage extends StatelessWidget {
  const DoctorHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          // Welcome Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    child: Icon(Icons.medical_services, size: 30),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Good morning, Dr. Smith!', style: Theme.of(context).textTheme.titleLarge),
                        const Text('You have 8 appointments today'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Quick Stats
          Row(
            children: [
              Expanded(child: _buildStatCard(context, 'Today\'s Patients', '8', Icons.people, Colors.blue)),
              const SizedBox(width: 16),
              Expanded(child: _buildStatCard(context, 'Pending Results', '3', Icons.assignment, Colors.orange)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildStatCard(context, 'Emergency Cases', '1', Icons.emergency, Colors.red)),
              const SizedBox(width: 16),
              Expanded(child: _buildStatCard(context, 'Messages', '5', Icons.message, Colors.green)),
            ],
          ),
          const SizedBox(height: 24),

          // Next Appointment
          Text('Next Appointment', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Text('JS')),
              title: const Text('John Smith'),
              subtitle: const Text('10:30 AM - General Checkup\nRoom 205'),
              trailing: ElevatedButton(
                onPressed: () {},
                child: const Text('Start'),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Quick Actions
          Text('Quick Actions', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildQuickAction(context, 'Write Prescription', Icons.medication, Colors.green)),
              const SizedBox(width: 16),
              Expanded(child: _buildQuickAction(context, 'View Lab Results', Icons.science, Colors.blue)),
            ],
          ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: color)),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction(BuildContext context, String title, IconData icon, Color color) {
    return Card(
      child: InkWell(
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(height: 8),
              Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}

class DoctorPatientsPage extends StatefulWidget {
  const DoctorPatientsPage({super.key});

  @override
  State<DoctorPatientsPage> createState() => _DoctorPatientsPageState();
}

class _DoctorPatientsPageState extends State<DoctorPatientsPage> with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<Map<String, dynamic>> _patients = [
    {'name': 'John Smith', 'id': 'P001', 'room': '205', 'condition': 'Hypertension', 'status': 'Stable', 'nextVisit': 'Today 10:30 AM'},
    {'name': 'Mary Johnson', 'id': 'P002', 'room': '103', 'condition': 'Diabetes', 'status': 'Monitoring', 'nextVisit': 'Today 2:00 PM'},
    {'name': 'Robert Brown', 'id': 'P003', 'room': 'ER-1', 'condition': 'Chest Pain', 'status': 'Critical', 'nextVisit': 'Now'},
    {'name': 'Lisa Davis', 'id': 'P004', 'room': '210', 'condition': 'Post-Surgery', 'status': 'Recovering', 'nextVisit': 'Tomorrow 9:00 AM'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              labelText: 'Search patients...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
          const SizedBox(height: 16),
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'All'),
              Tab(text: 'Today'),
              Tab(text: 'Critical'),
              Tab(text: 'Follow-up'),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildPatientsList(_patients),
                _buildPatientsList(_patients.where((p) => p['nextVisit'].contains('Today')).toList()),
                _buildPatientsList(_patients.where((p) => p['status'] == 'Critical').toList()),
                _buildPatientsList(_patients.where((p) => p['status'] == 'Recovering').toList()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientsList(List<Map<String, dynamic>> patients) {
    final filteredPatients = _searchQuery.isEmpty
        ? patients
        : patients.where((p) => p['name'].toLowerCase().contains(_searchQuery.toLowerCase())).toList();

    return ListView.builder(
      itemCount: filteredPatients.length,
      itemBuilder: (context, index) {
        final patient = filteredPatients[index];
        final statusColor = _getStatusColor(patient['status']);

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: statusColor.withOpacity(0.2),
              child: Text(patient['name'][0], style: TextStyle(color: statusColor)),
            ),
            title: Text(patient['name']),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${patient['id']} • Room ${patient['room']}'),
                Text('${patient['condition']} • ${patient['nextVisit']}'),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Chip(
                  label: Text(patient['status']),
                  backgroundColor: statusColor.withOpacity(0.2),
                  labelStyle: TextStyle(color: statusColor, fontSize: 12),
                ),
                const Icon(Icons.arrow_forward_ios, size: 16),
              ],
            ),
            onTap: () => _showPatientDetails(context, patient),
          ),
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'critical': return Colors.red;
      case 'stable': return Colors.green;
      case 'monitoring': return Colors.orange;
      case 'recovering': return Colors.blue;
      default: return Colors.grey;
    }
  }

  void _showPatientDetails(BuildContext context, Map<String, dynamic> patient) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(patient['name']),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Patient ID', patient['id']),
              _buildDetailRow('Room', patient['room']),
              _buildDetailRow('Condition', patient['condition']),
              _buildDetailRow('Status', patient['status']),
              _buildDetailRow('Next Visit', patient['nextVisit']),
              _buildDetailRow('Age', '45 years'),
              _buildDetailRow('Blood Type', 'O+'),
              _buildDetailRow('Allergies', 'Penicillin'),
              _buildDetailRow('Last Vitals', 'BP: 120/80, HR: 72'),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _writePrescription(context, patient);
                      },
                      icon: const Icon(Icons.medication),
                      label: const Text('Prescribe'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _addNotes(context, patient);
                      },
                      icon: const Icon(Icons.note_add),
                      label: const Text('Add Notes'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _viewMedicalHistory(context, patient);
            },
            child: const Text('View History'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _writePrescription(BuildContext context, Map<String, dynamic> patient) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Prescription for ${patient['name']}'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(decoration: InputDecoration(labelText: 'Medication Name')),
            SizedBox(height: 16),
            TextField(decoration: InputDecoration(labelText: 'Dosage')),
            SizedBox(height: 16),
            TextField(decoration: InputDecoration(labelText: 'Frequency')),
            SizedBox(height: 16),
            TextField(decoration: InputDecoration(labelText: 'Duration')),
            SizedBox(height: 16),
            TextField(decoration: InputDecoration(labelText: 'Instructions'), maxLines: 3),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Prescription saved successfully')),
              );
            },
            child: const Text('Save Prescription'),
          ),
        ],
      ),
    );
  }

  void _addNotes(BuildContext context, Map<String, dynamic> patient) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Notes for ${patient['name']}'),
        content: const TextField(
          decoration: InputDecoration(
            labelText: 'Medical Notes',
            border: OutlineInputBorder(),
          ),
          maxLines: 5,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notes saved successfully')),
              );
            },
            child: const Text('Save Notes'),
          ),
        ],
      ),
    );
  }

  void _viewMedicalHistory(BuildContext context, Map<String, dynamic> patient) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${patient['name']} - Medical History'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              _buildHistoryItem('2024-01-15', 'General Checkup', 'Normal vitals, continue medication'),
              _buildHistoryItem('2024-01-10', 'Blood Test', 'Cholesterol slightly elevated'),
              _buildHistoryItem('2024-01-05', 'Follow-up', 'Blood pressure controlled'),
              _buildHistoryItem('2023-12-20', 'Initial Consultation', 'Diagnosed with hypertension'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(String date, String type, String notes) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.medical_services),
        title: Text(type),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(date),
            Text(notes, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class DoctorSchedulePage extends StatefulWidget {
  const DoctorSchedulePage({super.key});

  @override
  State<DoctorSchedulePage> createState() => _DoctorSchedulePageState();
}

class _DoctorSchedulePageState extends State<DoctorSchedulePage> with TickerProviderStateMixin {
  late TabController _tabController;

  final List<Map<String, dynamic>> _todaySchedule = [
    {'time': '09:00 AM', 'patient': 'John Smith', 'type': 'Checkup', 'room': '205', 'status': 'Scheduled'},
    {'time': '10:30 AM', 'patient': 'Mary Johnson', 'type': 'Follow-up', 'room': '103', 'status': 'In Progress'},
    {'time': '11:00 AM', 'patient': 'Robert Brown', 'type': 'Consultation', 'room': '210', 'status': 'Scheduled'},
    {'time': '02:00 PM', 'patient': 'Lisa Davis', 'type': 'Surgery Prep', 'room': '301', 'status': 'Scheduled'},
    {'time': '03:30 PM', 'patient': 'James Wilson', 'type': 'Post-Op', 'room': '205', 'status': 'Scheduled'},
  ];

  final List<Map<String, dynamic>> _weekSchedule = [
    {'day': 'Monday', 'shift': '8:00 AM - 6:00 PM', 'patients': 8, 'status': 'Active'},
    {'day': 'Tuesday', 'shift': '8:00 AM - 6:00 PM', 'patients': 6, 'status': 'Active'},
    {'day': 'Wednesday', 'shift': 'Off', 'patients': 0, 'status': 'Off'},
    {'day': 'Thursday', 'shift': '8:00 AM - 6:00 PM', 'patients': 7, 'status': 'Active'},
    {'day': 'Friday', 'shift': '8:00 AM - 4:00 PM', 'patients': 5, 'status': 'Active'},
    {'day': 'Saturday', 'shift': '10:00 AM - 2:00 PM', 'patients': 3, 'status': 'Active'},
    {'day': 'Sunday', 'shift': 'On Call', 'patients': 0, 'status': 'On Call'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Today'),
              Tab(text: 'Week'),
              Tab(text: 'Availability'),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTodaySchedule(),
                _buildWeekSchedule(),
                _buildAvailabilitySettings(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodaySchedule() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Today\'s Schedule', style: Theme.of(context).textTheme.titleLarge),
            ElevatedButton.icon(
              onPressed: () => _addAppointment(context),
              icon: const Icon(Icons.add),
              label: const Text('Add'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            itemCount: _todaySchedule.length,
            itemBuilder: (context, index) {
              final appointment = _todaySchedule[index];
              final statusColor = _getAppointmentStatusColor(appointment['status']);

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: statusColor.withOpacity(0.2),
                    child: Text(appointment['time'].substring(0, 2), style: TextStyle(color: statusColor)),
                  ),
                  title: Text(appointment['patient']),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${appointment['time']} • Room ${appointment['room']}'),
                      Text(appointment['type']),
                    ],
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Chip(
                        label: Text(appointment['status']),
                        backgroundColor: statusColor.withOpacity(0.2),
                        labelStyle: TextStyle(color: statusColor, fontSize: 12),
                      ),
                      const Icon(Icons.arrow_forward_ios, size: 16),
                    ],
                  ),
                  onTap: () => _showAppointmentDetails(context, appointment),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildWeekSchedule() {
    return Column(
      children: [
        Text('Weekly Schedule', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            itemCount: _weekSchedule.length,
            itemBuilder: (context, index) {
              final day = _weekSchedule[index];
              final statusColor = _getDayStatusColor(day['status']);

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: statusColor.withOpacity(0.2),
                    child: Text(day['day'][0], style: TextStyle(color: statusColor)),
                  ),
                  title: Text(day['day']),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(day['shift']),
                      if (day['patients'] > 0) Text('${day['patients']} patients'),
                    ],
                  ),
                  trailing: Chip(
                    label: Text(day['status']),
                    backgroundColor: statusColor.withOpacity(0.2),
                    labelStyle: TextStyle(color: statusColor, fontSize: 12),
                  ),
                  onTap: () => _showDayDetails(context, day),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAvailabilitySettings() {
    return Column(
      children: [
        Text('Availability Settings', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Available for Emergency Calls'),
                  subtitle: const Text('Receive emergency notifications'),
                  value: true,
                  onChanged: (value) {},
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Accept New Patients'),
                  subtitle: const Text('Allow new patient assignments'),
                  value: false,
                  onChanged: (value) {},
                ),
                const Divider(),
                ListTile(
                  title: const Text('Working Hours'),
                  subtitle: const Text('8:00 AM - 6:00 PM'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () => _editWorkingHours(context),
                ),
                const Divider(),
                ListTile(
                  title: const Text('Break Times'),
                  subtitle: const Text('12:00 PM - 1:00 PM'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () => _editBreakTimes(context),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () => _requestTimeOff(context),
          icon: const Icon(Icons.event_busy),
          label: const Text('Request Time Off'),
        ),
      ],
    );
  }

  Color _getAppointmentStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'scheduled': return Colors.blue;
      case 'in progress': return Colors.orange;
      case 'completed': return Colors.green;
      case 'cancelled': return Colors.red;
      default: return Colors.grey;
    }
  }

  Color _getDayStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active': return Colors.green;
      case 'off': return Colors.grey;
      case 'on call': return Colors.orange;
      default: return Colors.grey;
    }
  }

  void _addAppointment(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Appointment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Patient'),
              items: const [
                DropdownMenuItem(value: 'p1', child: Text('John Smith')),
                DropdownMenuItem(value: 'p2', child: Text('Mary Johnson')),
              ],
              onChanged: (value) {},
            ),
            const SizedBox(height: 16),
            const TextField(decoration: InputDecoration(labelText: 'Time')),
            const SizedBox(height: 16),
            const TextField(decoration: InputDecoration(labelText: 'Room')),
            const SizedBox(height: 16),
            const TextField(decoration: InputDecoration(labelText: 'Type')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Add')),
        ],
      ),
    );
  }

  void _showAppointmentDetails(BuildContext context, Map<String, dynamic> appointment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Appointment Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Patient: ${appointment['patient']}'),
            Text('Time: ${appointment['time']}'),
            Text('Room: ${appointment['room']}'),
            Text('Type: ${appointment['type']}'),
            Text('Status: ${appointment['status']}'),
          ],
        ),
        actions: [
          if (appointment['status'] == 'Scheduled')
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  appointment['status'] = 'In Progress';
                });
              },
              child: const Text('Start'),
            ),
          if (appointment['status'] == 'In Progress')
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  appointment['status'] = 'Completed';
                });
              },
              child: const Text('Complete'),
            ),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showDayDetails(BuildContext context, Map<String, dynamic> day) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${day['day']} Schedule'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Shift: ${day['shift']}'),
            Text('Patients: ${day['patients']}'),
            Text('Status: ${day['status']}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _editWorkingHours(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Working Hours'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(decoration: InputDecoration(labelText: 'Start Time')),
            SizedBox(height: 16),
            TextField(decoration: InputDecoration(labelText: 'End Time')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Save')),
        ],
      ),
    );
  }

  void _editBreakTimes(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Break Times'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(decoration: InputDecoration(labelText: 'Break Start')),
            SizedBox(height: 16),
            TextField(decoration: InputDecoration(labelText: 'Break End')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Save')),
        ],
      ),
    );
  }

  void _requestTimeOff(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Request Time Off'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(decoration: InputDecoration(labelText: 'Start Date')),
            SizedBox(height: 16),
            TextField(decoration: InputDecoration(labelText: 'End Date')),
            SizedBox(height: 16),
            TextField(decoration: InputDecoration(labelText: 'Reason'), maxLines: 3),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Time off request submitted')),
              );
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }
}

// AdminDashboard is now imported from doctor_profile_admin.dart
