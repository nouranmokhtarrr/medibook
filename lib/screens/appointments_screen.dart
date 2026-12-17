import 'package:flutter/material.dart';

import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../models/appointment.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  List<Appointment> _appointments = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final appointments = await ServiceScope.of(context).store.getAll();
    if (!mounted) return;
    setState(() {
      _appointments = appointments;
      _loading = false;
    });
  }

  Future<void> _delete(int id) async {
    final store = ServiceScope.of(context).store;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete booking?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            key: K.cancelDelete,
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: K.confirmDelete,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await store.delete(id);
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My appointments')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_appointments.isEmpty) {
      return const Center(
        child: Text('No bookings yet.', key: K.emptyAppointments),
      );
    }

    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Total: ${_appointments.length}'),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            itemCount: _appointments.length,
            itemBuilder: (context, index) {
              final a = _appointments[index];
              return Card(
                key: K.appointmentCard(a.id!),
                child: ListTile(
                  title: Text(a.patientName, style: textTheme.titleMedium),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Dr. ${a.doctorName}', style: textTheme.bodyMedium),
                      Text('${a.date} · ${a.time}', style: textTheme.bodyMedium),
                    ],
                  ),
                  trailing: IconButton(
                    key: K.appointmentDelete(a.id!),
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _delete(a.id!),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}