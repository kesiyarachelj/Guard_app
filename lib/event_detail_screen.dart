import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EventDetailScreen extends StatefulWidget {
  final String eventId;
  final dynamic eventData;

  const EventDetailScreen({
    super.key,
    required this.eventId,
    required this.eventData,
  });

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  bool isMarked = false;

  Future<void> markAttendance() async {
    final user = FirebaseAuth.instance.currentUser;

    // Check if already marked
    var existing = await FirebaseFirestore.instance
        .collection('attendance')
        .where('eventId', isEqualTo: widget.eventId)
        .where('guardId', isEqualTo: user!.uid)
        .get();

    if (existing.docs.isNotEmpty) {
      setState(() {
        isMarked = true;
      });
      return;
    }

    await FirebaseFirestore.instance.collection('attendance').add({
      'eventId': widget.eventId,
      'guardId': user.uid,
      'timestamp': FieldValue.serverTimestamp(),
    });

    setState(() {
      isMarked = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    var data = widget.eventData;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Event Details"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data['Title'],
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text("Location: ${data['location']}"),
            Text("Date: ${data['date']}"),
            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: isMarked ? null : markAttendance,
              child: Text(
                isMarked ? "Attendance Marked" : "Mark Attendance",
              ),
            ),
          ],
        ),
      ),
    );
  }
}