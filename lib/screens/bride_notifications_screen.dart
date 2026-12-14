
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BrideNotificationsScreen extends StatelessWidget {
  const BrideNotificationsScreen({super.key});

  static const Color cream = Color(0xFFFFFBF8);
  static const Color blush = Color(0xFFF6E9E5);
  static const Color rose = Color(0xFFE8C9C1);
  static const Color gold = Color(0xFFB88767);
  static const Color brown = Color(0xFF493331);

  Future<void> markAsRead(
    BuildContext context,
    String notificationId,
  ) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('notifications')
          .doc(notificationId)
          .update({'isRead': true});
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to update notification.'),
        ),
      );
    }
  }

  Future<void> markAllAsRead(
    BuildContext context,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> notifications,
  ) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      final batch = FirebaseFirestore.instance.batch();

      for (final notification in notifications) {
        if (notification.data()['isRead'] != true) {
          batch.update(
            notification.reference,
            {'isRead': true},
          );
        }
      }

      await batch.commit();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All notifications marked as read.'),
          backgroundColor: brown,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to mark notifications as read.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  IconData getNotificationIcon(String type) {
    switch (type) {
      case 'accepted':
      case 'booking_accepted':
        return Icons.check_circle_outline;

      case 'rejected':
      case 'booking_rejected':
        return Icons.cancel_outlined;

      case 'completed':
      case 'booking_completed':
        return Icons.verified_outlined;

      default:
        return Icons.notifications_active_outlined;
    }
  }

  Color getNotificationColor(String type) {
    switch (type) {
      case 'accepted':
      case 'booking_accepted':
        return Colors.green;

      case 'rejected':
      case 'booking_rejected':
        return Colors.redAccent;

      case 'completed':
      case 'booking_completed':
        return Colors.blue;

      default:
        return gold;
    }
  }

  String formatDate(dynamic timestamp) {
    if (timestamp is Timestamp) {
      final date = timestamp.toDate();

      return '${date.day.toString().padLeft(2, '0')}/'
          '${date.month.toString().padLeft(2, '0')}/'
          '${date.year}  '
          '${date.hour.toString().padLeft(2, '0')}:'
          '${date.minute.toString().padLeft(2, '0')}';
    }

    return 'Recently';
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please login to view notifications'),
        ),
      );
    }

    final notificationRef = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('notifications');

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        foregroundColor: brown,
        elevation: 0,
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: notificationRef
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Unable to load notifications.\nPlease check your Firestore rules.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: gold),
            );
          }

          final notifications = snapshot.data?.docs ?? [];

          if (notifications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(25),
                    decoration: const BoxDecoration(
                      color: blush,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.notifications_none_rounded,
                      size: 55,
                      color: gold,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'No Notifications Yet',
                    style: TextStyle(
                      color: brown,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Your booking updates will appear here.',
                    style: TextStyle(color: Colors.brown),
                  ),
                ],
              ),
            );
          }

          final unread = notifications
              .where((doc) => doc.data()['isRead'] != true)
              .length;

          return Column(
            children: [
              if (unread > 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$unread unread notification(s)',
                        style: const TextStyle(
                          color: brown,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextButton(
                        onPressed: () => markAllAsRead(
                          context,
                          notifications,
                        ),
                        child: const Text(
                          'Mark all as read',
                          style: TextStyle(color: gold),
                        ),
                      ),
                    ],
                  ),
                ),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final doc = notifications[index];
                    final data = doc.data();

                    final type =
                        data['type']?.toString() ?? 'general';

                    final isRead = data['isRead'] == true;

                    final color = getNotificationColor(type);

                    return Card(
                      color: isRead ? Colors.white : blush,
                      elevation: 1,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          if (!isRead) {
                            markAsRead(context, doc.id);
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  getNotificationIcon(type),
                                  color: color,
                                  size: 25,
                                ),
                              ),

                              const SizedBox(width: 13),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      data['title']?.toString() ??
                                          'Booking Update',
                                      style: const TextStyle(
                                        color: brown,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),

                                    const SizedBox(height: 6),

                                    Text(
                                      data['message']?.toString() ??
                                          'You have a new update.',
                                      style: const TextStyle(
                                        color: Colors.brown,
                                        fontSize: 13,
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
                                  width: 9,
                                  height: 9,
                                  decoration: const BoxDecoration(
                                    color: gold,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                            ],
                          ),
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
