import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'guard_home_screen.dart';

class PhoneLoginScreen extends StatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  State<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends State<PhoneLoginScreen> {
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  String verificationId = "";
  bool isLoading = false;

  // ================= SEND OTP =================
  Future<void> sendOTP() async {
    setState(() {
      isLoading = true;
    });

    await _auth.verifyPhoneNumber(
      phoneNumber: phoneController.text.trim(),
      verificationCompleted: (PhoneAuthCredential credential) async {
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: (FirebaseAuthException e) {
        setState(() {
          isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? "Verification failed")),
        );
      },
      codeSent: (String verId, int? resendToken) {
        verificationId = verId;
        setState(() {
          isLoading = false;
        });
        showOtpDialog();
      },
      codeAutoRetrievalTimeout: (String verId) {
        verificationId = verId;
      },
    );
  }

  // ================= VERIFY OTP =================
  Future<void> verifyOTP() async {
  setState(() {
    isLoading = true;
  });

  PhoneAuthCredential credential = PhoneAuthProvider.credential(
    verificationId: verificationId,
    smsCode: otpController.text.trim(),
  );

  UserCredential userCredential =
      await _auth.signInWithCredential(credential);

  final user = userCredential.user;

  if (user != null) {
    final guardDoc = FirebaseFirestore.instance
        .collection('guards')
        .doc(user.uid);

    final snapshot = await guardDoc.get();

    // If guard document does NOT exist → create it
    if (!snapshot.exists) {
      await guardDoc.set({
        'name': 'New Guard',
        'phone': user.phoneNumber,
        'role': 'guard',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  setState(() {
    isLoading = false;
  });

  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => const GuardHomeScreen()),
  );
}
  // ================= OTP DIALOG =================
  void showOtpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Enter OTP"),
        content: TextField(
          controller: otpController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            hintText: "Enter 6-digit OTP",
          ),
        ),
        actions: [
          TextButton(
            onPressed: verifyOTP,
            child: const Text("Verify"),
          )
        ],
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Phone Login"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: "Enter Phone Number",
                hintText: "+91XXXXXXXXXX",
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: sendOTP,
              child: const Text("Send OTP"),
            ),
            const SizedBox(height: 20),
            if (isLoading)
              const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}