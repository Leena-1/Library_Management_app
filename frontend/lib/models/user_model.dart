class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String token;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.token,
  });

  factory UserModel.fromJson(Map<String, dynamic> json, {String token = ''}) {
    return UserModel(
      id:    (json['_id']   ?? '') as String,
      name:  (json['name']  ?? '') as String,
      email: (json['email'] ?? '') as String,
      phone: (json['phone'] ?? '') as String,
      role:  (json['role']  ?? 'user') as String,
      token: (json['token'] ?? token) as String,
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id, 'name': name, 'email': email,
    'phone': phone, 'role': role,
  };

  UserModel copyWith({String? name, String? phone}) => UserModel(
    id: id, email: email, role: role, token: token,
    name:  name  ?? this.name,
    phone: phone ?? this.phone,
  );
}
