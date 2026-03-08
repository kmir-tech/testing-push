import 'package:path/path.dart';
import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:event_hall/Json models/bookings.dart';
import 'package:event_hall/Json models/package.dart';

class DatabaseService {
  final String databaseName = 'hallco.db';

  // =========================
  // SQL TABLE DEFINITIONS
  // =========================
  final String usersTable = """
  CREATE TABLE users (
    userid INTEGER PRIMARY KEY AUTOINCREMENT,
    username TEXT,
    email TEXT UNIQUE NOT NULL,
    usrpassword TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'user'
  );
  """;

  final String bookingsTable = """
  CREATE TABLE bookings (
    bookingid INTEGER PRIMARY KEY AUTOINCREMENT,
    userid INTEGER NOT NULL,
    name TEXT NOT NULL,
    phone INTEGER NOT NULL,
    email TEXT NOT NULL,
    location TEXT NOT NULL,
    pax INTEGER NOT NULL,
    eventtime TEXT NOT NULL,
    eventdate TEXT NOT NULL,
    totalprice REAL NOT NULL,
    selectedPackage TEXT,
    packagePrice REAL,
    FOREIGN KEY (userid) REFERENCES users (userid) ON DELETE CASCADE
  );
  """;

  final String packagesTable = """
  CREATE TABLE packages (
    packageid INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    price REAL NOT NULL,
    description TEXT,
    image TEXT,
    details TEXT
  );
  """;

  final String reviewsTable = """
  CREATE TABLE IF NOT EXISTS reviews (
    reviewid INTEGER PRIMARY KEY AUTOINCREMENT,
    packageid INTEGER NOT NULL,
    username TEXT NOT NULL,
    rating REAL NOT NULL,
    comment TEXT,
    date TEXT NOT NULL,
    FOREIGN KEY (packageid) REFERENCES packages(packageid) ON DELETE CASCADE
  );
  """;

  // =========================
  // DATABASE INITIALIZATION
  // =========================
  Future<Database> _initDB() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, databaseName);

    return openDatabase(
      path,
      version: 6,
      onCreate: (db, version) async {
        await db.execute(usersTable);
        await db.execute(bookingsTable);
        await db.execute(packagesTable);
        await db.execute(reviewsTable);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE users ADD COLUMN role TEXT NOT NULL DEFAULT 'user'",
          );
        }
        if (oldVersion < 3) {
          await db.execute(packagesTable);
        }
        if (oldVersion < 4) {
          try {
            await db.execute("ALTER TABLE packages ADD COLUMN image TEXT");
          } catch (e) {}
          try {
            await db.execute("ALTER TABLE packages ADD COLUMN details TEXT");
          } catch (e) {}
        }
        if (oldVersion < 5) {
          await db.execute(reviewsTable);
        }
        if (oldVersion < 6) {
          try {
            await db.execute("ALTER TABLE users ADD COLUMN username TEXT");
          } catch (e) {
            print("Username column may already exist: $e");
          }
        }
      },
    );
  }

  // =========================
  // ADMIN CREATION (RUN ONCE)
  // =========================
  Future<void> createAdmin() async {
    final db = await _initDB();
    await db.insert(
        'users',
        {
          'email': 'admin@hallco.com',
          'usrpassword': 'admin123',
          'role': 'admin',
        },
        conflictAlgorithm: ConflictAlgorithm.ignore);
    
    // Create default packages if none exist
    await createDefaultPackages();
  }

  // =========================
  // CREATE DEFAULT PACKAGES
  // =========================
  Future<void> createDefaultPackages() async {
    final db = await _initDB();
    final existingPackages = await db.query('packages');
    
    if (existingPackages.isEmpty) {
      // Package 1: Basic Hall Package
      await db.insert('packages', {
        'name': 'Basic Hall Package',
        'price': 1500.0,
        'description': 'Perfect for small gatherings and intimate events',
        'image': 'assets/basic_package.jpg',
        'details': '{"people": 100, "eventType": ["Birthday", "Meeting", "Seminar"], "additional": ["Basic Sound System", "Standard Lighting", "50 Chairs", "5 Tables"]}',
      }, conflictAlgorithm: ConflictAlgorithm.ignore);

      // Package 2: Standard Hall Package  
      await db.insert('packages', {
        'name': 'Standard Hall Package',
        'price': 3500.0,
        'description': 'Ideal for weddings, corporate events and celebrations',
        'image': 'assets/standard_package.png',
        'details': '{"people": 300, "eventType": ["Wedding", "Corporate Event", "Anniversary", "Gala Dinner"], "additional": ["Professional Sound System", "LED Lighting", "150 Chairs", "20 Tables", "Stage Setup", "Basic Decoration"]}',
      }, conflictAlgorithm: ConflictAlgorithm.ignore);

      // Package 3: Premium Hall Package
      await db.insert('packages', {
        'name': 'Premium Hall Package',
        'price': 7500.0,
        'description': 'The ultimate luxury experience for grand events',
        'image': 'assets/premium_package.jpeg',
        'details': '{"people": 500, "eventType": ["Grand Wedding", "Gala Night", "Award Ceremony", "Concert", "Exhibition"], "additional": ["Premium Sound & DJ System", "Full LED & Laser Lighting", "300 Chairs", "50 Tables", "Grand Stage", "Luxury Decoration", "Red Carpet", "Photography Booth", "Catering Setup"]}',
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
      
      print("Default packages created successfully");
    }
  }

  // =========================
  // BOOKINGS CRUD
  // =========================
  Future<void> createBooking(Booking booking) async {
    final db = await _initDB();
    try {
      await db.insert('bookings', booking.toMap());
      print("Booking successfully inserted");
    } catch (e) {
      print("Error creating booking: $e");
      rethrow;
    }
  }

  Future<void> updateBooking(Booking booking) async {
    final db = await _initDB();
    await db.update(
      'bookings',
      booking.toMap(),
      where: 'bookingid = ?',
      whereArgs: [booking.bookingid],
    );
  }

  Future<void> deleteBookings(int bookingId) async {
    final db = await _initDB();
    await db.delete('bookings', where: 'bookingid = ?', whereArgs: [bookingId]);
  }

  Future<List<Booking>> getBookings() async {
    final db = await _initDB();
    final result = await db.query('bookings');
    return result.map((e) => Booking.fromMap(e)).toList();
  }

  Future<List<Booking>> getBookingsByUser(int userId) async {
    final db = await _initDB();
    final result = await db.query(
      'bookings',
      where: 'userid = ?',
      whereArgs: [userId],
    );
    return result.map((e) => Booking.fromMap(e)).toList();
  }

  Future<List<Booking>> loadBookings() async {
    final db = await _initDB();
    final List<Map<String, dynamic>> bookingMaps = await db.query('bookings');
    return bookingMaps.map((map) => Booking.fromMap(map)).toList();
  }

  // =========================
  // NFR3: DOUBLE BOOKING PREVENTION
  // =========================
  Future<bool> isDateTimeBooked({
    required String eventDate,
    required String eventTime,
    int? excludeBookingId,
  }) async {
    final db = await _initDB();
    final result = await db.query(
      'bookings',
      where: excludeBookingId != null 
          ? 'eventdate = ? AND eventtime = ? AND bookingid != ?'
          : 'eventdate = ? AND eventtime = ?',
      whereArgs: excludeBookingId != null 
          ? [eventDate, eventTime, excludeBookingId]
          : [eventDate, eventTime],
    );
    return result.isNotEmpty;
  }

  // =========================
  // USERS + BOOKINGS JOIN
  // =========================
  Future<List<Map<String, dynamic>>> getUsersWithBookings() async {
    final db = await _initDB();
    try {
      final List<Map<String, dynamic>> result = await db.rawQuery('''
        SELECT 
          users.userid AS userid,
          users.username AS username,
          users.email AS email,
          users.role AS role,
          bookings.bookingid AS bookingid,
          bookings.name AS name,
          bookings.phone AS phone,
          bookings.location AS location,
          bookings.pax AS pax,
          bookings.eventtime AS eventtime,
          bookings.eventdate AS eventdate,
          bookings.totalprice AS totalPrice,
          bookings.selectedPackage AS packageName,
          bookings.packagePrice AS packagePrice
        FROM users
        LEFT JOIN bookings ON users.userid = bookings.userid
        ORDER BY users.email ASC
      ''');
      return result;
    } catch (e) {
      print("Error fetching users with bookings: $e");
      throw Exception("Failed to fetch users with bookings");
    }
  }

  // =========================
  // DELETE USER
  // =========================
  Future<void> deleteUser(int userid) async {
    final db = await _initDB();
    try {
      await db.delete('users', where: 'userid = ?', whereArgs: [userid]);
      print("User with ID $userid deleted successfully.");
    } catch (e) {
      print("Error deleting user: $e");
      throw Exception("Failed to delete user");
    }
  }

  // =========================
  // LOGIN FUNCTION
  // =========================
  Future<Map<String, dynamic>?> login(String email, String password) async {
    final db = await _initDB();
    var res = await db.rawQuery(
      "SELECT * FROM users WHERE email = ? AND usrpassword = ?",
      [email, password],
    );
    if (res.isNotEmpty) return res.first;
    return null;
  }

  // =========================
  // PACKAGES CRUD
  // =========================
  Future<int> createPackage(Package pkg) async {
    final db = await _initDB();
    return await db.insert('packages', pkg.toMap());
  }

  Future<void> updatePackage(Package pkg) async {
    final db = await _initDB();
    await db.update(
      'packages',
      pkg.toMap(),
      where: 'packageid = ?',
      whereArgs: [pkg.packageid],
    );
  }

  Future<void> deletePackage(int packageId) async {
    final db = await _initDB();
    await db.delete('packages', where: 'packageid = ?', whereArgs: [packageId]);
  }

  Future<List<Package>> getPackages() async {
    final db = await _initDB();
    final result = await db.query('packages');
    return result.map((e) => Package.fromMap(e)).toList();
  }

  Future<Package?> getPackageById(int id) async {
    final db = await _initDB();
    final res = await db.query(
      'packages',
      where: 'packageid = ?',
      whereArgs: [id],
    );
    if (res.isNotEmpty) return Package.fromMap(res.first);
    return null;
  }

  // =========================
  // REVIEWS METHODS
  // =========================
  Future<void> addReview({
    required int packageId,
    required String username,
    required double rating,
    String? comment,
  }) async {
    final db = await _initDB();
    await db.insert('reviews', {
      'packageid': packageId,
      'username': username,
      'rating': rating,
      'comment': comment ?? '',
      'date': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getPackageReviews(int packageId) async {
    final db = await _initDB();
    final result = await db.query(
      'reviews',
      where: 'packageid = ?',
      whereArgs: [packageId],
    );
    return result;
  }

  Future<double> getAverageRating(int packageId) async {
    final reviews = await getPackageReviews(packageId);
    if (reviews.isEmpty) return 0.0;
    final total =
        reviews.map((r) => r['rating'] as double).reduce((a, b) => a + b);
    return total / reviews.length;
  }

  Future<int> getReviewCount(int packageId) async {
    final reviews = await getPackageReviews(packageId);
    return reviews.length;
  }

  // =========================
  // ADMIN REPORT METHODS
  // =========================
  Future<int> getRegisteredUserCount() async {
    final db = await _initDB();
    final res = await db.rawQuery("SELECT COUNT(*) as count FROM users");
    return Sqflite.firstIntValue(res) ?? 0;
  }

  Future<int> getTotalBookings() async {
    final db = await _initDB();
    final res = await db.rawQuery("SELECT COUNT(*) as count FROM bookings");
    return Sqflite.firstIntValue(res) ?? 0;
  }

  Future<Map<String, dynamic>?> getMostBookedPackage() async {
    final db = await _initDB();
    final res = await db.rawQuery("""
      SELECT selectedPackage, COUNT(*) as count
      FROM bookings
      GROUP BY selectedPackage
      ORDER BY count DESC
      LIMIT 1
    """);
    if (res.isNotEmpty) return res.first;
    return null;
  }

  Future<List<Map<String, dynamic>>> getPackageRatings() async {
    final db = await _initDB();
    final res = await db.rawQuery("""
      SELECT p.name as packageName, 
             AVG(r.rating) as avgRating, 
             COUNT(r.reviewid) as reviewCount
      FROM packages p
      LEFT JOIN reviews r ON p.packageid = r.packageid
      GROUP BY p.packageid
    """);
    return res;
  }

  Future<List<Map<String, dynamic>>> getBookingSubmissionTimes() async {
    final db = await _initDB();
    final res = await db.rawQuery("""
      SELECT name, eventdate, eventtime, totalprice, selectedPackage 
      FROM bookings
      ORDER BY rowid DESC
    """);
    return res;
  }
}
