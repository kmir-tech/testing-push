import 'package:event_hall/services/databaseservice.dart';
import 'package:flutter/material.dart';
import 'package:event_hall/EditBookingPage.dart';
import 'package:event_hall/Json models/bookings.dart';

class BookingHistoryPage extends StatefulWidget {
  @override
  _BookingHistoryPageState createState() => _BookingHistoryPageState();
}

class _BookingHistoryPageState extends State<BookingHistoryPage> {
  // Mock booking data (replace this with real data from your backend or database)
  List<Booking> bookingList = [];

  @override
  void initState() {
    super.initState();
    _fetchBookings();
  }

  void _fetchBookings() async {
    final dbService = DatabaseService();
    final bookings = await dbService.loadBookings();
    setState(() {
      bookingList = bookings;
    });
  }

  // Add the _updateBooking method here
  void _updateBooking(int index, Booking updatedBooking) async {
    final dbService = DatabaseService(); // Initialize the database service
    await dbService.updateBooking(updatedBooking); // Update the booking in the database
    setState(() {
      bookingList[index] = updatedBooking; // Update the booking list for display
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Booking History"),
        backgroundColor: Color.fromARGB(255, 213, 180, 255),
      ),
      body: ListView.builder(
        itemCount: bookingList.length,
        itemBuilder: (context, index) {
          final booking = bookingList[index];
          return Card(
            margin: EdgeInsets.all(10),
            child: ListTile(
              title: Text("${booking.name} "),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Event Date: ${booking.eventdate} at ${booking.eventtime}"),
                  Text("Location: ${booking.location}"),
                  Text("Pax: ${booking.pax}"),
                  Text("Total Price: RM ${booking.packagePrice.toStringAsFixed(2)}"),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
              children: [
              IconButton(
                icon: Icon(Icons.edit),
                onPressed: () async {

                  final bookingDataMap = booking.toMap();

                  // Navigate to EditPage and wait for updated booking
                  final updatedBooking = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EditBookingPage(
                        bookingData: bookingDataMap,
                      ),
                    ),
                  );
                  // If a booking was updated, update the list
                  if (updatedBooking != null) {
                    _updateBooking(index, updatedBooking);
                  }
                },
              ),
              IconButton(
                icon: Icon(Icons.delete),
                onPressed: () async {
                  // Confirm the deletion
                  bool? confirmDelete = await showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: Text("Delete Booking"),
                        content: Text("Are you sure you want to delete this booking?"),
                        actions: <Widget>[
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop(true); // User confirmed deletion
                            },
                            child: Text("Yes"),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop(false); // User canceled deletion
                                      },
                            child: Text("No"),
                          ),
                        ],
                      );
                    },
                  );
                  if (confirmDelete == true) {
                    final dbService = DatabaseService();
                    await dbService.deleteBookings(booking.bookingid!);

                    setState(() {
                      bookingList.removeAt(index);
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Booking deleted successfully!')),
        );
                  }
                },
              ),
              ],             
              ),
            )
          );
        },
      ),
    );
  }
}
