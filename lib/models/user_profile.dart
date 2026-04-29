import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.age,
    required this.bio,
    required this.favoriteStyle,
    this.updatedAt,
  });

  final String uid;
  final String email;
  final String displayName;
  final int age;
  final String bio;
  final String favoriteStyle;
  final DateTime? updatedAt;

  UserProfile copyWith({
    String? uid,
    String? email,
    String? displayName,
    int? age,
    String? bio,
    String? favoriteStyle,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      age: age ?? this.age,
      bio: bio ?? this.bio,
      favoriteStyle: favoriteStyle ?? this.favoriteStyle,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    final updatedAtValue = map['updatedAt'];

    return UserProfile(
      uid: map['uid'] as String? ?? '',
      email: map['email'] as String? ?? '',
      displayName: map['displayName'] as String? ?? 'Hoa si',
      age: (map['age'] as num?)?.toInt() ?? 0,
      bio: map['bio'] as String? ?? '',
      favoriteStyle: map['favoriteStyle'] as String? ?? '',
      updatedAt: _parseDate(updatedAtValue),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'age': age,
      'bio': bio,
      'favoriteStyle': favoriteStyle,
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
