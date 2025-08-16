import 'package:flutter/material.dart';
import 'paid_appointment_service.dart';
import 'services/auth_service.dart';
import 'medical_reports_screen.dart';

class EnterMedicalData extends StatefulWidget {
  const EnterMedicalData({Key? key}) : super(key: key);

  @override
  _EnterMedicalDataState createState() => _EnterMedicalDataState();
}

class _EnterMedicalDataState extends State<EnterMedicalData> {
  List<Map<String, dynamic>> _appointments = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  Future<void> _loadAppointments() async {
    try {
      setState(() {
        _loading = true;
        _error = null;
      });

      // Get current doctor from AuthService
      final authService = AuthService();
      final currentDoctor = await authService.getCurrentDoctor();

      if (currentDoctor == null) {
        setState(() {
          _error = 'Doctor information not available';
          _loading = false;
        });
        return;
      }

      // Get regular appointments for this doctor
      // Get finished paid appointments for this doctor (for medical data entry)
      final finishedPaidAppointments =
          await PaidAppointmentService.getDoctorFinishedAppointments();

      // Map finished appointments to the expected format
      final medicalDataAppointments =
          finishedPaidAppointments.map((appt) {
            // Convert paid appointment format to match regular appointment format
            return {
              'id': appt['id'],
              'patientId': appt['patientId']?.toString() ?? '',
              'patientName': appt['patientName'] ?? 'Unknown Patient',
              'scheduledAt': appt['scheduledAt'] ?? '',
              'status': appt['status'],
              'notes': appt['notes'] ?? '',
              'isPaidAppointment': true, // Flag to identify paid appointments
              'amount': appt['amount'],
              'paymentMethod': appt['paymentMethod'],
            };
          }).toList();

      // For medical data entry, we only show finished paid appointments
      // Regular appointments are not relevant for medical data entry
      setState(() {
        _appointments = medicalDataAppointments;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load appointments: $e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF071952), Color(0xFF0B2447)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Header Section
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xffebf4f6).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: Color(0xffebf4f6),
                          size: 20,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Enter Medical Data',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xffebf4f6),
                        fontSize: 20,
                      ),
                    ),
                    const Spacer(),
                    Container(width: 48), // Placeholder for symmetry
                  ],
                ),

                const SizedBox(height: 30),

                _loading
                    ? Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              color: const Color(0xffebf4f6),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Loading finished appointments...',
                              style: TextStyle(color: const Color(0xffebf4f6)),
                            ),
                          ],
                        ),
                      ),
                    )
                    : _error != null
                    ? Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 64,
                              color: const Color(0xffebf4f6),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Error loading appointments',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xffebf4f6),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _error!,
                              style: TextStyle(
                                color: const Color(0xffebf4f6).withOpacity(0.8),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadAppointments,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xffebf4f6),
                                foregroundColor: const Color(0xFF071952),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    )
                    : _appointments.isEmpty
                    ? Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.medical_services_outlined,
                              size: 64,
                              color: const Color(0xffebf4f6).withOpacity(0.6),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No finished appointments found',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xffebf4f6),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Only finished paid appointments can be used for medical data entry',
                              style: TextStyle(
                                color: const Color(0xffebf4f6).withOpacity(0.8),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                    : Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: const Color(0xffebf4f6).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xffebf4f6).withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xffebf4f6),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.medical_services,
                                    color: Color(0xFF071952),
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Select Patient',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xffebf4f6),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Choose a finished appointment for medical data entry',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: const Color(
                                            0xffebf4f6,
                                          ).withOpacity(0.8),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xffebf4f6),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: Text(
                                    '${_appointments.length}',
                                    style: const TextStyle(
                                      color: Color(0xFF071952),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xffebf4f6,
                                ).withOpacity(0.95),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    spreadRadius: 1,
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: _appointments.length,
                                itemBuilder: (context, index) {
                                  final appointment = _appointments[index];
                                  return _buildPatientCard(appointment);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPatientCard(Map<String, dynamic> appointment) {
    final isPaidAppointment = appointment['isPaidAppointment'] == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => _showMedicalDataOptions(appointment),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color:
                          isPaidAppointment
                              ? Colors.green.withOpacity(0.1)
                              : const Color(0xFF071952).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isPaidAppointment ? Icons.payment : Icons.person,
                      color:
                          isPaidAppointment
                              ? Colors.green[700]
                              : const Color(0xFF071952),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                appointment['patientName'] ?? 'Unknown Patient',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: Color(0xFF071952),
                                ),
                              ),
                            ),
                            if (isPaidAppointment)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  'PAID',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(
                              appointment['status'],
                            ).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Status: ${appointment['status'] ?? 'Unknown'}',
                            style: TextStyle(
                              color: _getStatusColor(appointment['status']),
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: const Color(0xFF071952).withOpacity(0.6),
                    size: 18,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Appointment Details
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF071952).withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.schedule,
                          size: 16,
                          color: const Color(0xFF071952).withOpacity(0.7),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Appointment: ${appointment['scheduledAt'] ?? 'Not scheduled'}',
                            style: TextStyle(
                              color: const Color(0xFF071952).withOpacity(0.8),
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (isPaidAppointment && appointment['amount'] != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.attach_money,
                            size: 16,
                            color: Colors.green[700],
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Amount: \$${appointment['amount']} via ${appointment['paymentMethod'] ?? 'Unknown'}',
                              style: TextStyle(
                                color: Colors.green[700],
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (appointment['notes'] != null &&
                        appointment['notes'].isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.note,
                            size: 16,
                            color: const Color(0xFF071952).withOpacity(0.7),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Notes: ${appointment['notes']}',
                              style: TextStyle(
                                color: const Color(0xFF071952).withOpacity(0.8),
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toUpperCase()) {
      case 'ACCEPTED':
        return Colors.green;
      case 'REJECTED':
        return Colors.red;
      case 'CONFIRMED':
        return Colors.blue;
      case 'CANCELLED':
        return Colors.orange;
      case 'PENDING':
        return Colors.orange;
      case 'IN_PROGRESS':
        return Colors.blue;
      case 'FINISHED':
        return Colors.green;
      default:
        return Colors.orange;
    }
  }

  void _showMedicalDataOptions(Map<String, dynamic> appointment) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xffebf4f6),
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFF071952).withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),

              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF071952).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.medical_services,
                      color: Color(0xFF071952),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Medical Data Entry',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF071952),
                          ),
                        ),
                        Text(
                          'for ${appointment['patientName']}',
                          style: TextStyle(
                            fontSize: 16,
                            color: const Color(0xFF071952).withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              _buildMedicalDataButton('Symptoms', Icons.sick, appointment),
              _buildMedicalDataButton(
                'Diagnosis',
                Icons.medical_information,
                appointment,
              ),
              _buildMedicalDataButton(
                'Prescriptions',
                Icons.medication,
                appointment,
              ),
              _buildMedicalDataButton(
                'Enter Required Reports',
                Icons.photo_camera,
                appointment,
              ),

              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMedicalDataButton(
    String title,
    IconData icon,
    Map<String, dynamic> appointment,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: () {
            Navigator.pop(context); // Close bottom sheet
            _handleMedicalDataEntry(title, appointment);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF071952),
            foregroundColor: const Color(0xffebf4f6),
            elevation: 0,
            padding: const EdgeInsets.all(20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xffebf4f6).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: const Color(0xffebf4f6), size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xffebf4f6),
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: Color(0xffebf4f6),
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleMedicalDataEntry(
    String dataType,
    Map<String, dynamic> appointment,
  ) {
    // Handle specific medical data entry types
    if (dataType == 'Enter required reports') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MedicalReportsScreen(appointment: appointment),
        ),
      );
    } else {
      // For other types, show a message for now
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Opening $dataType entry for ${appointment['patientName']}',
          ),
          duration: Duration(seconds: 2),
        ),
      );
    }

    // TODO: Navigate to specific medical data entry screens for other types
    // Example:
    // if (dataType == 'Symptoms') {
    //   Navigator.push(context, MaterialPageRoute(
    //     builder: (context) => SymptomsEntryScreen(appointment: appointment),
    //   ));
    // } else if (dataType == 'Diagnosis') {
    //   Navigator.push(context, MaterialPageRoute(
    //     builder: (context) => DiagnosisEntryScreen(appointment: appointment),
    //   ));
    // }
    // ... and so on for other types
  }
}
