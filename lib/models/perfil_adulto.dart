import 'package:cloud_firestore/cloud_firestore.dart';

class PerfilAdulto {
  final String uid;
  final String email;
  final String? pinParental;

  const PerfilAdulto({
    required this.uid,
    required this.email,
    this.pinParental,
  });

  factory PerfilAdulto.fromFirestore(
  DocumentSnapshot doc,
  ) {
  final data = doc.data() as Map<String, dynamic>? ?? {};
  return PerfilAdulto(
  uid: doc.id,
  email: data['email'] ?? '',
  pinParental: data['pin_parental'] as String?,
  );
  }

  Map<String, dynamic> toMap() {
  return {
  'email': email,
  if (pinParental != null) 'pin_parental': pinParental,
  };
  }
}