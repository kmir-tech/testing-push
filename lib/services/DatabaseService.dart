import 'package:path/path.dart';
import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:event_hall/Json models/bookings.dart';

class DatabaseService {
  final String databaseName = 'hallco.db';

  // =========================
  // SQL TABLE DEFINITIONS
  // =========================

  final String usersTable = """
  CREATE TABLE users (
    userid INTEGER PRIMARY KEY AUTOINCREMENT,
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

  // =========================
  // DATABASE INITIALIZATION
  // =========================

  Future<Database> _initDB() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, databaseName);

    return openDatabase(
      path,
      version: 2, // <-- IMPORTANT
      onCreate: (db, version) async {
        await db.execute(usersTable);
        await db.execute(bookingsTable);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
              "ALTER TABLE users ADD COLUMN role TEXT NOT NULL DEFAULT 'user'");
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
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  // =========================
  // BOOKINGS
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

  Future<List<Booking>> loadBookings() async {
    final db = await _initDB();
    final List<Map<String, dynamic>> bookingMaps = await db.query('bookings');

    return bookingMaps.map((map) => Booking.fromMap(map)).toList();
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
    final result =
        await db.query('bookings', where: 'userid = ?', whereArgs: [userId]);

    return result.map((e) => Booking.fromMap(e)).toList();
  }

  // =========================
  // JOIN: USERS + BOOKINGS
  // =========================

  Future<List<Map<String, dynamic>>> getUsersWithBookings() async {
    final db = await _initDB();
    try {
      final List<Map<String, dynamic>> result = await db.rawQuery('''
        SELECT 
          users.userid AS userid,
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
      await db.delete(
        'users',
        where: 'userid = ?',
        whereArgs: [userid],
      );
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
}
