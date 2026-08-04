class User {
  final String id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String token;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.token,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    String fName = '';
    String lName = '';
    if (json['name'] is Map) {
      final nameObj = json['name'] as Map<String, dynamic>;
      fName = nameObj['firstname']?.toString() ?? '';
      lName = nameObj['lastname']?.toString() ?? '';
    } else {
      fName = json['firstName']?.toString() ?? json['firstname']?.toString() ?? '';
      lName = json['lastName']?.toString() ?? json['lastname']?.toString() ?? '';
    }

    return User(
      id: json['id']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      firstName: fName,
      lastName: lName,
      token: json['token']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'token': token,
    };
  }
}
