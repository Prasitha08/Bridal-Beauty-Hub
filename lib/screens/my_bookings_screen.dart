
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  final Color blush = const Color(0xFFF6E9E5);
  final Color gold = const Color(0xFFB88767);
  final Color brown = const Color(0xFF493331);
  final Color cream = const Color(0xFFFFFBF8);

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
        return Colors.green;
      case 'rejected':
        return Colors.redAccent;
      case 'completed':
        return Colors.blue;
      default:
        return gold;
    }
  }

  String formatDate(dynamic value, dynamic fallback) {
    DateTime? date;

    if (value is Timestamp) {
      date = value.toDate();
    } else if (fallback != null) {
      date = DateTime.tryParse(fallback.toString());
    }

    if (date == null) return fallback?.toString() ?? 'Not selected';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Widget bookingCard(Map<String, dynamic> data) {
    final status = (data['status'] ?? 'pending').toString();
    final providerName = data['providerName'] ?? 'Beauty Provider';
    final serviceName = data['serviceName'] ?? 'Beauty Service';
    final amount = data['amount'] ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: blush),
        boxShadow: [
          BoxShadow(
            color: brown.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  color: blush,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.spa_outlined, color: gold, size: 27),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      providerName.toString(),
                      style: TextStyle(
                        color: brown,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      serviceName.toString(),
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: statusColor(status).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    color: statusColor(status),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          Divider(color: blush),
          const SizedBox(height: 10),

          Row(
            children: [
              Icon(Icons.calendar_month, color: gold, size: 19),
              const SizedBox(width: 9),
              Text(
                formatDate(
                  data['bookingDate'],
                  data['bookingDateText'],
                ),
                style: TextStyle(color: brown),
              ),
              const SizedBox(width: 20),
              Icon(Icons.access_time, color: gold, size: 19),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  data['bookingTime']?.toString() ?? 'Not selected',
                  style: TextStyle(color: brown),
                ),
              ),
            ],
          ),

          const SizedBox(height: 13),

          Row(
            children: [
              Text(
                'Booking Amount',
                style: TextStyle(color: brown.withOpacity(0.7)),
              ),
              const Spacer(),
              Text(
                '₹${amount is num ? amount.toStringAsFixed(0) : amount}',
                style: TextStyle(
                  color: gold,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          if (data['notes'] != null &&
              data['notes'].toString().trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Notes: ${data['notes']}',
              style: TextStyle(
                color: brown.withOpacity(0.75),
                fontSize: 12,
              ),
            ),
          ],

          if (status.toLowerCase() == 'pending') ...[
            const SizedBox(height: 12),
            Text(
              'Waiting for provider confirmation.',
              style: TextStyle(
                color: gold,
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],

          if (status.toLowerCase() == 'accepted') ...[
            const SizedBox(height: 12),
            const Text(
              'Your booking has been accepted!',
              style: TextStyle(
                color: Colors.green,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],

          if (status.toLowerCase() == 'rejected') ...[
            const SizedBox(height: 12),
            const Text(
              'This booking request was rejected.',
              style: TextStyle(
                color: Colors.redAccent,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,
        iconTheme: IconThemeData(color: brown),
        title: Text(
          'My Bookings',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: user == null
          ? Center(
              child: Text(
                'Please login to view your bookings.',
                style: TextStyle(color: brown),
              ),
            )
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('bookings')
                  .where('brideId', isEqualTo: user.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(color: gold),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Unable to load bookings.\n${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: brown),
                    ),
                  );
                }

                final bookings = snapshot.data?.docs.toList() ?? [];

                bookings.sort((a, b) {
                  final aData = a.data() as Map<String, dynamic>;
                  final bData = b.data() as Map<String, dynamic>;

                  final aTime = aData['createdAt'] is Timestamp
                      ? (aData['createdAt'] as Timestamp).millisecondsSinceEpoch
                      : 0;

                  final bTime = bData['createdAt'] is Timestamp
                      ? (bData['createdAt'] as Timestamp).millisecondsSinceEpoch
                      : 0;

                  return bTime.compareTo(aTime);
                });

                if (bookings.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(25),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calendar_month_outlined,
                            color: gold,
                            size: 65,
                          ),
                          const SizedBox(height: 15),
                          Text(
                            'No Bookings Yet',
                            style: TextStyle(
                              color: brown,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Your beauty appointments will appear here.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: brown.withOpacity(0.65),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.all(18),
                  children: [
                    Text(
                      '${bookings.length} Booking(s)',
                      style: TextStyle(
                        color: brown,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 15),
                    ...bookings.map((doc) {
                      return bookingCard(
                        doc.data() as Map<String, dynamic>,
                      );
                    }),
                  ],
                );
              },
            ),
    );
  }
}
