
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CustomerOrdersScreen extends StatelessWidget {
  const CustomerOrdersScreen({super.key});

  static const Color cream = Color(0xFFFFFBF8);
  static const Color blush = Color(0xFFF6E9E5);
  static const Color gold = Color(0xFFB88767);
  static const Color brown = Color(0xFF493331);

  // Update booking status and notify the bride in one transaction.
  Future<void> updateStatus(
    BuildContext context,
    String bookingId,
    String status,
  ) async {
    if (status != 'accepted' && status != 'rejected') {
      return;
    }

    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) return;

    try {
      final firestore = FirebaseFirestore.instance;

      final bookingRef =
          firestore.collection('bookings').doc(bookingId);

      // Create the notification reference without creating
      // an unnecessary temporary Firestore collection.
      final notificationRef = firestore
          .collection('users')
          .doc('placeholder')
          .collection('notifications')
          .doc();

      final updated = await firestore.runTransaction<bool>(
        (transaction) async {
          final bookingSnapshot =
              await transaction.get(bookingRef);

          if (!bookingSnapshot.exists) {
            throw Exception('Booking does not exist.');
          }

          final bookingData = bookingSnapshot.data()!;

          // Make sure this booking belongs to the logged-in provider.
          final providerId =
              (bookingData['providerId'] ?? '').toString();

          if (providerId != currentUser.uid) {
            throw Exception('You are not allowed to update this booking.');
          }

          final currentStatus =
              (bookingData['status'] ?? 'pending')
                  .toString()
                  .toLowerCase();

          // Prevent duplicate acceptance or rejection.
          if (currentStatus != 'pending') {
            return false;
          }

          final brideId =
              (bookingData['brideId'] ?? '').toString();

          if (brideId.isEmpty) {
            throw Exception('Bride user ID is missing.');
          }

          final brideName =
              (bookingData['brideName'] ?? 'Bride').toString();

          final providerName =
              (bookingData['providerName'] ?? 'Beauty Provider')
                  .toString();

          final serviceName =
              (bookingData['serviceName'] ?? 'Beauty Service')
                  .toString();

          final isAccepted = status == 'accepted';

          final title = isAccepted
              ? 'Booking Accepted!'
              : 'Booking Rejected';

          final message = isAccepted
              ? '$providerName has accepted your $serviceName booking. Get ready for your special day!'
              : '$providerName has rejected your $serviceName booking. You can explore other beauty providers.';

          // Create notification under the bride's user document.
          final brideNotificationRef = firestore
              .collection('users')
              .doc(brideId)
              .collection('notifications')
              .doc(notificationRef.id);

          // Update booking.
          transaction.update(bookingRef, {
            'status': status,
            'updatedAt': FieldValue.serverTimestamp(),
          });

          // Create notification for bride.
          transaction.set(brideNotificationRef, {
            'title': title,
            'message': message,
            'type': isAccepted
                ? 'booking_accepted'
                : 'booking_rejected',
            'isRead': false,
            'bookingId': bookingId,
            'brideId': brideId,
            'brideName': brideName,
            'providerId': currentUser.uid,
            'providerName': providerName,
            'serviceName': serviceName,
            'createdAt': FieldValue.serverTimestamp(),
          });

          return true;
        },
      );

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            updated
                ? status == 'accepted'
                    ? 'Booking accepted! Bride has been notified.'
                    : 'Booking rejected! Bride has been notified.'
                : 'This booking has already been updated.',
          ),
          backgroundColor: brown,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to update booking: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget detail(String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: brown,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String readableValue(dynamic value) {
    if (value == null) return '';

    if (value is Timestamp) {
      final date = value.toDate();
      return '${date.day}/${date.month}/${date.year}';
    }

    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please login again.'),
        ),
      );
    }

    final ordersStream = FirebaseFirestore.instance
        .collection('bookings')
        .where('providerId', isEqualTo: uid)
        .snapshots();

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,
        iconTheme: const IconThemeData(color: brown),
        title: const Text(
          'Customer Orders',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: ordersStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Unable to load customer orders.\nPlease check Firestore rules.',
                textAlign: TextAlign.center,
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: gold),
            );
          }

          final docs = snapshot.data?.docs.toList() ?? [];

          docs.sort((a, b) {
            final aData = a.data() as Map<String, dynamic>;
            final bData = b.data() as Map<String, dynamic>;

            final aDate = aData['createdAt'] as Timestamp?;
            final bDate = bData['createdAt'] as Timestamp?;

            return (bDate?.millisecondsSinceEpoch ?? 0)
                .compareTo(aDate?.millisecondsSinceEpoch ?? 0);
          });

          if (docs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.shopping_bag_outlined,
                      size: 65,
                      color: gold,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'No Customer Orders Yet',
                      style: TextStyle(
                        color: brown,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'New booking requests from brides will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              final status =
                  (data['status'] ?? 'pending').toString();

              final brideName =
                  (data['brideName'] ?? 'Bride').toString();

              final serviceName =
                  (data['serviceName'] ?? 'Beauty Service').toString();

              final amount = data['amount'];

              final isPending =
                  status.toLowerCase() == 'pending';

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: blush),
                  boxShadow: [
                    BoxShadow(
                      color: brown.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: blush,
                          child: Icon(
                            Icons.person_outline,
                            color: gold,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Text(
                            brideName,
                            style: const TextStyle(
                              color: brown,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: blush,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            status.toUpperCase(),
                            style: const TextStyle(
                              color: brown,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const Divider(height: 25),

                    detail('Service', serviceName),
                    detail(
                      'Phone',
                      readableValue(data['bridePhone'] ?? data['phone']),
                    ),
                    detail(
                      'Email',
                      readableValue(data['brideEmail'] ?? data['email']),
                    ),
                    detail(
                      'Date',
                      readableValue(data['bookingDate'] ?? data['date']),
                    ),
                    detail(
                      'Time',
                      readableValue(data['bookingTime'] ?? data['time']),
                    ),
                    detail(
                      'Amount',
                      amount == null ? '' : '₹$amount',
                    ),
                    detail(
                      'Address',
                      readableValue(data['address']),
                    ),
                    detail(
                      'Notes',
                      readableValue(data['notes']),
                    ),

                    if (isPending) ...[
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                updateStatus(
                                  context,
                                  doc.id,
                                  'rejected',
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red,
                                side: const BorderSide(
                                  color: Colors.red,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                              child: const Text('Reject'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                updateStatus(
                                  context,
                                  doc.id,
                                  'accepted',
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: brown,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                              child: const Text('Accept'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
