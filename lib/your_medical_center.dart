import 'package:flutter/material.dart';

class YourMedicalCenters extends StatelessWidget {
  const YourMedicalCenters({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffebf4f6),
      appBar: AppBar(
        backgroundColor: const Color(0xffebf4f6),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context); 
          },
        ),
        title: const Text(
          'Your Medical Centers',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.black),
            onPressed: () {
            },
          ),
        ],
      ),
      body: const Center(
        child: Text(
          'List of your medical centers will appear here.',
          style: TextStyle(color: Colors.black54),
        ),
      ),
    );
  }
}
