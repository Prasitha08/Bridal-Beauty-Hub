
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/auth_service.dart';
import 'login_screen.dart';
import 'provider_profile_screen.dart';
import 'provider_notifications_screen.dart';
import 'customer_orders_screen.dart';

class ProviderDashboardScreen extends StatefulWidget {
  const ProviderDashboardScreen({super.key});

  @override
  State<ProviderDashboardScreen> createState() =>
      _ProviderDashboardScreenState();
}

class _ProviderDashboardScreenState
    extends State<ProviderDashboardScreen> {
  final Color cream = const Color(0xFFFFFBF8);
  final Color blush = const Color(0xFFF6E9E5);
  final Color gold = const Color(0xFFB88767);
  final Color brown = const Color(0xFF493331);

  String get uid => FirebaseAuth.instance.currentUser!.uid;

  Future<void> logout() async {
    await AuthService().logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  void openScreen(Widget screen) {
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  void openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ProviderNotificationsScreen(),
      ),
    );
  }

  Widget drawerItem(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: gold),
      title: Text(
        title,
        style: TextStyle(
          color: brown,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: onTap,
    );
  }

  Widget buildProviderDrawer(String name) {
    return Drawer(
      backgroundColor: cream,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 55, 20, 25),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [brown, const Color(0xFF76514A)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  radius: 29,
                  backgroundColor: Color(0xFFE8C9C1),
                  child: Icon(
                    Icons.storefront,
                    color: Color(0xFF493331),
                    size: 30,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'BRIDAL BEAUTY HUB',
                  style: TextStyle(
                    color: Color(0xFFE8C9C1),
                    fontSize: 11,
                    letterSpacing: 1.3,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Provider Account',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          drawerItem(
            context,
            Icons.dashboard_outlined,
            'Dashboard',
            () => Navigator.pop(context),
          ),
          drawerItem(
            context,
            Icons.person_outline,
            'Provider Profile',
            () => openScreen(const ProviderProfileScreen()),
          ),
          drawerItem(
            context,
            Icons.shopping_bag_outlined,
            'Customer Orders',
            () => openScreen(const CustomerOrdersScreen()),
          ),
          drawerItem(
            context,
            Icons.notifications_none,
            'Notifications',
            () => openScreen(const ProviderNotificationsScreen()),
          ),
          const Spacer(),
          const Divider(),
          drawerItem(
            context,
            Icons.logout,
            'Logout',
            () {
              Navigator.pop(context);
              logout();
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget statCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: blush),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: gold, size: 25),
          const SizedBox(height: 13),
          Text(
            value,
            style: TextStyle(
              color: brown,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget notificationButton(
    Stream<QuerySnapshot> notificationStream,
  ) {
    return StreamBuilder<QuerySnapshot>(
      stream: notificationStream,
      builder: (context, snapshot) {
        final count = snapshot.data?.docs.length ?? 0;

        return IconButton(
          tooltip: 'Notifications',
          onPressed: openNotifications,
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                Icons.notifications_none_rounded,
                color: brown,
                size: 28,
              ),
              if (count > 0)
                Positioned(
                  right: -7,
                  top: -7,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 19,
                      minHeight: 19,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: cream,
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        count > 99 ? '99+' : '$count',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final providerStream = FirebaseFirestore.instance
        .collection('providers')
        .doc(uid)
        .snapshots();

    final bookingStream = FirebaseFirestore.instance
        .collection('bookings')
        .where('providerId', isEqualTo: uid)
        .snapshots();

    // Only unread provider notifications
    final notificationStream = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('notifications')
        .where('isRead', isEqualTo: false)
        .snapshots();

    return Scaffold(
      backgroundColor: cream,
      drawer: StreamBuilder<DocumentSnapshot>(
        stream: providerStream,
        builder: (context, snapshot) {
          final profile =
              snapshot.data?.data() as Map<String, dynamic>? ?? {};

          final name = profile['businessName'] ??
              profile['name'] ??
              'Beauty Professional';

          return buildProviderDrawer(name.toString());
        },
      ),
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot>(
          stream: providerStream,
          builder: (context, profileSnapshot) {
            final profile =
                profileSnapshot.data?.data() as Map<String, dynamic>? ??
                    {};

            final name = profile['businessName'] ??
                profile['name'] ??
                'Beauty Professional';

            final photoUrl = profile['photoUrl'] ?? '';

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // HEADER
                  Row(
                    children: [
                      Builder(
                        builder: (context) => IconButton(
                          icon: Icon(
                            Icons.menu_rounded,
                            color: brown,
                            size: 28,
                          ),
                          onPressed: () {
                            Scaffold.of(context).openDrawer();
                          },
                        ),
                      ),
                      CircleAvatar(
                        radius: 23,
                        backgroundColor: blush,
                        backgroundImage:
                            photoUrl.toString().isNotEmpty
                                ? NetworkImage(photoUrl.toString())
                                : null,
                        child: photoUrl.toString().isEmpty
                            ? Icon(Icons.storefront, color: gold)
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'BRIDAL BEAUTY HUB',
                              style: TextStyle(
                                color: gold,
                                fontSize: 10,
                                letterSpacing: 1.1,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              name.toString(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                color: brown,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // REAL-TIME NOTIFICATION BELL
                      notificationButton(notificationStream),
                    ],
                  ),

                  const SizedBox(height: 25),

                  Text(
                    'Welcome back!',
                    style: TextStyle(
                      color: brown,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Here is your business overview.',
                    style: TextStyle(color: Colors.grey),
                  ),

                  const SizedBox(height: 22),

                  // PROFILE CARD
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const ProviderProfileScreen(),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            brown,
                            const Color(0xFF76514A),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Your Professional Profile',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 7),
                                Text(
                                  'Manage your details and services.',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'VIEW PROFILE  →',
                                  style: TextStyle(
                                    color: Color(0xFFE8C9C1),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.storefront,
                            color: Color(0xFFE8C9C1),
                            size: 55,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'Business Overview',
                    style: TextStyle(
                      fontSize: 19,
                      color: brown,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 13),

                  // BOOKING STATISTICS
                  StreamBuilder<QuerySnapshot>(
                    stream: bookingStream,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Text(
                          'Unable to load bookings. Check Firestore rules.',
                        );
                      }

                      if (!snapshot.hasData) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }

                      final docs = snapshot.data!.docs;

                      final pending = docs.where((doc) {
                        final data =
                            doc.data() as Map<String, dynamic>;
                        return data['status'] == 'pending';
                      }).length;

                      final completed = docs.where((doc) {
                        final data =
                            doc.data() as Map<String, dynamic>;
                        return data['status'] == 'completed';
                      }).length;

                      double earnings = 0;

                      for (final doc in docs) {
                        final data =
                            doc.data() as Map<String, dynamic>;

                        if (data['status'] == 'completed') {
                          earnings +=
                              (data['amount'] as num?)?.toDouble() ?? 0;
                        }
                      }

                      return Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: statCard(
                                  'Total Bookings',
                                  '${docs.length}',
                                  Icons.calendar_month,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: statCard(
                                  'Pending Requests',
                                  '$pending',
                                  Icons.pending_actions,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: statCard(
                                  'Completed',
                                  '$completed',
                                  Icons.task_alt,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: statCard(
                                  'Completed Earnings',
                                  '₹${earnings.toStringAsFixed(0)}',
                                  Icons.currency_rupee,
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 25),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Booking Requests',
                        style: TextStyle(
                          color: brown,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const CustomerOrdersScreen(),
                            ),
                          );
                        },
                        child: Text(
                          'View All',
                          style: TextStyle(color: gold),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // RECENT BOOKINGS
                  StreamBuilder<QuerySnapshot>(
                    stream: bookingStream,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Text(
                          'Unable to load bookings.',
                        );
                      }

                      if (!snapshot.hasData) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }

                      final docs = snapshot.data!.docs.toList();

                      docs.sort((a, b) {
                        final aData =
                            a.data() as Map<String, dynamic>;
                        final bData =
                            b.data() as Map<String, dynamic>;

                        final aDate =
                            aData['createdAt'] as Timestamp?;
                        final bDate =
                            bData['createdAt'] as Timestamp?;

                        return (bDate?.millisecondsSinceEpoch ?? 0)
                            .compareTo(
                          aDate?.millisecondsSinceEpoch ?? 0,
                        );
                      });

                      if (docs.isEmpty) {
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: blush,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Column(
                            children: [
                              Icon(
                                Icons.event_available,
                                size: 35,
                                color: Color(0xFFB88767),
                              ),
                              SizedBox(height: 9),
                              Text(
                                'No bookings yet',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'New bride requests will appear here.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        );
                      }

                      return Column(
                        children: docs.take(5).map((doc) {
                          final data =
                              doc.data() as Map<String, dynamic>;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: blush),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: blush,
                                  child: Icon(
                                    Icons.person_outline,
                                    color: gold,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        data['brideName'] ?? 'Bride',
                                        style: TextStyle(
                                          color: brown,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        data['serviceName'] ??
                                            'Beauty Service',
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  data['status'] ?? 'pending',
                                  style: TextStyle(
                                    color: gold,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
