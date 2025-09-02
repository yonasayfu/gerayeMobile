import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';

class VisitFormPage extends ConsumerStatefulWidget {
  final String? visitId;

  const VisitFormPage({super.key, this.visitId});

  @override
  ConsumerState<VisitFormPage> createState() => _VisitFormPageState();
}

class _VisitFormPageState extends ConsumerState<VisitFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  
  String? _selectedPatient;
  String? _selectedStaff;
  String? _selectedService;
  String? _selectedPriority = 'normal';
  DateTime? _visitDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  
  bool _isLoading = false;
  bool get _isEditing => widget.visitId != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Visit' : 'Schedule Visit'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPatientSelection(),
              const SizedBox(height: 24),
              _buildServiceSelection(),
              const SizedBox(height: 24),
              _buildStaffSelection(),
              const SizedBox(height: 24),
              _buildDateTimeSelection(),
              const SizedBox(height: 24),
              _buildPrioritySelection(),
              const SizedBox(height: 24),
              _buildNotesSection(),
              const SizedBox(height: 32),
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPatientSelection() {
    return _buildSection(
      'Patient Information',
      [
        DropdownButtonFormField<String>(
          value: _selectedPatient,
          decoration: const InputDecoration(
            labelText: 'Select Patient *',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(value: '1', child: Text('John Doe')),
            DropdownMenuItem(value: '2', child: Text('Jane Smith')),
            DropdownMenuItem(value: '3', child: Text('Robert Johnson')),
          ],
          onChanged: (value) => setState(() => _selectedPatient = value),
          validator: (value) => value == null ? 'Please select a patient' : null,
        ),
      ],
    );
  }

  Widget _buildServiceSelection() {
    return _buildSection(
      'Service Information',
      [
        DropdownButtonFormField<String>(
          value: _selectedService,
          decoration: const InputDecoration(
            labelText: 'Select Service *',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(value: 'consultation', child: Text('General Consultation')),
            DropdownMenuItem(value: 'checkup', child: Text('Health Checkup')),
            DropdownMenuItem(value: 'treatment', child: Text('Treatment')),
            DropdownMenuItem(value: 'follow_up', child: Text('Follow-up Visit')),
          ],
          onChanged: (value) => setState(() => _selectedService = value),
          validator: (value) => value == null ? 'Please select a service' : null,
        ),
      ],
    );
  }

  Widget _buildStaffSelection() {
    return _buildSection(
      'Staff Assignment',
      [
        DropdownButtonFormField<String>(
          value: _selectedStaff,
          decoration: const InputDecoration(
            labelText: 'Assign Staff',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(value: '1', child: Text('Dr. Smith - General Medicine')),
            DropdownMenuItem(value: '2', child: Text('Dr. Johnson - Cardiology')),
            DropdownMenuItem(value: '3', child: Text('Nurse Williams - General Care')),
          ],
          onChanged: (value) => setState(() => _selectedStaff = value),
        ),
      ],
    );
  }

  Widget _buildDateTimeSelection() {
    return _buildSection(
      'Date & Time',
      [
        InkWell(
          onTap: _selectDate,
          child: InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Visit Date *',
              border: OutlineInputBorder(),
            ),
            child: Text(
              _visitDate != null
                  ? '${_visitDate!.day}/${_visitDate!.month}/${_visitDate!.year}'
                  : 'Select visit date',
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: _selectStartTime,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Start Time *',
                    border: OutlineInputBorder(),
                  ),
                  child: Text(
                    _startTime != null
                        ? _startTime!.format(context)
                        : 'Select start time',
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: InkWell(
                onTap: _selectEndTime,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'End Time',
                    border: OutlineInputBorder(),
                  ),
                  child: Text(
                    _endTime != null
                        ? _endTime!.format(context)
                        : 'Select end time',
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPrioritySelection() {
    return _buildSection(
      'Priority',
      [
        DropdownButtonFormField<String>(
          value: _selectedPriority,
          decoration: const InputDecoration(
            labelText: 'Priority Level',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(value: 'low', child: Text('Low Priority')),
            DropdownMenuItem(value: 'normal', child: Text('Normal')),
            DropdownMenuItem(value: 'high', child: Text('High Priority')),
            DropdownMenuItem(value: 'urgent', child: Text('Urgent')),
            DropdownMenuItem(value: 'emergency', child: Text('Emergency')),
          ],
          onChanged: (value) => setState(() => _selectedPriority = value),
        ),
      ],
    );
  }

  Widget _buildNotesSection() {
    return _buildSection(
      'Additional Information',
      [
        TextFormField(
          controller: _notesController,
          decoration: const InputDecoration(
            labelText: 'Notes',
            border: OutlineInputBorder(),
            hintText: 'Add any additional notes or special instructions...',
          ),
          maxLines: 4,
        ),
      ],
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ...children,
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _isLoading ? null : () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _isLoading ? null : _saveVisit,
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(_isEditing ? 'Update' : 'Schedule'),
          ),
        ),
      ],
    );
  }

  void _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _visitDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (date != null) {
      setState(() => _visitDate = date);
    }
  }

  void _selectStartTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _startTime ?? TimeOfDay.now(),
    );
    
    if (time != null) {
      setState(() => _startTime = time);
    }
  }

  void _selectEndTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _endTime ?? TimeOfDay.now(),
    );
    
    if (time != null) {
      setState(() => _endTime = time);
    }
  }

  void _saveVisit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_visitDate == null || _startTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select visit date and start time'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final visitData = {
        'patient_id': _selectedPatient,
        'service_type': _selectedService,
        'assigned_staff_id': _selectedStaff,
        'visit_date': _visitDate!.toIso8601String().split('T')[0],
        'scheduled_start_time': '${_startTime!.hour.toString().padLeft(2, '0')}:${_startTime!.minute.toString().padLeft(2, '0')}:00',
        'scheduled_end_time': _endTime != null 
            ? '${_endTime!.hour.toString().padLeft(2, '0')}:${_endTime!.minute.toString().padLeft(2, '0')}:00'
            : null,
        'priority': _selectedPriority,
        'service_notes': _notesController.text.isEmpty ? null : _notesController.text,
      };

      // Save visit logic here
      // if (_isEditing) {
      //   await ref.read(visitFormProvider.notifier).updateVisit(widget.visitId!, visitData);
      // } else {
      //   await ref.read(visitFormProvider.notifier).createVisit(visitData);
      // }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing ? 'Visit updated successfully' : 'Visit scheduled successfully'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
