import 'package:flutter/material.dart';
import 'package:sign_in/appointments.dart';
import 'paid_appointments.dart';

class AppointmentsCategories extends StatelessWidget {
  const AppointmentsCategories({Key? key}) : super(key: key);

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
                      'Appointments',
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
                        onPressed: () {},
                        icon: const Icon(
                          Icons.more_vert,
                          color: Color(0xffebf4f6),
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 60),

                // Title
                Text(
                  "Appointment Categories",
                  style: TextStyle(
                    color: const Color(0xffebf4f6),
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 40),

                Text(
                  "Select appointment type to view",
                  style: TextStyle(
                    color: const Color(0xffebf4f6).withOpacity(0.8),
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 80),

                // Category Buttons
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildCategoryButton(
                        context,
                        'All Appointments',
                        Icons.calendar_today,
                        'View all scheduled appointments',
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const Appointments(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 30),
                      _buildCategoryButton(
                        context,
                        'Paid Appointments',
                        Icons.payment,
                        'View confirmed paid appointments',
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PaidAppointments(),
                            ),
                          );
                        },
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

  Widget _buildCategoryButton(
    BuildContext context,
    String title,
    IconData icon,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xffebf4f6),
          foregroundColor: const Color(0xFF071952),
          elevation: 0,
          padding: const EdgeInsets.all(24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF071952).withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: const Color(0xFF071952), size: 32),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF071952),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: const Color(0xFF071952).withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: Color(0xFF071952),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
