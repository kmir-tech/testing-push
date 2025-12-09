class Users {
  final int? userid; // User ID, nullable for new users not yet stored in the database
  final String email; // Username for the user
  final String usrpassword; // Password for the user

  // Constructor
  Users({
    this.userid,
    required this.email,
    required this.usrpassword,
  });

  // Factory method to create a User object from a Map (e.g., from a database row or JSON)
  Map<String, dynamic> toMap() {
    return {
        'userid': userid, // Maps the 'id' key to the 'id' field
        'email': email, // Maps the 'username' key to the 'username' field
        'usrpassword': usrpassword, // Maps the 'password' key to the 'password' field
    };
//
  }

  // Method to convert a User object to a Map (e.g., for inserting into a database)
  factory Users.fromMap(Map<String, dynamic> map) {
    return Users(
        userid: map['userid'], // Converts the 'id' field to the 'id' key
        email: map['email'], // Converts the 'username' field to the 'username' key
        usrpassword: map['usrpassword'] // Converts the 'password' field to the 'password' key
    );
  }
}
