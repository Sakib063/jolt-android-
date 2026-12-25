class User {
  const User({required this.name, required this.phone, required this.email});

  final String name;
  final String phone;
  final String email;

  factory User.fromJson(Map<String, dynamic> json) => User(
    name: json['name'] ?? '',
    phone: json['phone'] ?? '',
    email: json['email'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    'email': email,
  };
}
