import 'package:event_hall/Json%20models/bookings.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:event_hall/services/DatabaseService.dart';
import 'theme/app_theme.dart';
import 'widgets/app_widgets.dart';

class EditBookingPage extends StatefulWidget {
  final Map<String, dynamic> bookingData;

  const EditBookingPage({super.key, required this.bookingData});

  @override
  _EditBookingPageState createState() => _EditBookingPageState();
}

class _EditBookingPageState extends State<EditBookingPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController nameController;
  late TextEditingController phoneController;
  late TextEditingController emailController;
  late TextEditingController locationController;
  late TextEditingController paxController;
  late TextEditingController dateController;
  late TextEditingController timeController;

  String selectedPackage = 'None';
  double packagePrice = 0.0;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.bookingData['name']);
    phoneController =
        TextEditingController(text: widget.bookingData['phone'].toString());
    emailController = TextEditingController(text: widget.bookingData['email']);
    locationController =
        TextEditingController(text: widget.bookingData['location']);
    paxController =
        TextEditingController(text: widget.bookingData['pax'].toString());
    dateController =
        TextEditingController(text: widget.bookingData['eventDate']);
    timeController =
        TextEditingController(text: widget.bookingData['eventTime']);
    selectedPackage = widget.bookingData['packageName'] ?? 'None';
    packagePrice = widget.bookingData['packagePrice'] ?? 0.0;
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    locationController.dispose();
    paxController.dispose();
    dateController.dispose();
    timeController.dispose();
    super.dispose();
  }

  Future<void> _selectEventDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.surface,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        dateController.text =
            "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  Future<void> _selectEventTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.surface,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        timeController.text =
            "${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Edit Booking'),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Info Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.accent.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: AppColors.accent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Update your booking details below',
                      style: GoogleFonts.poppins(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Personal Info Section
            SectionHeader(
              title: 'Personal Information',
              icon: Icons.person_outline,
            ),
            AppCard(
              child: Column(
                children: [
                  AppTextField(
                    controller: nameController,
                    labelText: 'Full Name',
                    prefixIcon: Icons.person_outline,
                    validator: (value) =>
                        value!.isEmpty ? 'Please enter your name' : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: phoneController,
                          labelText: 'Phone',
                          prefixIcon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                          validator: (value) =>
                              value!.isEmpty ? 'Enter phone' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextField(
                          controller: emailController,
                          labelText: 'Email',
                          prefixIcon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) =>
                              value!.isEmpty ? 'Enter email' : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Event Details Section
            SectionHeader(
              title: 'Event Details',
              icon: Icons.event_outlined,
            ),
            AppCard(
              child: Column(
                children: [
                  AppTextField(
                    controller: locationController,
                    labelText: 'Event Location',
                    prefixIcon: Icons.location_on_outlined,
                    validator: (value) =>
                        value!.isEmpty ? 'Enter location' : null,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: paxController,
                    labelText: 'Number of Guests',
                    prefixIcon: Icons.groups_outlined,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value!.isEmpty) return 'Enter number of guests';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: dateController,
                          labelText: 'Event Date',
                          prefixIcon: Icons.calendar_today_outlined,
                          readOnly: true,
                          onTap: () => _selectEventDate(context),
                          validator: (value) =>
                              value!.isEmpty ? 'Select date' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextField(
                          controller: timeController,
                          labelText: 'Event Time',
                          prefixIcon: Icons.access_time_outlined,
                          readOnly: true,
                          onTap: () => _selectEventTime(context),
                          validator: (value) =>
                              value!.isEmpty ? 'Select time' : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Save Button
            AppButton(
              text: 'Save Changes',
              icon: Icons.check,
              isLoading: isSaving,
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  setState(() {
                    isSaving = true;
                  });

                  final updatedBooking = Booking(
                    userid: widget.bookingData['userid'],
                    name: nameController.text,
                    phone: int.parse(phoneController.text),
                    email: emailController.text,
                    location: locationController.text,
                    pax: int.parse(paxController.text),
                    eventdate: dateController.text,
                    eventtime: timeController.text,
                    selectedPackage: selectedPackage,
                    packagePrice: packagePrice,
                    totalprice: packagePrice * int.parse(paxController.text),
                  );

                  try {
                    final dbService = DatabaseService();
                    await dbService.updateBooking(updatedBooking);
                    if (!mounted) return;
                    Navigator.pop(context, updatedBooking);
                  } catch (e) {
                    setState(() {
                      isSaving = false;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error saving changes: $e'),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  }
                }
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
