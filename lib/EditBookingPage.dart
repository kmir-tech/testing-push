import 'package:event_hall/Json%20models/bookings.dart';
import 'package:flutter/material.dart';
import 'package:event_hall/services/DatabaseService.dart';
class EditBookingPage extends StatefulWidget {
  final Map<String, dynamic> bookingData; // Booking data passed to the page

  const EditBookingPage({Key? key, required this.bookingData}) : super(key: key);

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
  late TextEditingController eventDateController;
  late TextEditingController eventTimeController;
  late TextEditingController packageController;

  String selectedPackage = 'None';
  double packagePrice = 0.0;
  String packageImage = '';

    Future<void> _selectEventTime(BuildContext context) async {
    TimeOfDay selectedTime = TimeOfDay.now();
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );
    if (picked != null && picked != selectedTime) {
      setState(() {
        timeController.text = "${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}";
      });
    }
  }


  @override
  void initState() {
    super.initState();
    // Initialize controllers with booking data
    nameController = TextEditingController(text: widget.bookingData['name']);
    phoneController = TextEditingController(text: widget.bookingData['phone'].toString());
    emailController = TextEditingController(text: widget.bookingData['email']);
    locationController = TextEditingController(text: widget.bookingData['location']);
    paxController = TextEditingController(text: widget.bookingData['pax'].toString());
    dateController = TextEditingController(text: widget.bookingData['eventDate']);
    timeController = TextEditingController(text: widget.bookingData['eventTime']);
    eventDateController = TextEditingController(text: widget.bookingData['bookingDate']);
    eventTimeController = TextEditingController(text: widget.bookingData['bookingTime']);
    selectedPackage = widget.bookingData['packageName'] ?? 'None';
    packagePrice = widget.bookingData['packagePrice'] ?? 0.0;
    packageImage = widget.bookingData['packageImage'] ?? '';
  }

  @override
  void dispose() {
    // Dispose controllers
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    locationController.dispose();
    paxController.dispose();
    dateController.dispose();
    timeController.dispose();
    eventDateController.dispose();
    eventTimeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Booking'),
        backgroundColor: Color.fromARGB(255, 213, 180, 255),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Name input
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
                validator: (value) =>
                    value!.isEmpty ? 'Please enter your name' : null,
              ),
              SizedBox(height: 15),
              // Phone input
              TextFormField(
                controller: phoneController,
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
                validator: (value) =>
                    value!.isEmpty ? 'Please enter your phone number' : null,
              ),
              SizedBox(height: 15),
              // Email input
              TextFormField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
                validator: (value) =>
                    value!.isEmpty ? 'Please enter your email' : null,
              ),
              SizedBox(height: 15),
              // Event Location input
              TextFormField(
                controller: locationController,
                decoration: InputDecoration(
                  labelText: 'Event Location',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
                validator: (value) => value!.isEmpty
                    ? 'Please enter the event location'
                    : null,
              ),
              SizedBox(height: 15),
              // Pax input
              TextFormField(
                controller: paxController,
                decoration: InputDecoration(
                  labelText: 'Number of People',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value!.isEmpty) return 'Please enter the number of people';
                  int pax = int.parse(value);
                  if (pax < 500 || pax > 1800) {
                    return 'Please enter a number between 500 and 1800';
                  }
                  return null;
                },
              ),
              SizedBox(height: 15),
              // Date of Event input
              TextFormField(
                controller: dateController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Event Date',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                onTap: () async {
                  DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100),
                  );
                  if (pickedDate != null) {
                    setState(() {
                      dateController.text =
                          "${pickedDate.year}-${pickedDate.month}-${pickedDate.day}";
                    });
                  }
                },
                validator: (value) =>
                    value!.isEmpty ? 'Please select the event date' : null,
              ),
                            const SizedBox(height: 15),

              // Event Time input
              TextFormField(
                controller: timeController,
                decoration: InputDecoration(
                  labelText: 'Event Time',
                  filled: true,
                  fillColor: const Color.fromARGB(255, 186, 102, 255), // Darker background
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(Icons.access_time),
                    onPressed: () => _selectEventTime(context),
                  ),
                ),
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please select an event time';
                  }
                  return null;
                },
              ),

              SizedBox(height: 20),
              // Submit button
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    // Return the updated booking data
                    final updatedBooking = Booking(
                      userid: widget.bookingData['userid'],
                      name: nameController.text,
                      phone: int.parse(phoneController.text),
                      email: emailController.text,
                      location: locationController.text,
                      pax: int.parse(paxController.text),
                      eventdate : dateController.text,
                      eventtime : timeController.text,
                      selectedPackage : selectedPackage,
                      packagePrice : packagePrice,
                      totalprice: packagePrice * int.parse(paxController.text),
                    );

                    try {
                        // Step 4: Save the booking to the database
                        final dbService = DatabaseService();
                        await dbService.updateBooking(updatedBooking);

                    Navigator.pop(context, updatedBooking);

                    } catch (e) {
                        // Step 6: Handle any errors during the booking process
                        print("Error creating booking: $e");
                      }
                    } else {
                      print("Validation failed.");
                    }
                  },
                child: Text('Save Changes'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 15, horizontal: 30),
                  textStyle:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
