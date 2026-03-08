class Users {
  final int? userid;
  final String? username; // NEW: Username field
  final String email;
  final String usrpassword;

  Users({
    this.userid,
    this.username,
    required this.email,
    required this.usrpassword,
  });

  Map<String, dynamic> toMap() {
    return {
      'userid': userid,
      'username': username,
      'email': email,
      'usrpassword': usrpassword,
    };
  }

  factory Users.fromMap(Map<String, dynamic> map) {
    return Users(
      userid: map['userid'],
      username: map['username'],
      email: map['email'],
      usrpassword: map['usrpassword'],
    );
  }
}
