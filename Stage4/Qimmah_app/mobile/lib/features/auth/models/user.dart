class User {
  final int id;
  final String name;
  final String? username; // الحسابات القديمة ما عندها
  final bool? canChangeUsername; // null = محفوظ من نسخة قديمة
  final bool? privacyAccepted; // null = ما نعرف (السيرفر ما أرسلها)
  final String? avatar; // "avatar:5" أو رابط صورة، null = أول حرف من الاسم
  final String email;
  final String role; // user أو admin أو guest
  final bool canAddTrails; // هايكر: يقدر يضيف مسارات

  User({
    required this.id,
    required this.name,
    this.username,
    this.canChangeUsername,
    this.privacyAccepted,
    this.avatar,
    required this.email,
    required this.role,
    this.canAddTrails = false,
  });

  // من JSON (اللي يرجعه السيرفر) إلى User
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      username: json['username'],
      canChangeUsername: json['can_change_username'],
      privacyAccepted: json['privacy_accepted'],
      avatar: json['avatar'],
      email: json['email'] ?? '',
      role: json['role'] ?? 'user',
      canAddTrails: json['can_add_trails'] == true,
    );
  }

  // من User إلى JSON (عشان نحفظه في الجهاز)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'can_change_username': canChangeUsername,
      'privacy_accepted': privacyAccepted,
      'avatar': avatar,
      'email': email,
      'role': role,
      'can_add_trails': canAddTrails
    };
  }

  bool get isGuest => role == 'guest';
}
