import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SetupDataPage extends StatefulWidget {
  const SetupDataPage({super.key});

  @override
  State<SetupDataPage> createState() => _SetupDataPageState();
}

class _SetupDataPageState extends State<SetupDataPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isLoading = false;
  String _status = "Tizimni sozlash uchun tugmani bosing";

  Future<void> _seedDatabase() async {
    setState(() {
      _isLoading = true;
      _status = "Jarayon boshlandi...";
    });

    try {
      // 1. Yangi Markaz yaratish
      final centerRef = _firestore.collection('centers').doc();
      final String centerId = centerRef.id;

      await centerRef.set({
        'name': 'Registon O\'quv Markazi',
        'logoUrl': 'https://firebasestorage.googleapis.com/v0/b/YOUR_PROJECT/o/logo.png', // URLni o'zgartiring yoki bo'sh qoldiring
        'primaryColor': '#FF5733', // Qizil rang
        'location': const GeoPoint(41.2995, 69.2401), // Toshkent koordinatasi
        'settings': {
          'allowSkipPass': true,
        }
      });

      _appendStatus("Markaz yaratildi: Registon ($centerId)");

      // 2. Admin User yaratish (Firebase Auth)
      // Eslatma: Agar bu email oldin ro'yxatdan o'tgan bo'lsa, xatolik beradi.
      // Bunday holda kodni o'zgartirib faqat Firestorega yozadigan qilish kerak.
      UserCredential? userCred;
      try {
        userCred = await _auth.createUserWithEmailAndPassword(
            email: "admin@registon.uz",
            password: "password123"
        );
      } catch (e) {
        _appendStatus("Admin Auth mavjud, o'tkazib yuborildi.");
        // Agar user bor bo'lsa, login qilib olamiz user.uid ni olish uchun
        userCred = await _auth.signInWithEmailAndPassword(
            email: "admin@registon.uz",
            password: "password123"
        );
      }

      if (userCred != null) {
        final String uid = userCred.user!.uid;
        await _firestore.collection('users').doc(uid).set({
          'email': "admin@registon.uz",
          'role': 'teacher', // Test uchun 'teacher' beramiz (dashboardni ko'rish uchun)
          'centerId': centerId,
          'coins': 1000,
          'skipPasses': 5,
        });
        _appendStatus("Admin profili bazaga yozildi. Login: admin@registon.uz / password123");
      }

      // 3. Bitta Student yaratish
      final studentRef = _firestore.collection('users').doc(); // Random ID
      await studentRef.set({
        'email': "student@registon.uz",
        'role': 'student',
        'centerId': centerId,
        'coins': 50,
        'skipPasses': 2,
        'deviceId': null, // Hali kirmagan
      });
      _appendStatus("Test student yaratildi (Login qilib bo'lmaydi, chunki Auth yo'q, qo'lda yarating)");

    } catch (e) {
      _appendStatus("Xatolik: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _appendStatus(String text) {
    setState(() {
      _status += "\n$text";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Initial Setup")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text(_status),
            const Spacer(),
            if (_isLoading)
              const CircularProgressIndicator()
            else
              ElevatedButton(
                onPressed: _seedDatabase,
                child: const Text("BAZANI TOLDISH (SEED DATA)"),
              ),
          ],
        ),
      ),
    );
  }
}