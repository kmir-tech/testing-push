import 'package:flutter/material.dart';
import 'package:event_hall/FeedbackPage.dart';

class PaymentPage extends StatefulWidget {
  final String packagename;
  final int packageId; // <-- Add packageId here
  final int pax;
  final double price;
  final String name;
  final String phone;
  final String email;
  final String location;
  final String eventdate;
  final String eventtime;
  final String bookingdate;
  final String bookingtime;
  final String selectedPackage;

  PaymentPage({
    required this.packagename,
    required this.packageId, // <-- required parameter
    required this.pax,
    required this.price,
    required this.name,
    required this.phone,
    required this.email,
    required this.location,
    required this.eventdate,
    required this.eventtime,
    required this.bookingdate,
    required this.bookingtime,
    required this.selectedPackage,
  });

  @override
  _PaymentPageState createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final TextEditingController _discountCodeController = TextEditingController();
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();

  bool _isDiscountApplied = false;
  double _totalPrice = 0.0;
  String selectedPaymentMethod = 'Credit/Debit Card';

  final Map<String, double> validDiscountCodes = {
    'marryrightnow10': 0.10,
  };

  @override
  void initState() {
    super.initState();
    _calculateTotal();
  }

  void _calculateTotal() {
    setState(() {
      _totalPrice = widget.price * widget.pax;
      if (_isDiscountApplied) {
        _totalPrice *= 0.9; // Apply 10% discount
      }
    });
  }

  void _applyDiscount(String discountCode) {
    if (discountCode.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Please enter a discount code!'),
        backgroundColor: Colors.red,
      ));
      return;
    }

    if (validDiscountCodes.containsKey(discountCode.trim().toLowerCase())) {
      setState(() {
        _isDiscountApplied = true;
      });
      _calculateTotal();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Discount applied successfully!'),
        backgroundColor: Colors.green,
      ));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Invalid discount code!'),
        backgroundColor: Colors.red,
      ));
    }
  }

  Widget _buildPaymentFields() {
    switch (selectedPaymentMethod) {
      case 'Credit/Debit Card':
        return Column(
          children: [
            TextField(
              controller: _cardNumberController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Card Number',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _expiryController,
                    decoration: InputDecoration(
                      labelText: 'Expiry (MM/YY)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _cvvController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'CVV',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      case 'Bank Transfer':
        return Card(
          color: Colors.grey[100],
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text(
                  'Bank Transfer Details',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                Text('Bank: Maybank'),
                Text('Account Name: Event Hall Sdn Bhd'),
                Text('Account Number: 1234-5678-9012'),
              ],
            ),
          ),
        );
      case 'E-Wallet':
        return Column(
          children: [
            Text(
              'Scan the QR code to pay via E-Wallet',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 10),
            Image.asset(
              'assets/ewallet_qr.jpg',
              width: 150,
              height: 150,
            ),
          ],
        );
      default:
        return Container();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Payment Page'),
        backgroundColor: Color.fromARGB(255, 213, 180, 255),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Booking Summary Card
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
              elevation: 5,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Booking Summary',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    Divider(color: Colors.grey),
                    Text('Package: ${widget.packagename}'),
                    Text('Number of People: ${widget.pax}'),
                    Text(
                        'Price per Person: RM ${widget.price.toStringAsFixed(2)}'),
                    SizedBox(height: 10),
                    Text('Customer: ${widget.name}'),
                    Text('Phone: ${widget.phone}'),
                    Text('Email: ${widget.email}'),
                    Text('Location: ${widget.location}'),
                    Text('Event Date: ${widget.eventdate}'),
                    Text('Event Time: ${widget.eventtime}'),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),

            // Discount code
            TextField(
              controller: _discountCodeController,
              decoration: InputDecoration(
                labelText: 'Enter Discount Code',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                _applyDiscount(_discountCodeController.text);
              },
              child: Text('Apply Discount'),
            ),
            SizedBox(height: 20),

            // Total Price
            Text(
              'Total Payment: RM ${_totalPrice.toStringAsFixed(2)}',
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue),
            ),
            SizedBox(height: 20),

            // Payment Method Selection
            Text(
              'Select Payment Method',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            DropdownButton<String>(
              value: selectedPaymentMethod,
              isExpanded: true,
              items: <String>[
                'Credit/Debit Card',
                'Bank Transfer',
                'E-Wallet',
              ].map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedPaymentMethod = value!;
                });
              },
            ),
            SizedBox(height: 20),

            // Conditional payment fields
            _buildPaymentFields(),
            SizedBox(height: 40),

            // Confirm Button
            Center(
              child: ElevatedButton(
                onPressed: () {
                  // Pass packageId to FeedbackPage
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => FeedbackPage(
                        packageId: widget.packageId, // <-- required argument
                      ),
                    ),
                  );
                },
                child: Text('Confirm Payment'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromARGB(255, 0, 141, 9),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 15, horizontal: 30),
                  textStyle:
                      TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
