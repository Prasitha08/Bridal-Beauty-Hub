
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BookingScreen extends StatefulWidget {
  final String providerId;
  final Map<String, dynamic> providerData;

  const BookingScreen({
    super.key,
    required this.providerId,
    required this.providerData,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final Color blush = const Color(0xFFF6E9E5);
  final Color gold = const Color(0xFFB88767);
  final Color brown = const Color(0xFF493331);
  final Color cream = const Color(0xFFFFFBF8);

  final phoneController = TextEditingController();
  final notesController = TextEditingController();

  String? selectedService;
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  bool isLoading = false;

  List<Map<String, dynamic>> get services {
    final data = widget.providerData['services'];

    if (data is! List) return [];

    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  double get selectedPrice {
    final service = services.firstWhere(
      (item) => item['serviceName'] == selectedService,
      orElse: () => {},
    );

    final value = service['price'];

    if (value is num) return value.toDouble();

    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  @override
  void dispose() {
    phoneController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> chooseDate() async {
    final today = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: today.add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: gold,
              onPrimary: Colors.white,
              surface: cream,
              onSurface: brown,
            ),
          ),
          child: child!,
        );
      },
    );

    if (date != null) {
      setState(() => selectedDate = date);
    }
  }

  Future<void> chooseTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
    );

    if (time != null) {
      setState(() => selectedTime = time);
    }
  }

  Future<void> confirmBooking() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      showMessage('Please login to continue.');
      return;
    }

    if (selectedService == null ||
        selectedDate == null ||
        selectedTime == null ||
        phoneController.text.trim().isEmpty) {
      showMessage('Please complete all required fields.');
      return;
    }

    final today = DateTime.now();

    if (selectedDate!.isBefore(
      DateTime(today.year, today.month, today.day),
    )) {
      showMessage('Please select a valid booking date.');
      return;
    }

    if (services.isEmpty) {
      showMessage('No services are available for this provider.');
      return;
    }

    setState(() => isLoading = true);

    try {
      final firestore = FirebaseFirestore.instance;

      final userDoc = await firestore
          .collection('users')
          .doc(user.uid)
          .get();

      final brideData = userDoc.data() ?? {};

      final dateText =
          '${selectedDate!.day.toString().padLeft(2, '0')}/'
          '${selectedDate!.month.toString().padLeft(2, '0')}/'
          '${selectedDate!.year}';

      final timeText = selectedTime!.format(context);

      final bookingRef = firestore.collection('bookings').doc();

      // Provider notification document
      final notificationRef = firestore
          .collection('users')
          .doc(widget.providerId)
          .collection('notifications')
          .doc();

      final providerName =
          widget.providerData['businessName'] ??
          widget.providerData['name'] ??
          'Beauty Provider';

      final brideName =
          brideData['name'] ?? user.displayName ?? 'Bride';

      // Save booking and provider notification together
      final batch = firestore.batch();

      batch.set(bookingRef, {
        'bookingId': bookingRef.id,
        'providerId': widget.providerId,
        'providerName': providerName,
        'brideId': user.uid,
        'brideName': brideName,
        'brideEmail': user.email ?? '',
        'bridePhone': phoneController.text.trim(),
        'serviceName': selectedService,
        'amount': selectedPrice,
        'bookingDate': Timestamp.fromDate(selectedDate!),
        'bookingDateText': dateText,
        'bookingTime': timeText,
        'notes': notesController.text.trim(),
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      batch.set(notificationRef, {
        'title': 'New Booking Request',
        'message':
            '$brideName requested $selectedService on $dateText at $timeText.',
        'type': 'new_booking',
        'isRead': false,
        'bookingId': bookingRef.id,
        'brideId': user.uid,
        'brideName': brideName,
        'providerId': widget.providerId,
        'providerName': providerName,
        'serviceName': selectedService,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();

      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: cream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          icon: Icon(
            Icons.check_circle,
            color: gold,
            size: 55,
          ),
          title: Text(
            'Booking Submitted!',
            style: TextStyle(
              color: brown,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Your booking request has been sent to the provider.',
            textAlign: TextAlign.center,
            style: TextStyle(color: brown),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pop(context);
              },
              child: const Text('Done'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        showMessage('Booking failed: $e');
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: brown,
      ),
    );
  }

  Widget sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        text,
        style: TextStyle(
          color: brown,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  InputDecoration inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: gold),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: blush),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: blush),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final providerName =
        widget.providerData['businessName'] ??
        widget.providerData['name'] ??
        'Beauty Provider';

    final city =
        widget.providerData['city'] ??
        widget.providerData['district'] ??
        '';

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,
        iconTheme: IconThemeData(color: brown),
        title: Text(
          'Book Appointment',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: blush,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.spa, color: gold, size: 35),
                  const SizedBox(height: 12),
                  Text(
                    providerName.toString(),
                    style: TextStyle(
                      color: brown,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    city.toString(),
                    style: TextStyle(
                      color: brown.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            sectionLabel('Select Beauty Service'),

            DropdownButtonFormField<String>(
              value: selectedService,
              isExpanded: true,
              decoration: inputDecoration(
                'Choose a service',
                Icons.spa_outlined,
              ),
              items: services.map((service) {
                final name =
                    service['serviceName']?.toString() ?? '';
                final price = service['price']?.toString() ?? '0';

                return DropdownMenuItem<String>(
                  value: name,
                  child: Text('$name - ₹$price'),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => selectedService = value);
              },
            ),

            const SizedBox(height: 20),

            if (selectedService != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: blush,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Service Amount: ₹${selectedPrice.toStringAsFixed(0)}',
                  style: TextStyle(
                    color: brown,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

            const SizedBox(height: 20),

            sectionLabel('Select Booking Date'),

            InkWell(
              onTap: chooseDate,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: blush),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_month, color: gold),
                    const SizedBox(width: 12),
                    Text(
                      selectedDate == null
                          ? 'Choose date'
                          : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                      style: TextStyle(color: brown),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            sectionLabel('Select Booking Time'),

            InkWell(
              onTap: chooseTime,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: blush),
                ),
                child: Row(
                  children: [
                    Icon(Icons.access_time, color: gold),
                    const SizedBox(width: 12),
                    Text(
                      selectedTime == null
                          ? 'Choose time'
                          : selectedTime!.format(context),
                      style: TextStyle(color: brown),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            sectionLabel('Your Phone Number'),

            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: inputDecoration(
                'Enter your phone number',
                Icons.phone_outlined,
              ),
            ),

            const SizedBox(height: 20),

            sectionLabel('Additional Notes (Optional)'),

            TextField(
              controller: notesController,
              maxLines: 3,
              decoration: inputDecoration(
                'Any special requirements?',
                Icons.notes,
              ),
            ),

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              height: 53,
              child: ElevatedButton(
                onPressed: isLoading ? null : confirmBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text(
                        'Confirm Booking',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}
