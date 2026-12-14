
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/auth_service.dart';
import 'login_screen.dart';
import 'booking_screen.dart';
import 'my_bookings_screen.dart';
import 'bride_profile_screen.dart';
import 'bride_notifications_screen.dart';
import 'provider_details_screen.dart';

class BrideHomeScreen extends StatefulWidget {
  const BrideHomeScreen({super.key});

  @override
  State<BrideHomeScreen> createState() => _BrideHomeScreenState();
}

class _BrideHomeScreenState extends State<BrideHomeScreen> {
  static const Color cream = Color(0xFFFFFBF8);
  static const Color blush = Color(0xFFF6E9E5);
  static const Color rose = Color(0xFFE8C9C1);
  static const Color gold = Color(0xFFB88767);
  static const Color brown = Color(0xFF493331);

  final TextEditingController searchController = TextEditingController();

  String selectedCategory = 'All';
  String selectedLocation = 'All Locations';

  final List<String> categories = [
    'All',
    'Makeup',
    'Mehendi',
    'Hair',
    'Nails',
    'Skincare',
    'Spa',
  ];

  final List<String> locations = [
    'All Locations',
    'Ariyalur',
    'Chengalpattu',
    'Chennai',
    'Coimbatore',
    'Cuddalore',
    'Dharmapuri',
    'Dindigul',
    'Erode',
    'Kallakurichi',
    'Kancheepuram',
    'Kanniyakumari',
    'Karur',
    'Krishnagiri',
    'Madurai',
    'Mayiladuthurai',
    'Nagapattinam',
    'Namakkal',
    'Nilgiris',
    'Perambalur',
    'Pudukkottai',
    'Ramanathapuram',
    'Ranipet',
    'Salem',
    'Sivaganga',
    'Tenkasi',
    'Thanjavur',
    'Theni',
    'Thoothukudi',
    'Tiruchirappalli',
    'Tirunelveli',
    'Tirupathur',
    'Tiruppur',
    'Tiruvallur',
    'Tiruvannamalai',
    'Tiruvarur',
    'Vellore',
    'Viluppuram',
    'Virudhunagar',
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void openBrideNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const BrideNotificationsScreen(),
      ),
    );
  }

  void openMyBookings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MyBookingsScreen(),
      ),
    );
  }

  void openBrideProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const BrideProfileScreen(),
      ),
    );
  }

  void openProviderDetails(
    Map<String, dynamic> provider,
    String providerId,
  ) {
    final data = Map<String, dynamic>.from(provider);
    data['uid'] = providerId;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProviderDetailsScreen(
          providerId: providerId,
          providerData: data,
        ),
      ),
    );
  }

  void openBookingScreen(Map<String, dynamic> provider) {
    final providerId = provider['uid']?.toString() ?? '';

    if (providerId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Provider information is unavailable'),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookingScreen(
          providerId: providerId,
          providerData: provider,
        ),
      ),
    );
  }

  Future<void> logout() async {
    try {
      await AuthService().logout();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
        (route) => false,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: $e')),
      );
    }
  }

  void openExploreServices() {
    Navigator.pop(context);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ExploreServicesScreen(
          onCategorySelected: (category) {
            setState(() {
              selectedCategory = category;
            });
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  Future<void> selectLocation() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: cream,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (sheetContext) {
        String searchLocation = '';

        return StatefulBuilder(
          builder: (context, setSheetState) {
            final filteredLocations = locations.where((location) {
              return location
                  .toLowerCase()
                  .contains(searchLocation.toLowerCase());
            }).toList();

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom:
                      MediaQuery.of(context).viewInsets.bottom + 15,
                ),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.70,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Select Your Location',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: brown,
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        onChanged: (value) {
                          setSheetState(() {
                            searchLocation = value;
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Search district or city',
                          prefixIcon: const Icon(
                            Icons.search,
                            color: gold,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView.builder(
                          itemCount: filteredLocations.length,
                          itemBuilder: (context, index) {
                            final location = filteredLocations[index];

                            return ListTile(
                              leading: const Icon(
                                Icons.location_on_outlined,
                                color: gold,
                              ),
                              title: Text(
                                location,
                                style: const TextStyle(color: brown),
                              ),
                              trailing: selectedLocation == location
                                  ? const Icon(
                                      Icons.check_circle,
                                      color: gold,
                                    )
                                  : null,
                              onTap: () {
                                Navigator.pop(sheetContext, location);
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (selected != null && mounted) {
      setState(() {
        selectedLocation = selected;
      });
    }
  }

  String categoryForService(String service) {
    final value = service.toLowerCase();

    if (value.contains('makeup')) return 'Makeup';
    if (value.contains('mehendi')) return 'Mehendi';
    if (value.contains('hair')) return 'Hair';
    if (value.contains('nail')) return 'Nails';
    if (value.contains('skin')) return 'Skincare';

    if (value.contains('spa') || value.contains('grooming')) {
      return 'Spa';
    }

    return 'Other';
  }

  bool providerMatches(Map<String, dynamic> provider) {
    final search = searchController.text.trim().toLowerCase();

    final name = (provider['name'] ?? '').toString().toLowerCase();
    final business =
        (provider['businessName'] ?? '').toString().toLowerCase();
    final city = (provider['city'] ?? '').toString().toLowerCase();
    final district =
        (provider['district'] ?? '').toString().toLowerCase();

    final matchesSearch = search.isEmpty ||
        name.contains(search) ||
        business.contains(search) ||
        city.contains(search) ||
        district.contains(search);

    final matchesLocation = selectedLocation == 'All Locations' ||
        city == selectedLocation.toLowerCase() ||
        district == selectedLocation.toLowerCase();

    bool matchesCategory = selectedCategory == 'All';

    if (!matchesCategory) {
      final rawServices = provider['services'];

      if (rawServices is List) {
        matchesCategory = rawServices.any((service) {
          if (service is Map) {
            final serviceName =
                (service['serviceName'] ?? service['name'] ?? '')
                    .toString();

            return categoryForService(serviceName) ==
                selectedCategory;
          }

          return false;
        });
      }
    }

    return matchesSearch && matchesLocation && matchesCategory;
  }

  double minimumPrice(Map<String, dynamic> provider) {
    final services = provider['services'];

    if (services is! List || services.isEmpty) {
      return 0;
    }

    final prices = <double>[];

    for (final service in services) {
      if (service is Map) {
        final price = service['price'];

        if (price is num) {
          prices.add(price.toDouble());
        } else {
          final parsed = double.tryParse(price.toString());
          if (parsed != null) prices.add(parsed);
        }
      }
    }

    if (prices.isEmpty) return 0;

    prices.sort();
    return prices.first;
  }

  // PROVIDER CARD
  Widget buildProviderCard(
    Map<String, dynamic> provider,
    String providerId,
  ) {
    final businessName =
        (provider['businessName'] ??
                provider['name'] ??
                'Beauty Provider')
            .toString();

    final city = (provider['city'] ?? '').toString();
    final district = (provider['district'] ?? '').toString();

    final location = city.isNotEmpty ? city : district;

    final price = minimumPrice(provider);
    final experience = (provider['experience'] ?? '').toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: rose.withOpacity(0.65)),
        boxShadow: [
          BoxShadow(
            color: brown.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // SAME DEFAULT ICON FOR ALL PROVIDERS
                Container(
                  width: 65,
                  height: 65,
                  decoration: BoxDecoration(
                    color: blush,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.spa_rounded,
                    color: gold,
                    size: 34,
                  ),
                ),

                const SizedBox(width: 13),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // PROVIDER NAME + VIEW PROFILE
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              businessName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: brown,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          InkWell(
                            onTap: () {
                              openProviderDetails(
                                provider,
                                providerId,
                              );
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 6,
                              ),
                              child: Text(
                                'View Profile',
                                style: TextStyle(
                                  color: gold,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 6),

                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 15,
                            color: gold,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              location.isEmpty
                                  ? 'Tamil Nadu'
                                  : location,
                              style: const TextStyle(
                                color: Colors.brown,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 5),

                      if (experience.isNotEmpty)
                        Text(
                          '$experience experience',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),
            const Divider(color: blush),

            Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: gold,
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(
                  (provider['rating'] ?? 'New').toString(),
                  style: const TextStyle(
                    color: brown,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                Text(
                  price > 0
                      ? 'Starting from ₹${price.toStringAsFixed(0)}'
                      : 'Price on request',
                  style: const TextStyle(
                    color: gold,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 13),

            // BOOK NOW
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  openBookingScreen({
                    ...provider,
                    'uid': providerId,
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: brown,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Book Now',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // PROVIDER LIST
  Widget buildProviderList() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('providers')
          .where('approvalStatus', isEqualTo: 'approved')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('Unable to load beauty providers.'),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(35),
            child: Center(
              child: CircularProgressIndicator(color: gold),
            ),
          );
        }

        final providers = snapshot.data?.docs ?? [];

        final filteredProviders = providers.where((doc) {
          return providerMatches(doc.data());
        }).toList();

        if (filteredProviders.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: blush,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.search_off_rounded,
                  color: gold,
                  size: 42,
                ),
                SizedBox(height: 10),
                Text(
                  'No Providers Found',
                  style: TextStyle(
                    color: brown,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Try changing your search or filters.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.brown),
                ),
              ],
            ),
          );
        }

        return Column(
          children: filteredProviders.map((doc) {
            return buildProviderCard(doc.data(), doc.id);
          }).toList(),
        );
      },
    );
  }

  // CATEGORY ITEM
  Widget buildCategoryItem(String category, IconData icon) {
    final selected = selectedCategory == category;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCategory = category;
        });
      },
      child: Container(
        width: 83,
        margin: const EdgeInsets.only(right: 11),
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: selected ? brown : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected ? brown : rose,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: selected ? Colors.white : gold,
              size: 25,
            ),
            const SizedBox(height: 7),
            Text(
              category,
              style: TextStyle(
                color: selected ? Colors.white : brown,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: cream,
      drawer: buildDrawer(),

      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,
        iconTheme: const IconThemeData(color: brown),
        title: const Text(
          'Bridal Beauty Hub',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
        actions: [
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: uid == null
                ? const Stream.empty()
                : FirebaseFirestore.instance
                    .collection('users')
                    .doc(uid)
                    .collection('notifications')
                    .where('isRead', isEqualTo: false)
                    .snapshots(),
            builder: (context, snapshot) {
              final unreadCount =
                  snapshot.data?.docs.length ?? 0;

              return Stack(
                children: [
                  IconButton(
                    tooltip: 'Notifications',
                    onPressed: openBrideNotifications,
                    icon: const Icon(
                      Icons.notifications_none_rounded,
                      color: brown,
                      size: 27,
                    ),
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: 7,
                      top: 7,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: gold,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 17,
                          minHeight: 17,
                        ),
                        child: Text(
                          unreadCount > 9 ? '9+' : '$unreadCount',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // WELCOME BANNER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [blush, Color(0xFFFFF4EE)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your Special Day,',
                    style: TextStyle(
                      color: brown,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Your Perfect Look ✨',
                    style: TextStyle(
                      color: gold,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 9),
                  Text(
                    'Find the perfect beauty professionals for your wedding.',
                    style: TextStyle(
                      color: brown,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // SEARCH
            TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {});
              },
              decoration: InputDecoration(
                hintText: 'Search parlours, artists or services...',
                prefixIcon: const Icon(
                  Icons.search,
                  color: gold,
                ),
                suffixIcon: IconButton(
                  onPressed: () {
                    searchController.clear();
                    setState(() {});
                  },
                  icon: const Icon(
                    Icons.close,
                    color: Colors.grey,
                  ),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 15),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: rose),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: rose),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: gold),
                ),
              ),
            ),

            const SizedBox(height: 13),

            // LOCATION SELECTOR
            InkWell(
              onTap: selectLocation,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: rose),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: gold,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        selectedLocation,
                        style: const TextStyle(
                          color: brown,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      color: brown,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            // CATEGORIES
            const Text(
              'Explore Categories',
              style: TextStyle(
                color: brown,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 13),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  buildCategoryItem(
                    'All',
                    Icons.grid_view_rounded,
                  ),
                  buildCategoryItem(
                    'Makeup',
                    Icons.face_retouching_natural,
                  ),
                  buildCategoryItem(
                    'Mehendi',
                    Icons.draw_rounded,
                  ),
                  buildCategoryItem(
                    'Hair',
                    Icons.content_cut_rounded,
                  ),
                  buildCategoryItem(
                    'Nails',
                    Icons.brush_rounded,
                  ),
                  buildCategoryItem(
                    'Skincare',
                    Icons.spa_outlined,
                  ),
                  buildCategoryItem(
                    'Spa',
                    Icons.self_improvement,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 26),

            // PROVIDER LIST TITLE
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Beauty Professionals',
                    style: TextStyle(
                      color: brown,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  selectedCategory,
                  style: const TextStyle(
                    color: gold,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            buildProviderList(),
          ],
        ),
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        selectedItemColor: gold,
        unselectedItemColor: Colors.grey,
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (index == 1) {
            openMyBookings();
          } else if (index == 2) {
            openBrideProfile();
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_rounded),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // DRAWER
  Drawer buildDrawer() {
    return Drawer(
      backgroundColor: cream,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 25, 20, 25),
              decoration: const BoxDecoration(
                color: blush,
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.favorite_rounded,
                      color: gold,
                      size: 32,
                    ),
                  ),
                  SizedBox(height: 13),
                  Text(
                    'Bridal Beauty Hub',
                    style: TextStyle(
                      color: brown,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Your Wedding Beauty, All in One Place.',
                    style: TextStyle(
                      color: Colors.brown,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            drawerItem(
              icon: Icons.home_outlined,
              title: 'Home',
              onTap: () {
                Navigator.pop(context);
              },
            ),

            drawerItem(
              icon: Icons.spa_outlined,
              title: 'Explore Services',
              onTap: openExploreServices,
            ),

            drawerItem(
              icon: Icons.calendar_month_outlined,
              title: 'My Bookings',
              onTap: () {
                Navigator.pop(context);
                openMyBookings();
              },
            ),

            drawerItem(
              icon: Icons.person_outline,
              title: 'My Profile',
              onTap: () {
                Navigator.pop(context);
                openBrideProfile();
              },
            ),

            drawerItem(
              icon: Icons.notifications_none_rounded,
              title: 'Notifications',
              onTap: () {
                Navigator.pop(context);
                openBrideNotifications();
              },
            ),

            const Spacer(),
            const Divider(color: rose),

            drawerItem(
              icon: Icons.logout_rounded,
              title: 'Logout',
              onTap: () {
                Navigator.pop(context);
                logout();
              },
            ),

            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  Widget drawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: gold),
      title: Text(
        title,
        style: const TextStyle(
          color: brown,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: onTap,
    );
  }
}

// EXPLORE SERVICES SCREEN
class ExploreServicesScreen extends StatelessWidget {
  final Function(String) onCategorySelected;

  const ExploreServicesScreen({
    super.key,
    required this.onCategorySelected,
  });

  static const Color blush = Color(0xFFF6E9E5);
  static const Color gold = Color(0xFFB88767);
  static const Color brown = Color(0xFF493331);

  @override
  Widget build(BuildContext context) {
    final services = [
      {
        'name': 'Makeup',
        'description': 'Bridal, engagement and reception makeup',
        'icon': Icons.face_retouching_natural,
      },
      {
        'name': 'Mehendi',
        'description': 'Beautiful traditional mehendi designs',
        'icon': Icons.draw_rounded,
      },
      {
        'name': 'Hair',
        'description': 'Bridal hairstyles and hair styling',
        'icon': Icons.content_cut_rounded,
      },
      {
        'name': 'Nails',
        'description': 'Nail art and nail extensions',
        'icon': Icons.brush_rounded,
      },
      {
        'name': 'Skincare',
        'description': 'Facials and skincare services',
        'icon': Icons.spa_outlined,
      },
      {
        'name': 'Spa',
        'description': 'Spa and grooming services',
        'icon': Icons.self_improvement,
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFBF8),
        foregroundColor: brown,
        elevation: 0,
        title: const Text(
          'Explore Services',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(18),
        itemCount: services.length,
        itemBuilder: (context, index) {
          final service = services[index];

          return Card(
            color: Colors.white,
            elevation: 1,
            margin: const EdgeInsets.only(bottom: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(17),
              side: const BorderSide(color: blush),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(15),
              leading: CircleAvatar(
                radius: 27,
                backgroundColor: blush,
                child: Icon(
                  service['icon'] as IconData,
                  color: gold,
                  size: 27,
                ),
              ),
              title: Text(
                service['name'] as String,
                style: const TextStyle(
                  color: brown,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(
                  service['description'] as String,
                  style: const TextStyle(
                    color: Colors.brown,
                    fontSize: 12,
                  ),
                ),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: gold,
              ),
              onTap: () {
                onCategorySelected(service['name'] as String);
              },
            ),
          );
        },
      ),
    );
  }
}
