import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

class GuardHomeScreen extends StatefulWidget {
  const GuardHomeScreen({Key? key}) : super(key: key);

  @override
  State<GuardHomeScreen> createState() => _GuardHomeScreenState();
}

class _GuardHomeScreenState extends State<GuardHomeScreen> {
  bool isOnline = false;
  Timer? locationTimer;

  @override
  void initState() {
    super.initState();
    listenForRideRequests();
  }

  // =========================
  // LOCATION UPDATE
  // =========================
  void startLocationUpdates() async {
    locationTimer?.cancel();
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    locationTimer =
        Timer.periodic(const Duration(seconds: 5), (Timer timer) async {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
    print("LAT: ${position.latitude}");
    print("LNG: ${position.longitude}");      
         
        

      await FirebaseFirestore.instance
          .collection("guards")
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .set({
        "lat": position.latitude,
        "lng": position.longitude,
        "isOnline": true,
      }, SetOptions(merge: true));
    });
  }

  void stopLocationUpdates() {
    locationTimer?.cancel();
  }

  // =========================
  // LISTEN FOR RIDES
  // =========================
  void listenForRideRequests() {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    FirebaseFirestore.instance
        .collection("rides")
        .where("guardId", isEqualTo: uid)
        .where("status", isEqualTo: "pending")
        .snapshots()
        .listen((snapshot) {
      if (snapshot.docs.isNotEmpty && isOnline) {
        String rideId = snapshot.docs.first.id;
        showRideDialog(rideId);
      }
    });
  }

  // =========================
  // RIDE DIALOG
  // =========================
  void showRideDialog(String rideId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("New Ride Request"),
        content: const Text("You have a new booking"),
        actions: [
          TextButton(
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection("rides")
                  .doc(rideId)
                  .update({"status": "accepted"});

              startLocationUpdates();
              Navigator.pop(context);
            },
            child: const Text("Accept"),
          ),
          TextButton(
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection("rides")
                  .doc(rideId)
                  .update({"status": "rejected"});

              Navigator.pop(context);
            },
            child: const Text("Reject"),
          ),
        ],
      ),
    );
  }

  // =========================
  // FINISH RIDE
  // =========================
  Future<void> finishRide() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final rideSnapshot = await FirebaseFirestore.instance
        .collection("rides")
        .where("guardId", isEqualTo: uid)
        .where("status", isEqualTo: "accepted")
        .get();

    if (rideSnapshot.docs.isNotEmpty) {
      String rideId = rideSnapshot.docs.first.id;

      await FirebaseFirestore.instance
          .collection("rides")
          .doc(rideId)
          .update({"status": "completed"});

      stopLocationUpdates();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Ride Completed")),
      );
    }
  }

  // =========================
  // UI
  // =========================
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Guard Dashboard"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Logged in as: ${user?.phoneNumber}",
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Go Online",
                  style: TextStyle(fontSize: 18),
                ),
                Switch(
                  value: isOnline,
                  onChanged: (value) async {
                    setState(() {
                      isOnline = value;
                    });

                    final uid =
                        FirebaseAuth.instance.currentUser!.uid;

                    await FirebaseFirestore.instance
                        .collection("guards")
                        .doc(uid)
                        .set({"isOnline": value},
                            SetOptions(merge: true));

                    if (value) {
                      startLocationUpdates();
                    } else {
                      stopLocationUpdates();
                    }
                  },
                ),
              ],
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: finishRide,
              child: const Text("Finish Ride"),
            ),
          ],
        ),
      ),
    );
  }
}