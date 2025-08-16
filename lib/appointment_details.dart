import 'package:flutter/material.dart';
import 'appointment_service.dart';

class PatientProfileScreen extends StatelessWidget {
  final String patientId;
  const PatientProfileScreen({Key? key, required this.patientId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Placeholder: Display patientId. Replace with real fetch/profile UI as needed.
    return Scaffold(
      appBar: AppBar(title: const Text('Patient Profile')),
      body: Center(
        child: Text('Patient ID: ' + patientId),
      ),
    );
  }
}

class AppointmentDetails extends StatelessWidget {
  final Map appointment;
  const AppointmentDetails({Key? key, required this.appointment}) : super(key: key);

  String _formatDateTime(String? dateTimeStr) {
    if (dateTimeStr == null) return '';
    final dt = DateTime.tryParse(dateTimeStr);
    if (dt == null) return dateTimeStr;
    return "${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Appointments')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundImage: AssetImage('assets/images/avatar_placeholder.png'),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Patient name clickable
                    GestureDetector(
                      onTap: () {
                        if (appointment['patientId'] != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PatientProfileScreen(patientId: appointment['patientId']),
                            ),
                          );
                        }
                      },
                      child: Text(
                        appointment['patientName'] ?? 'Unknown',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.blue,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                    Text(_formatDateTime(appointment['scheduledAt']?.toString()), style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Description', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(appointment['notes'] ?? 'No description'),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
                  onPressed: () async {
                    await AppointmentService.acceptAppointment(appointment['id']);
                    Navigator.pop(context); // Go back to refresh the list
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.cancel, color: Colors.red, size: 48),
                  onPressed: () async {
                    await AppointmentService.rejectAppointment(appointment['id']);
                    Navigator.pop(context); // Go back to refresh the list
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}