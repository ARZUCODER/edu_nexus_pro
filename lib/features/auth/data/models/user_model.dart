import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String centerId;
  final String role;
  final String? classId;
  final int coins;
  final int skipPasses;

  const UserModel({
    required this.uid,
    required this.email,
    required this.centerId,
    required this.role,
    this.classId,
    required this.coins,
    required this.skipPasses,
  });

  factory UserModel.fromSnapshot(DocumentSnapshot snap) {
    final data = snap.data() as Map<String, dynamic>;
    return UserModel(
      uid: snap.id,
      email: data['email'] ?? '',
      centerId: data['centerId'] ?? '',
      role: data['role'] ?? 'student',
      classId: data['classId'],
      coins: data['coins'] ?? 0,
      skipPasses: data['skipPasses'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'centerId': centerId,
      'role': role,
      'classId': classId,
      'coins': coins,
      'skipPasses': skipPasses,
    };
  }
}