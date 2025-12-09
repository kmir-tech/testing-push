import 'package:flutter/material.dart';
import 'package:event_hall/PaymentPage.dart';
import 'package:event_hall/services/databaseservice.dart';
import 'package:event_hall/Json models/bookings.dart';

class BookingPage extends StatefulWidget {
  final Map<String, dynamic>? selectedPackageData;

  BookingPage({this.selectedPackageData});

  @override
  _BookingPageState createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for input fields
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController paxController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController timeController = TextEditingController();
  final TextEditingController bookingDateController = TextEditingController();
  final TextEditingController bookingTimeController = TextEditingController();

  // Package info
  String selectedPackage = 'None';
  double packagePrice = 0.0;
  String packageImage = '';

  // Special requests
  bool speakerRequired = false;
  bool decorationsRequired = false;

  @override
  void initState() {
    super.initState();
    if (widget.selectedPackageData != null) {
      selectedPackage = widget.selectedPackageData!['title'];
      packagePrice = widget.selectedPackageData!['price'];
      packageImage = widget.selectedPackageData!['image'];
    }
  }

  // Event date picker
  Future<void> _selectEventDate(BuildContext context) async {
    DateTime selectedDate = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        dateController.text = "${picked.year}-${picked.month}-${picked.day}";
      });
    }
  }

  // Event time picker
  Future<void> _selectEventTime(BuildContext context) async {
    TimeOfDay selectedTime = TimeOfDay.now();
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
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
      appBar: AppBar(
        title: Text('Booking Page'),
        backgroundColor: Color.fromARGB(255, 213, 180, 255),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Name & Phone
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Name',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) =>
                          value!.isEmpty ? 'Enter your name' : null,
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: phoneController,
                      decoration: InputDecoration(
                        labelText: 'Phone',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      keyboardType: TextInputType.phone,
                      validator: (value) =>
                          value!.isEmpty ? 'Enter your phone number' : null,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 15),

              // Email & Location
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: emailController,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) =>
                          value!.isEmpty ? 'Enter your email' : null,
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: locationController,
                      decoration: InputDecoration(
                        labelText: 'Event Location',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) =>
                          value!.isEmpty ? 'Enter event location' : null,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 15),

              // Pax
              TextFormField(
                controller: paxController,
                decoration: InputDecoration(
                  labelText: 'Number of People',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value!.isEmpty) return 'Enter number of people';
                  int pax = int.tryParse(value) ?? 0;
                  if (pax < 1) return 'Enter a valid number of people';
                  return null;
                },
              ),
              SizedBox(height: 15),

              // Event Date & Time
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: dateController,
                      decoration: InputDecoration(
                        labelText: 'Event Date',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(Icons.calendar_today),
                          onPressed: () => _selectEventDate(context),
                        ),
                      ),
                      validator: (value) =>
                          value!.isEmpty ? 'Select event date' : null,
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: timeController,
                      decoration: InputDecoration(
                        labelText: 'Event Time',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(Icons.access_time),
                          onPressed: () => _selectEventTime(context),
                        ),
                      ),
                      validator: (value) =>
                          value!.isEmpty ? 'Select event time' : null,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 15),

              // Package selection info
              if (selectedPackage != 'None') ...[
                Text(
                  'Selected Package: $selectedPackage',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text('Price: RM ${packagePrice.toStringAsFixed(2)}'),
                SizedBox(height: 10),
              ],

              // Special requests
              CheckboxListTile(
                title: Text('Speaker Required'),
                value: speakerRequired,
                onChanged: (value) {
                  setState(() {
                    speakerRequired = value!;
                  });
                },
              ),
              CheckboxListTile(
                title: Text('Decorations Required'),
                value: decorationsRequired,
                onChanged: (value) {
                  setState(() {
                    decorationsRequired = value!;
                  });
                },
              ),

              SizedBox(height: 20),

              // Submit button
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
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

                    final dbService = DatabaseService();
                    await dbService.createBooking(booking);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PaymentPage(
                          packagename: selectedPackage,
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
                child: Text('Submit Booking'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
