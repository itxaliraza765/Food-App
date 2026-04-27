import 'package:cloud_firestore/cloud_firestore.dart';
class UserModel {
  final String uid, name, email, phone, avatarEmoji, bio;
  final DateTime createdAt, lastLogin;
  const UserModel({
    required this.uid, required this.name, required this.email,
    required this.phone, this.avatarEmoji = '👤', this.bio = '',
    required this.createdAt, required this.lastLogin,
  });
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id, name: d['name'] ?? '', email: d['email'] ?? '',
      phone: d['phone'] ?? '', avatarEmoji: d['avatarEmoji'] ?? '👤',
      bio: d['bio'] ?? '',
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastLogin: (d['lastLogin'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
  Map<String, dynamic> toFirestore() => {
    'name': name, 'email': email, 'phone': phone,
    'avatarEmoji': avatarEmoji, 'bio': bio,
    'createdAt': Timestamp.fromDate(createdAt),
    'lastLogin': Timestamp.fromDate(lastLogin),
  };
  UserModel copyWith({String? name, String? email, String? phone,
      String? avatarEmoji, String? bio}) => UserModel(
    uid: uid, name: name ?? this.name, email: email ?? this.email,
    phone: phone ?? this.phone, avatarEmoji: avatarEmoji ?? this.avatarEmoji,
    bio: bio ?? this.bio, createdAt: createdAt, lastLogin: DateTime.now(),
  );
}
