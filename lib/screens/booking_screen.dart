import 'package:flutter/material.dart';

import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../models/appointment.dart';
import '../utils/validators.dart';
import 'appointments_screen.dart';

class BookingScreen extends StatefulWidget {
  final int doctorId;
  final String doctorName;
  final String city;

  const BookingScreen({
    super.key,
    required this.doctorId,
    required this.doctorName,
    required this.city,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: today,
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      _dateController.text =
      '${picked.year}-${_two(picked.month)}-${_two(picked.day)}';
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      _timeController.text = '${_two(picked.hour)}:${_two(picked.minute)}';
    }
  }

  Future<void> _confirm() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final services = ServiceScope.of(context);
    await services.store.insert(
      Appointment(
        doctorId: widget.doctorId,
        doctorName: widget.doctorName,
        patientName: _nameController.text.trim(),
        phone: _phoneController.text,
        date: _dateController.text,
        time: _timeController.text,
        userEmail: services.auth.currentEmail ?? '',
      ),
    );
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Booking saved')),
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const AppointmentsScreen()),
    );
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Book')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                key: K.bookingDoctorCard,
                color: const Color(0xFFE0F2F1), // light teal tint
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Dr. ${widget.doctorName}',
                          style: textTheme.titleMedium),
                      Text(widget.city, style: textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                key: K.patientName,
                controller: _nameController,
                decoration: _decoration('Patient name *'),
                validator: validatePatientName,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: K.phone,
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: _decoration('Phone *'),
                validator: validatePhone,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: K.date,
                controller: _dateController,
                readOnly: true,
                onTap: _pickDate,
                decoration: _decoration('Date *'),
                validator: validateDate,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: K.time,
                controller: _timeController,
                readOnly: true,
                onTap: _pickTime,
                decoration: _decoration('Time *'),
                validator: validateTime,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                key: K.confirm,
                onPressed: _saving ? null : _confirm,
                child: const Text('Confirm booking'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}