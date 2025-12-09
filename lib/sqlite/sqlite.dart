import 'package:path/path.dart';
import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:event_hall/Json models/users.dart';

class DatabaseHelper {
  final databaseName = 'hallco.db';
  String users = "CREATE TABLE users (userid INTEGER PRIMARY KEY AUTOINCREMENT, email TEXT UNIQUE NOT NULL,usrpassword TEXT NOT NULL)";

  String bookingsTable = "CREATE TABLE bookings (bookingid INTEGER PRIMARY KEY AUTOINCREMENT, userid INTEGER NOT NULL, name TEXT NOT NULL, phone INTEGER NOT NULL, email TEXT NOT NULL, location TEXT NOT NULL, pax INTEGER NOT NULL, eventtime TEXT NOT NULL, eventdate TEXT NOT NULL, totalprice REAL NOT NULL, selectedPackage TEXT, packagePrice REAL, FOREIGN KEY (userid) REFERENCES users (userid) ON DELETE CASCADE)";

  Future<Database> initDB() async{
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'hallco.db');

    return openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute(users);
      await db.execute(bookingsTable);
    });
  }

  // Login Method
  Future<bool> login(Users user) async {
    final Database db = await initDB();
    // Check password
    var result = await db.rawQuery(
      "select * from users where email = ? AND usrPassword = ?",
      [user.email, user.usrpassword],
    );
    if (result.isNotEmpty) {
    return true;
    } else {
    return false;
    }
  }

  // Sign-up Method
  Future<int> signup(Users user) async {
    final Database db = await initDB();
    return  db.insert('users', user.toMap());
  }

    Future<void> updateUserProfile({
      required int userid, 
      required String name,
      required String email,
      required String password,
      }) async {
    final db = await initDB(); // Initialize the database connection

    // Create a map of the fields to be updated
    final Map<String, dynamic> updatedFields = {};

    if (updatedFields.isNotEmpty) {
      // Perform the update
      await db.update(
        'users', // Table name
        updatedFields, // Fields to be updated
        where: 'userid = ?', // Condition to identify the user
        whereArgs: [userid], // Arguments for the condition
      );
      print("User profile updated successfully.");
    } else {
      print("No fields to update.");
    }
  }

}