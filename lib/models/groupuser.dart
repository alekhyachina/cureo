class GroupUser {
  final String id;
  final String fullName;
  final String email;

  GroupUser({
    required this.id,
    required this.fullName,
    required this.email,
  });

  factory GroupUser.fromJson(Map<String, dynamic> json) {
    return GroupUser(
      id: json['_id'],
      fullName: json['fullName'],
      email: json['email'],
    );
  }
}
