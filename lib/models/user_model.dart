class User {
  final int? id;
  final String nama;
  final String email;
  final String password;
  final String role; // 'user' atau 'admin'

  User({
    this.id,
    required this.nama,
    required this.email,
    required this.password,
    required this.role,
  });

  // Konversi User -> Map (untuk disimpan ke database)
  Map<String, dynamic> toMap() {
    return {
      'nama': nama,
      'email': email,
      'password': password,
      'role': role,
    };
  }

  // Konversi Map -> User (saat ambil data dari database)
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      nama: map['nama'],
      email: map['email'],
      password: map['password'],
      role: map['role'],
    );
  }

  @override
  String toString() {
    return 'User{id: $id, nama: $nama, email: $email, role: $role}';
  }
}
