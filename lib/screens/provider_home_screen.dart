
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'provider_dashboard_screen.dart';
import 'provider_profile_setup_screen.dart';

class ProviderHomeScreen extends StatelessWidget {
  const ProviderHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please login again.'),
        ),
      );
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('providers')
          .doc(user.uid)
          .snapshots(),

      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Text('Unable to load provider profile.'),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // First-time provider: show profile setup.
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const ProviderProfileSetupScreen();
        }

        final profile = snapshot.data!.data() ?? {};
        final status = profile['approvalStatus'] ?? 'pending';

        // Both pending and approved providers can access dashboard.
        if (status == 'pending' || status == 'approved') {
          return const ProviderDashboardScreen();
        }

        // Rejected provider: allow profile correction.
        if (status == 'rejected') {
          return const ProviderProfileSetupScreen();
        }

        return const Scaffold(
          body: Center(
            child: Text('Unknown profile status. Contact support.'),
          ),
        );
      },
    );
  }
}
