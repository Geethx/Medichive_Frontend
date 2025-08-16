import 'package:flutter/material.dart';
import 'patient_service.dart';
import 'providers/auth_provider.dart';
import 'package:provider/provider.dart';

class PatientManagementScreen extends StatefulWidget {
  const PatientManagementScreen({Key? key}) : super(key: key);

  @override
  _PatientManagementScreenState createState() =>
      _PatientManagementScreenState();
}

class _PatientManagementScreenState extends State<PatientManagementScreen> {
  List<dynamic> patients = [];
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadPatients();
  }

  Future<void> _loadPatients() async {
    try {
      setState(() {
        isLoading = true;
        error = null;
      });

      // Use getMyPatients instead of getAllPatients to show only patients
      // who have appointments with the logged-in doctor
      final fetchedPatients = await PatientService.getMyPatients();

      setState(() {
        patients = fetchedPatients;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> _refreshPatients() async {
    await _loadPatients();
  }

  void _showPatientDetails(Map<String, dynamic> patient) {
    print('=== Patient Details Dialog ===');
    print('Patient data: $patient');
    print('Available keys: ${patient.keys.toList()}');
    print('==============================');

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.indigo[900],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.person, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Patient Details',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          content: Container(
            width: double.maxFinite,
            constraints: BoxConstraints(maxHeight: 400),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildDetailRow('ID', patient['id']?.toString() ?? 'N/A'),
                  _buildDetailRow('Name', patient['name'] ?? 'N/A'),
                  _buildDetailRow('Email', patient['email'] ?? 'Not available'),
                  _buildDetailRow(
                    'Contact Number',
                    patient['contactNumber'] ?? 'Not available',
                  ),
                  _buildDetailRow(
                    'Address',
                    patient['address'] ?? 'Not available',
                  ),
                  _buildDetailRow(
                    'Date of Birth',
                    _formatDate(patient['dateOfBirth']),
                  ),
                  _buildDetailRow(
                    'Gender',
                    patient['gender'] ?? 'Not specified',
                  ),
                  if (patient['createdAt'] != null)
                    _buildDetailRow(
                      'Created At',
                      _formatDate(patient['createdAt']),
                    ),
                  if (patient['updatedAt'] != null)
                    _buildDetailRow(
                      'Updated At',
                      _formatDate(patient['updatedAt']),
                    ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Colors.blue[600],
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'This patient has appointments with you',
                            style: TextStyle(
                              color: Colors.blue[700],
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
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
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                foregroundColor: Colors.indigo[900],
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String? value) {
    final displayValue =
        value?.isEmpty == true ? 'Not available' : (value ?? 'Not available');
    final isAvailable =
        value != null &&
        value.isNotEmpty &&
        value != 'N/A' &&
        value != 'Not available';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isAvailable ? Colors.grey[50] : Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isAvailable ? Colors.grey[200]! : Colors.grey[300]!,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isAvailable ? Colors.black87 : Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              displayValue,
              style: TextStyle(
                color: isAvailable ? Colors.black87 : Colors.grey[500],
                fontStyle: isAvailable ? FontStyle.normal : FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    try {
      if (date is String) {
        final parsedDate = DateTime.parse(date);
        return '${parsedDate.year}-${parsedDate.month.toString().padLeft(2, '0')}-${parsedDate.day.toString().padLeft(2, '0')}';
      }
      return date.toString();
    } catch (e) {
      return date.toString();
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
            padding: const EdgeInsets.all(24.0),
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
                      'Patient Management',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xffebf4f6),
                        fontSize: 20,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xffebf4f6).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        onPressed: _refreshPatients,
                        icon: const Icon(
                          Icons.refresh,
                          color: Color(0xffebf4f6),
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // Header Info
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
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: const Color(0xffebf4f6),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Icon(
                          Icons.people,
                          color: Color(0xFF071952),
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Consumer<AuthProvider>(
                              builder: (context, authProvider, child) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Dr. ${authProvider.doctor?.name ?? 'Unknown'}\'s Patients',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xffebf4f6),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Patients who have appointments with you',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: const Color(
                                          0xffebf4f6,
                                        ).withOpacity(0.8),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      if (!isLoading)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xffebf4f6),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Total: ${patients.length}',
                            style: const TextStyle(
                              color: Color(0xFF071952),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Content
                Expanded(child: _buildContent()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: const Color(0xffebf4f6)),
            const SizedBox(height: 16),
            Text(
              'Loading patients...',
              style: TextStyle(color: const Color(0xffebf4f6)),
            ),
          ],
        ),
      );
    }

    if (error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: const Color(0xffebf4f6)),
            SizedBox(height: 16),
            Text(
              'Error loading patients',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xffebf4f6),
              ),
            ),
            SizedBox(height: 8),
            Text(
              error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: const Color(0xffebf4f6).withOpacity(0.8)),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _refreshPatients,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xffebf4f6),
                foregroundColor: const Color(0xFF071952),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    if (patients.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline,
              size: 64,
              color: const Color(0xffebf4f6).withOpacity(0.6),
            ),
            SizedBox(height: 16),
            Text(
              'No patients found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xffebf4f6),
              ),
            ),
            SizedBox(height: 8),
            Text(
              'There are no patients in the system yet.',
              style: TextStyle(color: const Color(0xffebf4f6).withOpacity(0.8)),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xffebf4f6).withOpacity(0.95),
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
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF071952),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.people, color: const Color(0xffebf4f6), size: 20),
                const SizedBox(width: 12),
                Text(
                  'Patient List',
                  style: TextStyle(
                    color: const Color(0xffebf4f6),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  '${patients.length} patients',
                  style: TextStyle(
                    color: const Color(0xffebf4f6).withOpacity(0.8),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          // Patient List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: patients.length,
              itemBuilder: (context, index) {
                final patient = patients[index];
                return _buildPatientCard(patient, index);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientCard(Map<String, dynamic> patient, int index) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFF071952).withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: () {
            print('Patient tapped: ${patient['name']}');
            _showPatientDetails(patient);
          },
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF071952).withOpacity(0.1),
              child: Text(
                (patient['name'] ?? 'U')[0].toUpperCase(),
                style: const TextStyle(
                  color: Color(0xFF071952),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              patient['name'] ?? 'Unknown Patient',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: Color(0xFF071952),
              ),
            ),
            subtitle: Text(
              patient['email'] ?? 'No email',
              style: TextStyle(
                color: const Color(0xFF071952).withOpacity(0.6),
                fontSize: 14,
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF071952).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    patient['gender'] ?? 'N/A',
                    style: const TextStyle(
                      color: Color(0xFF071952),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: const Color(0xFF071952).withOpacity(0.6),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
