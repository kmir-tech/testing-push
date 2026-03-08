import 'package:path/path.dart';
import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:event_hall/Json models/users.dart';

class DatabaseHelper {
  final databaseName = 'hallco.db';
  
  // Updated schema with username field
  String users = '''
    CREATE TABLE users (
      userid INTEGER PRIMARY KEY AUTOINCREMENT, 
      username TEXT,
      email TEXT UNIQUE NOT NULL,
      usrpassword TEXT NOT NULL
    )
  ''';

  String bookingsTable = '''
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
    )
  ''';

  Future<Database> initDB() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'hallco.db');

    return openDatabase(path, version: 2, 
      onCreate: (db, version) async {
        await db.execute(users);
        await db.execute(bookingsTable);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Add username column to existing users table
          await db.execute('ALTER TABLE users ADD COLUMN username TEXT');
        }
      },
    );
  }

  // Login Method
  Future<bool> login(Users user) async {
    final Database db = await initDB();
    var result = await db.rawQuery(
      "select * from users where email = ? AND usrPassword = ?",
      [user.email, user.usrpassword],
    );
    return result.isNotEmpty;
  }

  // Sign-up Method
  Future<int> signup(Users user) async {
    final Database db = await initDB();
    return db.insert('users', user.toMap());
  }

  // Get user by email
  Future<Users?> getUserByEmail(String email) async {
    final Database db = await initDB();
    var result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    if (result.isNotEmpty) {
      return Users.fromMap(result.first);
    }
    return null;
  }

  // Update user (for admin editing)
  Future<void> updateUser({
    required int userid,
    String? username,
    String? email,
  }) async {
    final db = await initDB();
    
    final Map<String, dynamic> updatedFields = {};
    if (username != null) updatedFields['username'] = username;
    if (email != null) updatedFields['email'] = email;
    
    if (updatedFields.isNotEmpty) {
      await db.update(
        'users',
        updatedFields,
        where: 'userid = ?',
        whereArgs: [userid],
      );
    }
  }

  // Get all users (for admin)
  Future<List<Users>> getAllUsers() async {
    final Database db = await initDB();
    final result = await db.query('users');
    return result.map((map) => Users.fromMap(map)).toList();
  }
}