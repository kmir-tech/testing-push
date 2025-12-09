import 'package:event_hall/BookingPage.dart';
import 'package:flutter/material.dart';

class PackageSelectionPage extends StatelessWidget {
  // Optional: selectedPackage when returning to BookingPage
  final Map<String, dynamic>? selectedPackage;

  PackageSelectionPage({this.selectedPackage});

  final List<Map<String, dynamic>> packages = [
    {
      'title': 'Basic Package',
      'price': 500.0,
      'image': 'assets/basic_package.jpg',
      'details': {
        'people': 100,
        'eventType': ['Birthday', 'Casual Party'],
        'additional': ['Food'],
      },
    },
    {
      'title': 'Standard Package',
      'price': 1000.0,
      'image': 'assets/standard_package.png',
      'details': {
        'people': 200,
        'eventType': ['Wedding', 'Corporate Event'],
        'additional': ['Food', 'Flower Bouquet'],
      },
    },
    {
      'title': 'Premium Package',
      'price': 1500.0,
      'image': 'assets/premium_package.jpeg',
      'details': {
        'people': 300,
        'eventType': ['Luxury Wedding', 'Gala Dinner'],
        'additional': ['Food', 'Flower Bouquet', 'Decor'],
      },
    },
  ];

  void showPackageDetails(BuildContext context, Map<String, dynamic> package) {
    showDialog(
      context: context,
      builder: (context) {
        final details = package['details'];
        return AlertDialog(
          title: Text(package['title']),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Price: RM ${package['price'].toStringAsFixed(2)}'),
              SizedBox(height: 8),
              Text('Number of People: ${details['people']}'),
              SizedBox(height: 8),
              Text('Event Types: ${details['eventType'].join(', ')}'),
              SizedBox(height: 8),
              Text('Additional Packages: ${details['additional'].join(', ')}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Close'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // close dialog
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        BookingPage(selectedPackageData: package),
                  ),
                );
              },
              child: Text('Select Package'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color.fromARGB(255, 182, 136, 207),
                foregroundColor: Colors.black,
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Select Package'),
        backgroundColor: Color.fromARGB(255, 187, 110, 242),
      ),
      body: ListView(
        children: packages.map((package) {
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: GestureDetector(
              onTap: () => showPackageDetails(context, package),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(15),
                        topRight: Radius.circular(15),
                      ),
                      child: Image.asset(
                        package['image'],
                        width: double.infinity,
                        height: 200,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        package['title'],
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text(
                        'RM ${package['price'].toStringAsFixed(2)}',
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                    ),
                    SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
