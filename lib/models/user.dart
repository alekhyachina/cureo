import 'dart:convert';

class User{
  final String id;
  final String fullName;
  final String email;
  final String password;
  final String token;
  
  User({
    required this.id, 
    required this.fullName, 
    required this.email, 
    required this.password, 
    required this.token,
  });
  
  Map<String, dynamic> toMap() {
    return {
      'id' : id,
      'fullName' : fullName,
      'email' : email,
      'password' : password,
      'token' : token,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['_id'] ?? '',
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      password: map['password'] ?? '',
      token: map['token'] ?? '',
      );
  }

  String toJson() => json.encode(toMap());

  factory User.fromJson(String source) => User.fromMap(json.decode(source));
}

