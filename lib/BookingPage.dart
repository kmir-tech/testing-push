import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:event_hall/PaymentPage.dart';
import 'package:event_hall/services/databaseservice.dart';
import 'package:event_hall/Json models/bookings.dart';
import 'theme/app_theme.dart';
import 'widgets/app_widgets.dart';

class BookingPage extends StatefulWidget {
  final Map<String, dynamic>? selectedPackageData;

  const BookingPage({super.key, this.selectedPackageData});

  @override
  _BookingPageState createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController paxController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController timeController = TextEditingController();
  final TextEditingController bookingDateController = TextEditingController();
  final TextEditingController bookingTimeController = TextEditingController();

  String selectedPackage = 'None';
  double packagePrice = 0.0;
  String packageImage = '';

  bool speakerRequired = false;
  bool decorationsRequired = false;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.selectedPackageData != null) {
      selectedPackage = widget.selectedPackageData!['title'] ?? 'Unknown Package';
      packagePrice = widget.selectedPackageData!['price'] ?? 0.0;
      packageImage = widget.selectedPackageData!['image'] ?? '';
    }
  }

  Future<void> _selectEventDate(BuildContext context) async {
    DateTime selectedDate = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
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
    TimeOfDay selectedTime = TimeOfDay.now();
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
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
        title: const Text('Book Your Event'),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Selected Package Card
            if (selectedPackage != 'None')
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.celebration,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            selectedPackage,
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'RM ${packagePrice.toStringAsFixed(2)} per person',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // Personal Information Section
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
                    hintText: 'Enter your full name',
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
                          hintText: 'Phone number',
                          prefixIcon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                          validator: (value) => value!.isEmpty
                              ? 'Enter phone number'
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextField(
                          controller: emailController,
                          labelText: 'Email',
                          hintText: 'Email address',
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
                    hintText: 'Where will the event be held?',
                    prefixIcon: Icons.location_on_outlined,
                    validator: (value) =>
                        value!.isEmpty ? 'Enter event location' : null,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: paxController,
                    labelText: 'Number of Guests',
                    hintText: 'How many people?',
                    prefixIcon: Icons.groups_outlined,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value!.isEmpty) return 'Enter number of guests';
                      int pax = int.tryParse(value) ?? 0;
                      if (pax < 1) return 'Enter a valid number';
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
                          hintText: 'Select date',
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
                          hintText: 'Select time',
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
            const SizedBox(height: 24),

            // Add-ons Section
            SectionHeader(
              title: 'Add-ons',
              icon: Icons.add_circle_outline,
            ),
            AppCard(
              child: Column(
                children: [
                  _buildAddOnTile(
                    title: 'Speaker System',
                    subtitle: 'Professional audio equipment',
                    icon: Icons.speaker_outlined,
                    value: speakerRequired,
                    onChanged: (value) {
                      setState(() {
                        speakerRequired = value!;
                      });
                    },
                  ),
                  Divider(color: AppColors.border, height: 1),
                  _buildAddOnTile(
                    title: 'Decorations',
                    subtitle: 'Elegant event decorations',
                    icon: Icons.auto_awesome_outlined,
                    value: decorationsRequired,
                    onChanged: (value) {
                      setState(() {
                        decorationsRequired = value!;
                      });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Submit Button
            AppButton(
              text: 'Continue to Payment',
              icon: Icons.payment,
              isLoading: isSubmitting,
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  setState(() {
                    isSubmitting = true;
                  });

                  final dbService = DatabaseService();
                  
                  // NFR3: Check for double booking
                  final isBooked = await dbService.isDateTimeBooked(
                    eventDate: dateController.text,
                    eventTime: timeController.text,
                  );

                  if (isBooked) {
                    setState(() {
                      isSubmitting = false;
                    });
                    if (!mounted) return;
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Row(
                          children: [
                            Icon(Icons.warning_amber_rounded, color: AppColors.error),
                            const SizedBox(width: 8),
                            const Text('Slot Unavailable'),
                          ],
                        ),
                        content: const Text(
                          'This date and time is already booked. Please select a different slot.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('OK'),
                          ),
                        ],
                      ),
                    );
                    return;
                  }

                  DateTime now = DateTime.now();
                  bookingDateController.text =
                      "${now.year}-${now.month}-${now.day}";
                  bookingTimeController.text =
                      "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

                  Booking booking = Booking(
                    name: nameController.text,
                    phone: int.parse(phoneController.text),
                    email: emailController.text,
                    location: locationController.text,
                    pax: int.parse(paxController.text),
                    eventdate: dateController.text,
                    eventtime: timeController.text,
                    selectedPackage: selectedPackage,
                    packagePrice: packagePrice,
                    userid: 1,
                    totalprice: packagePrice * int.parse(paxController.text),
                  );

                  await dbService.createBooking(booking);

                  setState(() {
                    isSubmitting = false;
                  });

                  if (!mounted) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PaymentPage(
                        packagename: selectedPackage,
                        packageId:
                            widget.selectedPackageData?['packageId'] ?? 0,
                        selectedPackage: selectedPackage,
                        pax: int.parse(paxController.text),
                        price: packagePrice,
                        name: nameController.text,
                        phone: phoneController.text,
                        email: emailController.text,
                        location: locationController.text,
                        eventdate: dateController.text,
                        eventtime: timeController.text,
                        bookingdate: bookingDateController.text,
                        bookingtime: bookingTimeController.text,
                      ),
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildAddOnTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: value
              ? AppColors.primary.withOpacity(0.1)
              : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          color: value ? AppColors.primary : AppColors.textSecondary,
        ),
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.poppins(
          fontSize: 12,
          color: AppColors.textSecondary,
        ),
      ),
      trailing: Checkbox(
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }
}
