class UserModel {
  final String id;
  final String email;

  UserModel({required this.id, required this.email, this.name, this.balance = 0.0});

  final String? name;
  final double balance;
  
  String get uid => id; // Compatibility alias

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      name: json['name'],
      balance: (json['balance'] ?? 0.0).toDouble(),
    );
  }
}
