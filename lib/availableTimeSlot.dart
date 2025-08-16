import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'doctor_time_slots_service.dart';
import 'services/auth_service.dart';

class AvailableTimeSlot extends StatefulWidget {
  const AvailableTimeSlot({Key? key}) : super(key: key);

  @override
  State<AvailableTimeSlot> createState() => _AvailableTimeSlotState();
}

class _AvailableTimeSlotState extends State<AvailableTimeSlot> {
  List<String> _timeSlots = [];
  bool _loading = true;
  String? _error;
  String? _doctorName;
  TextEditingController _slotController = TextEditingController();
  bool _updating = false;

  @override
  void initState() {
    super.initState();
    _loadTimeSlots();
  }

  @override
  void dispose() {
    _slotController.dispose();
    super.dispose();
  }

  void _loadTimeSlots() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final currentDoctor = authProvider.doctor;

      if (currentDoctor == null) {
        setState(() {
          _error = 'Doctor information not available. Please login again.';
          _loading = false;
        });
        return;
      }

      try {
        // Use the direct doctor endpoint instead of the authenticated one
        final response = await DoctorTimeSlotsService.getDoctorTimeSlots(
          currentDoctor.id,
        );

        final List<String> slots = List<String>.from(
          response['availableTimeSlots'] ?? [],
        );

        setState(() {
          _timeSlots = slots;
          _doctorName = response['doctorName'] ?? currentDoctor.name;
          _loading = false;
        });
      } on Exception catch (e) {
        String errorMsg = e.toString();
        if (errorMsg.contains('404')) {
          setState(() {
            _timeSlots = [];
            _loading = false;
            _error = null;
          });
        } else if (errorMsg.contains('500')) {
          setState(() {
            _error = 'Server error: Please contact support or try again later.';
            _loading = false;
          });
        } else {
          setState(() {
            _error = errorMsg.replaceAll('Exception: ', '');
            _loading = false;
          });
        }
      }
    } catch (e) {
      setState(() {
        _error = e.toString().replaceAll('Exception: ', '');
        _loading = false;
      });
    }
  }

  void _addTimeSlot() async {
    final newSlot = _slotController.text.trim();
    if (newSlot.isEmpty || _timeSlots.contains(newSlot)) return;

    setState(() {
      _updating = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final currentDoctor = authProvider.doctor;

      if (currentDoctor == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Doctor information not available')),
        );
        return;
      }

      final updatedSlots = List<String>.from(_timeSlots)..add(newSlot);

      // Use the direct doctor endpoint for updates
      await DoctorTimeSlotsService.updateDoctorTimeSlots(
        currentDoctor.id,
        updatedSlots,
      );

      setState(() {
        _timeSlots = updatedSlots;
        _slotController.clear();
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Time slot added successfully!')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to add time slot: $e')));
    } finally {
      setState(() {
        _updating = false;
      });
    }
  }

  void _removeTimeSlot(String slot) async {
    setState(() {
      _updating = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final currentDoctor = authProvider.doctor;

      if (currentDoctor == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Doctor information not available')),
        );
        return;
      }

      final updatedSlots = List<String>.from(_timeSlots)..remove(slot);

      // Use the direct doctor endpoint for updates
      await DoctorTimeSlotsService.updateDoctorTimeSlots(
        currentDoctor.id,
        updatedSlots,
      );

      setState(() {
        _timeSlots = updatedSlots;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Time slot removed successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to remove time slot: $e')));
    } finally {
      setState(() {
        _updating = false;
      });
    }
  }

  Future<void> _refreshTimeSlots() async {
    _loadTimeSlots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffebf4f6),
      appBar: AppBar(
        title: Text(
          _doctorName != null
              ? 'Dr. $_doctorName - My Time Slots'
              : 'My Available Time Slots',
        ),
        backgroundColor: Colors.indigo[900],
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshTimeSlots,
          ),
        ],
      ),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Error loading time slots',
                      style: TextStyle(fontSize: 18, color: Colors.red[700]),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _refreshTimeSlots,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
              : Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _doctorName != null
                                  ? 'Dr. $_doctorName'
                                  : 'Doctor Information',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Total Time Slots: ${_timeSlots.length}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Available Time Slots:',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _timeSlots.length,
                        itemBuilder: (context, index) {
                          final timeSlot = _timeSlots[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              leading: const Icon(
                                Icons.access_time,
                                color: Colors.indigo,
                              ),
                              title: Text(
                                timeSlot,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              subtitle: const Text(
                                'Available for appointments',
                              ),
                              trailing: IconButton(
                                icon: Icon(Icons.delete, color: Colors.red),
                                onPressed:
                                    _updating
                                        ? null
                                        : () => _removeTimeSlot(timeSlot),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _slotController,
                            decoration: InputDecoration(
                              labelText: 'Add new time slot',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _updating ? null : _addTimeSlot,
                          child:
                              _updating
                                  ? SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                  : Text('Add'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
    );
  }
}

Future<String?> getToken() async {
  final authService = AuthService();
  return await authService.getToken();
}
