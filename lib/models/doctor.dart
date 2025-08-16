// lib/models/doctor.dart
class Doctor {
  final String id;
  final String email;
  final String name;
  final List<String>? availableTimeSlots;

  Doctor({
    required this.id,
    required this.email,
    required this.name,
    this.availableTimeSlots,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    List<String>? timeSlots;
    final dynamic timeSlotsJson = json['availableTimeSlots'];
    if (timeSlotsJson is List) {
      timeSlots = List<String>.from(timeSlotsJson);
    } else if (timeSlotsJson is String) {
      timeSlots = [timeSlotsJson];
    }
    return Doctor(
      id: json['id']?.toString() ?? '',
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      availableTimeSlots: timeSlots,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'availableTimeSlots': availableTimeSlots,
    };
  }
}