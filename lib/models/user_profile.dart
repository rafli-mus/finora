/// Status pengguna, dipakai untuk menyesuaikan sapaan & tips di Beranda.
enum UserOccupation {
  student('student', 'Mahasiswa / Pelajar'),
  worker('worker', 'Pekerja / Karyawan'),
  business('business', 'Pelaku Usaha'),
  other('other', 'Lainnya');

  const UserOccupation(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static UserOccupation fromDb(String? value) => UserOccupation.values
      .firstWhere((o) => o.dbValue == value, orElse: () => UserOccupation.other);
}

/// Profil pengguna yang tersimpan di perangkat.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.salt,
    required this.occupation,
    required this.avatarColor,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final String salt;
  final UserOccupation occupation;
  final int avatarColor;
  final DateTime createdAt;

  /// Nama depan untuk sapaan, contoh: "Nadia".
  String get firstName {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.isEmpty || parts.first.isEmpty ? 'Kamu' : parts.first;
  }

  /// Inisial untuk avatar, contoh: "NP".
  String get initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  UserProfile copyWith({
    String? name,
    String? email,
    String? passwordHash,
    String? salt,
    UserOccupation? occupation,
    int? avatarColor,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      salt: salt ?? this.salt,
      occupation: occupation ?? this.occupation,
      avatarColor: avatarColor ?? this.avatarColor,
      createdAt: createdAt,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'password_hash': passwordHash,
        'salt': salt,
        'occupation': occupation.dbValue,
        'avatar_color': avatarColor,
        'created_at': createdAt.toIso8601String(),
      };

  factory UserProfile.fromMap(Map<String, Object?> map) => UserProfile(
        id: map['id'] as String,
        name: map['name'] as String,
        email: map['email'] as String,
        passwordHash: map['password_hash'] as String,
        salt: map['salt'] as String,
        occupation: UserOccupation.fromDb(map['occupation'] as String?),
        avatarColor: (map['avatar_color'] as num).toInt(),
        createdAt: DateTime.parse(map['created_at'] as String),
      );
}
