
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'customer_orders_screen.dart';

class ProviderNotificationsScreen extends StatelessWidget {
  const ProviderNotificationsScreen({super.key});

  static const Color blush = Color(0xFFF6E9E5);
  static const Color rose = Color(0xFFE8C9C1);
  static const Color gold = Color(0xFFB88767);
  static const Color brown = Color(0xFF493331);
  static const Color cream = Color(0xFFFFFBF8);

  Future<void> markAsRead(String notificationId) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('notifications')
        .doc(notificationId)
        .update({
      'isRead': true,
      'readAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> markAllAsRead(
    List<QueryDocumentSnapshot> notifications,
  ) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final batch = FirebaseFirestore.instance.batch();

    for (final notification in notifications) {
      final data = notification.data() as Map<String, dynamic>;

      if (data['isRead'] == false) {
        batch.update(notification.reference, {
          'isRead': true,
          'readAt': FieldValue.serverTimestamp(),
        });
      }
    }

    await batch.commit();
  }

  void openCustomerOrders(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const CustomerOrdersScreen(),
      ),
    );
  }

  IconData getNotificationIcon(String type) {
    switch (type) {
      case 'new_booking':
        return Icons.event_available_rounded;
      case 'booking_accepted':
        return Icons.check_circle_rounded;
      case 'booking_rejected':
        return Icons.cancel_rounded;
      default:
        return Icons.notifications_active_rounded;
    }
  }

  Color getNotificationColor(String type) {
    switch (type) {
      case 'new_booking':
        return gold;
      case 'booking_accepted':
        return Colors.green;
      case 'booking_rejected':
        return Colors.redAccent;
      default:
        return brown;
    }
  }

  String formatDate(dynamic value) {
    if (value == null || value is! Timestamp) {
      return 'Just now';
    }

    final date = value.toDate();

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}  '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final notifications = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .snapshots();

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: blush,
        foregroundColor: brown,
        elevation: 0,
        title: const Text(
          'Notifications',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: brown,
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: notifications,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Something went wrong. Please try again.'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: gold),
            );
          }

          final docs = snapshot.data?.docs ?? [];

          final unreadCount = docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return data['isRead'] == false;
          }).length;

          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_none_rounded,
                    size: 75,
                    color: rose,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'No Notifications Yet',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: brown,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'New bride booking requests will appear here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.brown),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        unreadCount == 0
                            ? 'You are all caught up!'
                            : '$unreadCount unread notification(s)',
                        style: const TextStyle(
                          color: brown,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    if (unreadCount > 0)
                      TextButton(
                        onPressed: () async {
                          try {
                            await markAllAsRead(docs);
                          } catch (e) {
                            if (!context.mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Unable to mark notifications as read.',
                                ),
                              ),
                            );
                          }
                        },
                        child: const Text(
                          'Mark all as read',
                          style: TextStyle(
                            color: gold,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;

                    final title =
                        data['title'] ?? 'New Notification';

                    final message =
                        data['message'] ?? 'You have a new notification.';

                    final type = data['type'] ?? '';

                    final isRead = data['isRead'] == true;

                    final isNewBooking = type == 'new_booking';

                    final notificationColor =
                        getNotificationColor(type);

                    return Card(
                      color: isRead ? Colors.white : blush,
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(
                          color: isRead ? rose : gold,
                          width: isRead ? 0.6 : 1.2,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor:
                                      notificationColor.withValues(alpha: 0.12),
                                  child: Icon(
                                    getNotificationIcon(type),
                                    color: notificationColor,
                                    size: 25,
                                  ),
                                ),
                                const SizedBox(width: 12),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        style: const TextStyle(
                                          color: brown,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        message,
                                        style: const TextStyle(
                                          color: Colors.brown,
                                          fontSize: 13,
                                          height: 1.4,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        formatDate(data['createdAt']),
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                if (!isRead)
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),

                            if (isNewBooking) ...[
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () async {
                                    try {
                                      await markAsRead(doc.id);

                                      if (!context.mounted) return;

                                      openCustomerOrders(context);
                                    } catch (e) {
                                      if (!context.mounted) return;

                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Unable to open booking. Please try again.',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.visibility_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('View Booking'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: brown,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                            ] else if (!isRead) ...[
                              const SizedBox(height: 10),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () async {
                                    try {
                                      await markAsRead(doc.id);
                                    } catch (e) {
                                      if (!context.mounted) return;

                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Unable to update notification.',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  child: const Text(
                                    'Mark as read',
                                    style: TextStyle(
                                      color: gold,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
