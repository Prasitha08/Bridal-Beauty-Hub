
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProviderProfileScreen extends StatelessWidget {
  const ProviderProfileScreen({super.key});

  static const Color cream = Color(0xFFFFFBF8);
  static const Color blush = Color(0xFFF6E9E5);
  static const Color rose = Color(0xFFE8C9C1);
  static const Color gold = Color(0xFFB88767);
  static const Color brown = Color(0xFF493331);

  // Same default icon for every provider.
  Widget defaultProviderIcon({double size = 55}) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF6E9E5), Color(0xFFE8C9C1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Icon(
          Icons.spa_rounded,
          color: brown,
          size: size,
        ),
      ),
    );
  }

  String formatPrice(dynamic value) {
    final price = num.tryParse(value.toString()) ?? 0;
    return '₹${price.toStringAsFixed(price % 1 == 0 ? 0 : 2)}';
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        backgroundColor: cream,
        body: Center(child: Text('Please login again.')),
      );
    }

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        foregroundColor: brown,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'My Professional Profile',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('providers')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: gold),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 55,
                      color: gold,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Unable to load profile',
                      style: TextStyle(
                        color: brown,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(25),
                child: Text(
                  'Your professional profile has not been created yet.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: brown, fontSize: 17),
                ),
              ),
            );
          }

          final data =
              snapshot.data!.data() as Map<String, dynamic>;

          final businessName =
              (data['businessName'] ?? data['name'] ?? 'Beauty Professional')
                  .toString();

          final ownerName = (data['name'] ?? '').toString();
          final providerType =
              (data['providerType'] ?? 'Beauty Professional').toString();

          final description =
              (data['description'] ?? 'No description added yet.').toString();

          final city = (data['city'] ?? '').toString();
          final district = (data['district'] ?? '').toString();
          final address = (data['address'] ?? '').toString();
          final phone = (data['phone'] ?? '').toString();
          final experience = (data['experience'] ?? 'Not specified').toString();

          final approvalStatus =
              (data['approvalStatus'] ?? 'pending').toString();

          final rating = num.tryParse('${data['rating'] ?? 0}') ?? 0;
          final reviewCount =
              int.tryParse('${data['reviewCount'] ?? 0}') ?? 0;

          final services = (data['services'] as List<dynamic>?)
                  ?.whereType<Map>()
                  .map((item) => Map<String, dynamic>.from(item))
                  .toList() ??
              [];

          final prices = services
              .map((service) =>
                  num.tryParse('${service['price'] ?? 0}') ?? 0)
              .where((price) => price > 0)
              .toList()
            ..sort();

          final startingPrice =
              prices.isNotEmpty ? prices.first : null;

          final availability =
              data['availability'] is Map
                  ? Map<String, dynamic>.from(data['availability'])
                  : <String, dynamic>{};

          final days = (availability['days'] as List<dynamic>?)
                  ?.map((day) => day.toString())
                  .toList() ??
              [];

          final openingTime =
              (availability['openingTime'] ?? '').toString();

          final closingTime =
              (availability['closingTime'] ?? '').toString();

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              // PREMIUM COVER BANNER
              Container(
                height: 205,
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF493331),
                      Color(0xFF76514A),
                      Color(0xFFB88767),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -25,
                      top: -35,
                      child: Icon(
                        Icons.spa_rounded,
                        size: 190,
                        color: Colors.white.withValues(alpha: 0.07),
                      ),
                    ),
                    Positioned(
                      left: 22,
                      top: 25,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'BRIDAL BEAUTY HUB',
                            style: TextStyle(
                              color: rose,
                              fontSize: 11,
                              letterSpacing: 3,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            'Beauty begins\nwith confidence.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              height: 1.3,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.13),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'YOUR PROFESSIONAL SPACE',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // PROFILE HEADER
              Transform.translate(
                offset: const Offset(0, -32),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            width: 105,
                            height: 105,
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(color: rose, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: brown.withValues(alpha: 0.12),
                                  blurRadius: 12,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: defaultProviderIcon(size: 53),
                            ),
                          ),
                          const Spacer(),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: statusBadge(approvalStatus),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      Text(
                        businessName,
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                          color: brown,
                        ),
                      ),

                      if (ownerName.isNotEmpty &&
                          ownerName != businessName) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Owned by $ownerName',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        ),
                      ],

                      const SizedBox(height: 9),

                      Row(
                        children: [
                          const Icon(
                            Icons.storefront_rounded,
                            color: gold,
                            size: 17,
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              providerType,
                              style: const TextStyle(
                                color: brown,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            color: gold,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              [
                                if (address.isNotEmpty) address,
                                if (city.isNotEmpty) city,
                                if (district.isNotEmpty &&
                                    district != city)
                                  district,
                              ].join(', ').isEmpty
                                  ? 'Location not added'
                                  : [
                                      if (address.isNotEmpty) address,
                                      if (city.isNotEmpty) city,
                                      if (district.isNotEmpty &&
                                          district != city)
                                        district,
                                    ].join(', '),
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // SUMMARY CARDS
                      Row(
                        children: [
                          Expanded(
                            child: summaryCard(
                              icon: Icons.workspace_premium_rounded,
                              title: 'EXPERIENCE',
                              value: experience.isEmpty
                                  ? 'Not added'
                                  : '$experience years',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: summaryCard(
                              icon: Icons.currency_rupee_rounded,
                              title: 'STARTING PRICE',
                              value: startingPrice == null
                                  ? 'Not added'
                                  : formatPrice(startingPrice),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: summaryCard(
                              icon: Icons.star_rounded,
                              title: 'RATING',
                              value: reviewCount == 0
                                  ? 'New'
                                  : '${rating.toStringAsFixed(1)}/5',
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),

                      // ABOUT SECTION
                      sectionHeading(
                        Icons.auto_awesome_rounded,
                        'About Our Business',
                      ),
                      const SizedBox(height: 12),

                      sectionCard(
                        child: Text(
                          description,
                          style: const TextStyle(
                            color: brown,
                            fontSize: 14,
                            height: 1.7,
                          ),
                        ),
                      ),

                      const SizedBox(height: 27),

                      // SERVICES
                      sectionHeading(
                        Icons.spa_rounded,
                        'Our Beauty Services',
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${services.length} services available',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 14),

                      if (services.isEmpty)
                        sectionCard(
                          child: const Text(
                            'No services added yet.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),

                      ...services.map((service) {
                        final serviceName =
                            (service['serviceName'] ??
                                    service['name'] ??
                                    'Beauty Service')
                                .toString();

                        final price = service['price'] ?? 0;

                        final serviceDescription =
                            (service['description'] ?? '').toString();

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: blush),
                            boxShadow: [
                              BoxShadow(
                                color: brown.withValues(alpha: 0.035),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: blush,
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: const Icon(
                                  Icons.spa_rounded,
                                  color: gold,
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
                                      serviceName,
                                      style: const TextStyle(
                                        color: brown,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    if (serviceDescription.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        serviceDescription,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                formatPrice(price),
                                style: const TextStyle(
                                  color: gold,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),

                      const SizedBox(height: 18),

                      // AVAILABILITY
                      sectionHeading(
                        Icons.calendar_month_rounded,
                        'Working Availability',
                      ),
                      const SizedBox(height: 12),

                      sectionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'AVAILABLE DAYS',
                              style: TextStyle(
                                color: gold,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (days.isEmpty)
                              const Text(
                                'Availability not added',
                                style: TextStyle(color: Colors.grey),
                              )
                            else
                              Wrap(
                                spacing: 7,
                                runSpacing: 8,
                                children: days.map((day) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 11,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: blush,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      day,
                                      style: const TextStyle(
                                        color: brown,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            if (openingTime.isNotEmpty ||
                                closingTime.isNotEmpty) ...[
                              const SizedBox(height: 18),
                              const Divider(color: blush),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.access_time_rounded,
                                    color: gold,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 9),
                                  Text(
                                    '$openingTime - $closingTime',
                                    style: const TextStyle(
                                      color: brown,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 27),

                      // PORTFOLIO
                      sectionHeading(
                        Icons.photo_library_outlined,
                        'Our Portfolio',
                      ),
                      const SizedBox(height: 12),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 25,
                        ),
                        decoration: BoxDecoration(
                          color: blush,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: rose),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.photo_camera_back_rounded,
                              color: gold,
                              size: 42,
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Portfolio Coming Soon',
                              style: TextStyle(
                                color: brown,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 5),
                            const Text(
                              'Your work gallery will be available here in a future update.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.brown,
                                fontSize: 12,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 27),

                      // CONTACT
                      sectionHeading(
                        Icons.contact_phone_rounded,
                        'Contact Information',
                      ),
                      const SizedBox(height: 12),

                      sectionCard(
                        child: Column(
                          children: [
                            contactRow(
                              Icons.phone_rounded,
                              'Phone Number',
                              phone.isEmpty ? 'Not added' : phone,
                            ),
                            const Divider(color: blush, height: 25),
                            contactRow(
                              Icons.email_outlined,
                              'Email Address',
                              (data['email'] ?? user.email ?? 'Not added')
                                  .toString(),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),

                      // PROFILE STATUS
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(17),
                        decoration: BoxDecoration(
                          color: blush,
                          borderRadius: BorderRadius.circular(17),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.verified_user_rounded,
                              color: gold,
                              size: 25,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Account Verification',
                                    style: TextStyle(
                                      color: brown,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Status: ${approvalStatus.toUpperCase()}',
                                    style: const TextStyle(
                                      color: Colors.brown,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),
                      const Center(
                        child: Text(
                          'BRIDAL BEAUTY HUB',
                          style: TextStyle(
                            color: gold,
                            fontSize: 10,
                            letterSpacing: 3,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget statusBadge(String status) {
    final approved = status.toLowerCase() == 'approved';

    final color = approved ? Colors.green.shade700 : gold;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: approved
            ? Colors.green.withValues(alpha: 0.10)
            : blush,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            approved ? Icons.verified_rounded : Icons.schedule_rounded,
            color: color,
            size: 15,
          ),
          const SizedBox(width: 5),
          Text(
            status.toUpperCase(),
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget summaryCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 112),
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: blush,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: gold, size: 22),
          const SizedBox(height: 12),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: brown,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget sectionHeading(IconData icon, String title) {
    return Row(
      children: [
        Container(
          width: 35,
          height: 35,
          decoration: BoxDecoration(
            color: blush,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: gold, size: 19),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: brown,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget sectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: blush),
      ),
      child: child,
    );
  }

  Widget contactRow(
    IconData icon,
    String title,
    String value,
  ) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: blush,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: gold, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  color: brown,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
