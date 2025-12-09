class Booking {
  final int? bookingid; // Booking ID, primary key
  final int userid; // Foreign key for the user making the booking
  final String name;
  final int phone;
  final String email;
  final String location;
  final int pax; // Number of people for the booking
  final String eventtime;
  final String eventdate;
  final String selectedPackage;
  final double packagePrice;
  double totalprice; // Total price for the booking

  // Constructor
  Booking({
    this.bookingid,
    required this.userid,
    required this.name,
    required this.phone,
    required this.email,
    required this.pax,
    required this.eventtime,
    required this.eventdate,
    required this.location,
    required this.selectedPackage,
    required this.packagePrice,
    required this.totalprice,
  });

  // Method to convert a Booking object to a Map
  Map<String, dynamic> toMap() {
    return {
        'bookingid': bookingid, // Converts 'id' to 'id'
        'userid': userid, // Converts 'userid' to 'userid'
        'name': name, // Converts 'name' to 'name'
        'phone': phone, // Converts 'phone' to 'phone'
        'email': email, // Converts 'email' to 'email'
        'location': location, // Converts 'location' to 'location'
        'pax': pax, // Converts 'capacity' to 'capacity'
        'eventtime': eventtime, // Converts 'eventtime' to 'eventtime'
        'eventdate': eventdate, // Converts 'eventdate' to 'eventdate'
        'selectedPackage': selectedPackage, // Converts 'selectedPackage' to 'selectedPackage'
        'packagePrice': packagePrice, // Converts 'packagePrice' to 'packagePrice'
        'totalprice': totalprice, // Converts 'totalprice' to 'totalprice'
      };
  }


  // Factory method to create a Booking object from a Map
  factory Booking.fromMap(Map<String, dynamic> map) {
    return Booking(
        bookingid: map['bookingid'], // Maps 'id' to 'id'
        userid: map['userid'], // Maps 'userid' to 'userid'
        name: map['name'], // Maps 'name' to 'name'
        phone: map['phone'], // Maps 'phone' to 'phone'
        email: map['email'], // Maps 'email' to 'email'
        location: map['location'], // Maps 'location' to 'location'
        pax: map['pax'], // Maps 'capacity' to 'capacity'
        eventtime: map['eventtime'], // Maps 'eventtime' to 'eventtime'
        eventdate: map['eventdate'], // Maps 'eventdate' to 'eventdate'
        selectedPackage: map['selectedPackage'], // Maps 'selectedPackage' to 'selectedPackage'
        packagePrice: map['packagePrice'], // Maps 'packagePrice' to 'packagePrice'
        totalprice: map['totalprice'], // Maps 'totalprice' to 'totalprice'
      );
  }

}

