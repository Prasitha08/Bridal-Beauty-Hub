
import 'package:flutter/material.dart';

import 'booking_screen.dart';

class ProviderDetailsScreen extends StatelessWidget {
  final String providerId;
  final Map<String, dynamic> providerData;

  const ProviderDetailsScreen({
    super.key,
    required this.providerId,
    required this.providerData,
  });

  static const Color cream = Color(0xFFFFFBF8);
  static const Color blush = Color(0xFFF6E9E5);
  static const Color gold = Color(0xFFB88767);
  static const Color brown = Color(0xFF493331);

  String get businessName =>
      (providerData['businessName'] ??
              providerData['name'] ??
              'Beauty Professional')
          .toString();

  String get location {
    final city = (providerData['city'] ?? '').toString();
    final district = (providerData['district'] ?? '').toString();
    final address = (providerData['address'] ?? '').toString();

    if (address.isNotEmpty && city.isNotEmpty) {
      return '$address, $city';
    }
    if (city.isNotEmpty) return city;
    if (district.isNotEmpty) return district;
    return 'Location not added';
  }

  List<Map<String, dynamic>> get services {
    final rawServices = providerData['services'];

    if (rawServices is! List) return [];

    return rawServices
        .whereType<Map>()
        .map((service) => Map<String, dynamic>.from(service))
        .toList();
  }

  String serviceName(Map<String, dynamic> service) {
    return (service['serviceName'] ??
            service['name'] ??
            'Beauty Service')
        .toString();
  }

  String priceText(dynamic price) {
    if (price == null || price.toString().isEmpty) {
      return 'Price on request';
    }
    return '₹$price';
  }

  @override
  Widget build(BuildContext context) {
    final description =
        (providerData['description'] ?? 'No description added yet.')
            .toString();

    final experience =
        (providerData['experience'] ?? 'Not specified').toString();

    final phone = (providerData['phone'] ?? '').toString();

    final rating = providerData['rating'] ?? 'New';
    final reviewCount = providerData['reviewCount'] ?? 0;

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        foregroundColor: brown,
        elevation: 0,
        title: const Text(
          'Professional Details',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 25),
        children: [
          // Business header
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [blush, Color(0xFFFFF4EE)],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: Colors.white,
                  child: const Icon(
                    Icons.storefront_rounded,
                    color: gold,
                    size: 43,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  businessName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: brown,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 9),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: gold,
                      size: 18,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        location,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: brown,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 13),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: Color(0xFFE5A93D),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '$rating / 5',
                      style: const TextStyle(
                        color: brown,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '($reviewCount reviews)',
                      style: const TextStyle(
                        color: Colors.brown,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // Experience
          Row(
            children: [
              Expanded(
                child: summaryCard(
                  Icons.workspace_premium_outlined,
                  'Experience',
                  experience,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: summaryCard(
                  Icons.spa_outlined,
                  'Services',
                  '${services.length} available',
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          sectionTitle('About Professional'),
          const SizedBox(height: 9),
          Text(
            description,
            style: const TextStyle(
              color: Colors.black87,
              height: 1.6,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 25),

          sectionTitle('Available Services'),
          const SizedBox(height: 12),

          if (services.isEmpty)
            const Text(
              'No services have been added yet.',
              style: TextStyle(color: Colors.grey),
            ),

          ...services.map((service) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: blush),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: blush,
                    child: Icon(
                      Icons.spa_outlined,
                      color: gold,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      serviceName(service),
                      style: const TextStyle(
                        color: brown,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    priceText(service['price']),
                    style: const TextStyle(
                      color: gold,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 22),

          sectionTitle('Contact Information'),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: blush),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: gold,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        location,
                        style: const TextStyle(color: brown),
                      ),
                    ),
                  ],
                ),
                if (phone.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(
                        Icons.phone_outlined,
                        color: gold,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        phone,
                        style: const TextStyle(color: brown),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),

      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(color: blush),
            ),
          ),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: services.isEmpty
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookingScreen(
                            providerId: providerId,
                            providerData: providerData,
                          ),
                        ),
                      );
                    },
              icon: const Icon(Icons.calendar_month_rounded),
              label: const Text('Book Appointment'),
              style: ElevatedButton.styleFrom(
                backgroundColor: brown,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey.shade300,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: brown,
        fontSize: 19,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget summaryCard(
    IconData icon,
    String title,
    String value,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: blush,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: gold, size: 25),
          const SizedBox(height: 9),
          Text(
            value,
            style: const TextStyle(
              color: brown,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: Colors.brown,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
