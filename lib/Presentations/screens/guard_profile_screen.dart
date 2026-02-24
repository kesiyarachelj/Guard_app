import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/guard_bloc.dart';
import '../../bloc/guard_event.dart';
import '../../bloc/guard_state.dart';
import 'package:firebase_auth/firebase_auth.dart';

class GuardHomeScreen extends StatefulWidget {
  const GuardHomeScreen({super.key});

  @override
  State<GuardHomeScreen> createState() => _GuardHomeScreenState();
}

class _GuardHomeScreenState extends State<GuardHomeScreen> {
  bool isOnline = false;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("Guard Home")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: BlocConsumer<GuardBloc, GuardState>(
          listener: (context, state) {
            if (state is GuardError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
          },
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Welcome ${user?.phoneNumber}",
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 30),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Go Online",
                        style: TextStyle(fontSize: 18)),
                    Switch(
                      value: isOnline,
                      onChanged: (value) {
                        setState(() {
                          isOnline = value;
                        });

                        context.read<GuardBloc>().add(
                              ToggleOnline(value),
                            );
                      },
                    ),
                  ],
                ),

                if (state is GuardLoading)
                  const Center(child: CircularProgressIndicator()),
              ],
            );
          },
        ),
      ),
    );
  }
}