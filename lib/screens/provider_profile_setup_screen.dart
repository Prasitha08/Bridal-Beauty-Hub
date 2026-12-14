
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/auth_service.dart';
import 'login_screen.dart';
import 'provider_dashboard_screen.dart';
import 'provider_profile_screen.dart';
import 'provider_notifications_screen.dart';
import 'customer_orders_screen.dart';

class ProviderProfileSetupScreen extends StatefulWidget {
  const ProviderProfileSetupScreen({super.key});

  @override
  State<ProviderProfileSetupScreen> createState() =>
      _ProviderProfileSetupScreenState();
}

class _ProviderProfileSetupScreenState
    extends State<ProviderProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();

  final Color cream = const Color(0xFFFFFBF8);
  final Color blush = const Color(0xFFF6E9E5);
  final Color gold = const Color(0xFFB88767);
  final Color brown = const Color(0xFF493331);

  final nameController = TextEditingController();
  final businessController = TextEditingController();
  final phoneController = TextEditingController();
  final cityController = TextEditingController();
  final addressController = TextEditingController();
  final experienceController = TextEditingController();
  final descriptionController = TextEditingController();

  String providerType = 'Salon / Parlour';
  String district = 'Coimbatore';
  String bookingType = 'Request / Approval';

  final List<String> districts = [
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
    'Virudhunagar'
  ];

  final Map<String, TextEditingController> servicePrices = {
    'Bridal Makeup': TextEditingController(),
    'Engagement Makeup': TextEditingController(),
    'Reception Makeup': TextEditingController(),
    'Mehendi': TextEditingController(),
    'Nail Art': TextEditingController(),
    'Hair Styling': TextEditingController(),
    'Skincare': TextEditingController(),
    'Spa / Grooming': TextEditingController(),
  };

  final List<String> availabilityDays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday'
  ];

  final Set<String> selectedDays = {
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday'
  };

  final openingController =
      TextEditingController(text: '09:00 AM');

  final closingController =
      TextEditingController(text: '08:00 PM');

  bool isSaving = false;

  String get uid => FirebaseAuth.instance.currentUser!.uid;

  // LOGOUT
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

  // DRAWER NAVIGATION
  void openDrawerScreen(Widget screen) {
    Navigator.pop(context);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => screen,
      ),
    );
  }

  Widget drawerItem(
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

  Widget providerDrawer() {
    final user = FirebaseAuth.instance.currentUser;

    return Drawer(
      backgroundColor: cream,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 55, 20, 25),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  brown,
                  const Color(0xFF76514A),
                ],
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
                  user?.email ?? 'Beauty Provider',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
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
            Icons.dashboard_outlined,
            'Dashboard',
            () => openDrawerScreen(
              const ProviderDashboardScreen(),
            ),
          ),

          drawerItem(
            Icons.person_outline,
            'Provider Profile',
            () => openDrawerScreen(
              const ProviderProfileScreen(),
            ),
          ),

          drawerItem(
            Icons.shopping_bag_outlined,
            'Customer Orders',
            () => openDrawerScreen(
              const CustomerOrdersScreen(),
            ),
          ),

          drawerItem(
            Icons.notifications_none,
            'Notifications',
            () => openDrawerScreen(
              const ProviderNotificationsScreen(),
            ),
          ),

          const Spacer(),
          const Divider(),

          drawerItem(
            Icons.logout,
            'Logout',
            logout,
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    businessController.dispose();
    phoneController.dispose();
    cityController.dispose();
    addressController.dispose();
    experienceController.dispose();
    descriptionController.dispose();
    openingController.dispose();
    closingController.dispose();

    for (final controller in servicePrices.values) {
      controller.dispose();
    }

    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: brown,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // SAVE PROFILE TO FIRESTORE
  Future<void> submitProfile() async {
    if (isSaving) return;

    if (!_formKey.currentState!.validate()) {
      showMessage('Please fill in all required details.');
      return;
    }

    if (selectedDays.isEmpty) {
      showMessage('Please select at least one available day.');
      return;
    }

    final services = <Map<String, dynamic>>[];

    for (final entry in servicePrices.entries) {
      final priceText = entry.value.text.trim();

      if (priceText.isNotEmpty) {
        final price = double.tryParse(priceText);

        if (price == null || price <= 0) {
          showMessage('Enter a valid price for ${entry.key}.');
          return;
        }

        services.add({
          'serviceName': entry.key,
          'price': price,
        });
      }
    }

    if (services.isEmpty) {
      showMessage(
        'Please enter the price of at least one service.',
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      showMessage('Please login again.');
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final providerRef = FirebaseFirestore.instance
          .collection('providers')
          .doc(user.uid);

      final oldProfile = await providerRef.get();
      final oldData = oldProfile.data() ?? {};

      final existingStatus =
          oldData['approvalStatus'] ?? 'pending';

      await providerRef.set({
        'uid': user.uid,
        'name': nameController.text.trim(),
        'businessName': businessController.text.trim(),
        'providerType': providerType,
        'email': user.email ?? '',
        'phone': phoneController.text.trim(),
        'district': district,
        'city': cityController.text.trim(),
        'address': addressController.text.trim(),
        'experience': experienceController.text.trim(),
        'description': descriptionController.text.trim(),

        'photoUrl': '',
        'coverUrl': '',
        'portfolioUrls': [],

        'services': services,

        'availability': {
          'days': selectedDays.toList(),
          'openingTime': openingController.text.trim(),
          'closingTime': closingController.text.trim(),
        },

        'bookingType': bookingType,
        'approvalStatus': existingStatus,

        'updatedAt': FieldValue.serverTimestamp(),

        if (!oldProfile.exists)
          'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (!mounted) return;

      showMessage('Provider profile saved successfully!');

    } on FirebaseException catch (e) {
      showMessage(
        'Firebase error: ${e.message ?? e.code}',
      );
    } catch (e) {
      showMessage('Something went wrong: $e');
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  Widget sectionHeading(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(top: 25, bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: brown,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget inputField(
    String label,
    TextEditingController controller, {
    String? hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    bool required = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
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
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: gold,
              width: 1.5,
            ),
          ),
        ),
        validator: (value) {
          if (required &&
              (value == null || value.trim().isEmpty)) {
            return 'Please enter $label';
          }

          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: cream,

      // PROVIDER DRAWER
      drawer: providerDrawer(),

      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,
        iconTheme: IconThemeData(color: brown),
        title: Text(
          'Create Provider Profile',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 35),
          children: [
            // HEADER
            Container(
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
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Showcase Your Beauty Business',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Complete your profile to connect with brides across Tamil Nadu.',
                    style: TextStyle(
                      color: Colors.white70,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            // BUSINESS DETAILS
            sectionHeading(
              'Business Details',
              'Tell brides about your business',
            ),

            inputField(
              'Business / Artist Name',
              businessController,
            ),

            DropdownButtonFormField<String>(
              value: providerType,
              decoration: const InputDecoration(
                labelText: 'Provider Type',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Salon / Parlour',
                  child: Text('Salon / Parlour'),
                ),
                DropdownMenuItem(
                  value: 'Individual Beauty Artist',
                  child: Text('Individual Beauty Artist'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    providerType = value;
                  });
                }
              },
            ),

            // PERSONAL DETAILS
            sectionHeading(
              'Personal Details',
              'Your contact information',
            ),

            inputField(
              'Your Name',
              nameController,
            ),

            TextFormField(
              initialValue: user?.email ?? '',
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Registered Email',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),

            inputField(
              'Phone Number',
              phoneController,
              keyboardType: TextInputType.phone,
            ),

            // LOCATION
            sectionHeading(
              'Location',
              'Where can brides find you?',
            ),

            DropdownButtonFormField<String>(
              value: district,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Tamil Nadu District',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
              items: districts.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    district = value;
                  });
                }
              },
            ),

            const SizedBox(height: 13),

            inputField(
              'City / Town',
              cityController,
            ),

            inputField(
              'Full Address',
              addressController,
              maxLines: 3,
            ),

            // PROFESSIONAL INFORMATION
            sectionHeading(
              'Professional Information',
              'Share your experience',
            ),

            inputField(
              'Years of Experience',
              experienceController,
              keyboardType: TextInputType.number,
            ),

            inputField(
              'About Your Business',
              descriptionController,
              maxLines: 4,
              hint: 'Describe your skills and services...',
            ),

            // PHOTOS
            sectionHeading(
              'Photos & Portfolio',
              'Image upload will be available soon',
            ),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: blush,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.image_outlined,
                    size: 35,
                    color: gold,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Photo and portfolio uploads are temporarily disabled. You can complete your profile without images.',
                      style: TextStyle(
                        color: Color(0xFF493331),
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // SERVICES
            sectionHeading(
              'Services & Prices',
              'Enter prices in Indian Rupees',
            ),

            ...servicePrices.entries.map((entry) {
              return inputField(
                '${entry.key} Price (₹)',
                entry.value,
                required: false,
                keyboardType:
                    const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                hint: 'Leave empty if not offered',
              );
            }),

            // AVAILABILITY
            sectionHeading(
              'Availability',
              'Choose your working days and hours',
            ),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: availabilityDays.map((day) {
                final selected = selectedDays.contains(day);

                return FilterChip(
                  label: Text(day),
                  selected: selected,
                  selectedColor: blush,
                  onSelected: (value) {
                    setState(() {
                      if (value) {
                        selectedDays.add(day);
                      } else {
                        selectedDays.remove(day);
                      }
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 15),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: inputField(
                    'Opening Time',
                    openingController,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: inputField(
                    'Closing Time',
                    closingController,
                  ),
                ),
              ],
            ),

            // BOOKING PREFERENCE
            sectionHeading(
              'Booking Preference',
              'How should brides book you?',
            ),

            RadioListTile<String>(
              value: 'Instant Booking',
              groupValue: bookingType,
              activeColor: gold,
              title: const Text('Instant Booking'),
              subtitle: const Text(
                'Brides can book directly',
              ),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    bookingType = value;
                  });
                }
              },
            ),

            RadioListTile<String>(
              value: 'Request / Approval',
              groupValue: bookingType,
              activeColor: gold,
              title: const Text('Request / Approval'),
              subtitle: const Text(
                'You confirm each booking request',
              ),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    bookingType = value;
                  });
                }
              },
            ),

            const SizedBox(height: 22),

            // SUBMIT
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: isSaving ? null : submitProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: brown,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: isSaving
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text(
                        'SUBMIT PROFILE',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Your profile will be reviewed by our admin team before it becomes visible to brides.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
