import 'enums.dart';

class UserProfile {
  final String id;
  final String? googleId;
  final String email;
  final String fullName;
  final String? phone;
  final String? whatsapp;
  final String? avatarUrl;
  final UserRole defaultRole;
  final DateTime createdAt;

  UserProfile({
    required this.id,
    this.googleId,
    required this.email,
    required this.fullName,
    this.phone,
    this.whatsapp,
    this.avatarUrl,
    this.defaultRole = UserRole.customer,
    required this.createdAt,
  });
}
