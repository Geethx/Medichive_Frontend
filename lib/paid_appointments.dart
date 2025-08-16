import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'paid_appointment_service.dart';
import 'appointment_service.dart';
import 'providers/auth_provider.dart';

class PaidAppointments extends StatefulWidget {
  const PaidAppointments({Key? key}) : super(key: key);

  @override
  State<PaidAppointments> createState() => _PaidAppointmentsState();
}

class _PaidAppointmentsState extends State<PaidAppointments> {
  List<dynamic> _appointments = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchPaidAppointments();
  }

  Future<void> _fetchPaidAppointments() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final data = await PaidAppointmentService.getDoctorPaidAppointments();
      setState(() {
        _appointments = data;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _markAsFinished(String appointmentId) async {
    try {
      await PaidAppointmentService.markAsFinished(appointmentId);
      _fetchPaidAppointments(); // Refresh the list
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Appointment marked as finished')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }

  Future<void> _markAsInProgress(String appointmentId) async {
    try {
      await PaidAppointmentService.markAsInProgress(appointmentId);
      _fetchPaidAppointments(); // Refresh the list
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Appointment marked as in progress')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }

  Future<void> _cancelAppointment(String appointmentId) async {
    try {
      await PaidAppointmentService.cancelAppointment(appointmentId);
      _fetchPaidAppointments(); // Refresh the list
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Appointment cancelled')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }

  Future<void> _viewPatientDetails(String patientId, String patientName) async {
    try {
      final patientDetails = await AppointmentService.getPatientDetails(
        patientId,
      );
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Patient Details - $patientName'),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Name: ${patientDetails['name'] ?? 'N/A'}'),
                  const SizedBox(height: 8),
                  Text('Email: ${patientDetails['email'] ?? 'N/A'}'),
                  const SizedBox(height: 8),
                  Text('Phone: ${patientDetails['phone'] ?? 'N/A'}'),
                  const SizedBox(height: 8),
                  Text('Age: ${patientDetails['age'] ?? 'N/A'}'),
                  const SizedBox(height: 8),
                  Text('Gender: ${patientDetails['gender'] ?? 'N/A'}'),
                  const SizedBox(height: 8),
                  Text('Address: ${patientDetails['address'] ?? 'N/A'}'),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          );
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading patient details: ${e.toString()}'),
        ),
      );
    }
  }

  void _showQRCode(String? qrCode, String patientName) {
    if (qrCode == null || qrCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('QR code not available for this appointment'),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('QR Code for $patientName'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Image.memory(
                    Uri.parse(qrCode).data!.contentAsBytes(),
                    width: 200,
                    height: 200,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Show this QR code to complete the appointment process',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'finished':
        return Colors.green;
      case 'in_progress':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatStatus(String status) {
    switch (status.toLowerCase()) {
      case 'in_progress':
        return 'In Progress';
      case 'finished':
        return 'Finished';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paid Appointments'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchPaidAppointments,
          ),
        ],
      ),
      body: Column(
        children: [
          // Current Doctor Info Header
          Consumer<AuthProvider>(
            builder: (context, authProvider, child) {
              final doctor = authProvider.doctor;
              if (doctor != null) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.person, color: Colors.blue.shade700),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Dr. ${doctor.name}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.shade700,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              'Viewing your appointments only',
                              style: TextStyle(
                                color: Colors.blue.shade600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          // Appointments List
          Expanded(
            child:
                _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                    ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error, size: 64, color: Colors.red[300]),
                          const SizedBox(height: 16),
                          Text(
                            'Error loading appointments',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _fetchPaidAppointments,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    )
                    : _appointments.isEmpty
                    ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 64,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'No paid appointments found for your account',
                            style: TextStyle(fontSize: 18, color: Colors.grey),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Paid appointments will appear here when patients book with you',
                            style: TextStyle(fontSize: 14, color: Colors.grey),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                    : RefreshIndicator(
                      onRefresh: _fetchPaidAppointments,
                      child: ListView.builder(
                        itemCount: _appointments.length,
                        itemBuilder: (context, index) {
                          final appt = _appointments[index];
                          final patientName =
                              appt['patientName'] ?? 'Unknown Patient';
                          final status = appt['status'] ?? 'unknown';
                          final amount = appt['amount']?.toString() ?? '0.00';
                          final appointmentDate = appt['appointmentDate'] ?? '';
                          final appointmentTime = appt['appointmentTime'] ?? '';
                          final scheduledAt = appt['scheduledAt'] ?? '';
                          final reason =
                              appt['reason'] ??
                              appt['notes'] ??
                              'No reason provided';
                          final paymentMethod =
                              appt['paymentMethod'] ?? 'Unknown';
                          final qrCode = appt['qrCode'];

                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          patientName,
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _getStatusColor(status),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Text(
                                          _formatStatus(status),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_today,
                                        size: 16,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        scheduledAt.isNotEmpty
                                            ? scheduledAt
                                            : '$appointmentDate at $appointmentTime',
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.attach_money,
                                        size: 16,
                                        color: Colors.green,
                                      ),
                                      const SizedBox(width: 8),
                                      Text('\$${amount} via ${paymentMethod}'),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.note,
                                        size: 16,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(child: Text(reason)),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  // Action buttons arranged in rows to prevent overflow
                                  Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: [
                                          // View Patient Details Button
                                          Expanded(
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 4,
                                                  ),
                                              child: ElevatedButton.icon(
                                                onPressed:
                                                    () => _viewPatientDetails(
                                                      appt['patientId']
                                                              ?.toString() ??
                                                          '',
                                                      patientName,
                                                    ),
                                                icon: const Icon(
                                                  Icons.person,
                                                  size: 16,
                                                ),
                                                label: const Text('Details'),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: Colors.blue,
                                                  foregroundColor: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ),
                                          // Finish/QR Code Button
                                          if (status.toLowerCase() !=
                                                  'finished' &&
                                              status.toLowerCase() !=
                                                  'cancelled')
                                            Expanded(
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 4,
                                                    ),
                                                child: ElevatedButton.icon(
                                                  onPressed:
                                                      () => _markAsFinished(
                                                        appt['id']
                                                                ?.toString() ??
                                                            '',
                                                      ),
                                                  icon: const Icon(
                                                    Icons.check,
                                                    size: 16,
                                                  ),
                                                  label: const Text('Finish'),
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                        backgroundColor:
                                                            Colors.green,
                                                        foregroundColor:
                                                            Colors.white,
                                                      ),
                                                ),
                                              ),
                                            ),
                                          if (status.toLowerCase() ==
                                              'finished')
                                            Expanded(
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 4,
                                                    ),
                                                child: ElevatedButton.icon(
                                                  onPressed:
                                                      () => _showQRCode(
                                                        qrCode,
                                                        patientName,
                                                      ),
                                                  icon: const Icon(
                                                    Icons.qr_code,
                                                    size: 16,
                                                  ),
                                                  label: const Text('QR Code'),
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                        backgroundColor:
                                                            Colors.purple,
                                                        foregroundColor:
                                                            Colors.white,
                                                      ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      if (status.toLowerCase() == 'finished')
                                        const SizedBox(height: 8),
                                      if (status.toLowerCase() == 'finished')
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: [
                                            Expanded(
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 4,
                                                    ),
                                                child: ElevatedButton.icon(
                                                  onPressed:
                                                      () => _markAsInProgress(
                                                        appt['id']
                                                                ?.toString() ??
                                                            '',
                                                      ),
                                                  icon: const Icon(
                                                    Icons.refresh,
                                                    size: 16,
                                                  ),
                                                  label: const Text('Reopen'),
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                        backgroundColor:
                                                            Colors.orange,
                                                        foregroundColor:
                                                            Colors.white,
                                                      ),
                                                ),
                                              ),
                                            ),
                                            if (status.toLowerCase() !=
                                                'cancelled')
                                              Expanded(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 4,
                                                      ),
                                                  child: ElevatedButton.icon(
                                                    onPressed:
                                                        () => _cancelAppointment(
                                                          appt['id']
                                                                  ?.toString() ??
                                                              '',
                                                        ),
                                                    icon: const Icon(
                                                      Icons.cancel,
                                                      size: 16,
                                                    ),
                                                    label: const Text('Cancel'),
                                                    style:
                                                        ElevatedButton.styleFrom(
                                                          backgroundColor:
                                                              Colors.red,
                                                          foregroundColor:
                                                              Colors.white,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      if (status.toLowerCase() != 'finished' &&
                                          status.toLowerCase() != 'cancelled')
                                        const SizedBox(height: 8),
                                      if (status.toLowerCase() != 'finished' &&
                                          status.toLowerCase() != 'cancelled')
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            if (status.toLowerCase() !=
                                                'cancelled')
                                              Expanded(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 4,
                                                      ),
                                                  child: ElevatedButton.icon(
                                                    onPressed:
                                                        () => _cancelAppointment(
                                                          appt['id']
                                                                  ?.toString() ??
                                                              '',
                                                        ),
                                                    icon: const Icon(
                                                      Icons.cancel,
                                                      size: 16,
                                                    ),
                                                    label: const Text('Cancel'),
                                                    style:
                                                        ElevatedButton.styleFrom(
                                                          backgroundColor:
                                                              Colors.red,
                                                          foregroundColor:
                                                              Colors.white,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
          ),
        ],
      ),
    );
  }
}
