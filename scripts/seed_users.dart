import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../lib/firebase_options.dart';
import '../lib/models/user_model.dart';

void main() async {
  print('Starting seeding...');
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  final db = FirebaseFirestore.instance;
  final users = [
    const User(id: 'Jenny', name: 'User J', avatarUrl: 'https://i.pravatar.cc/150?u=Jenny', role: 'admin'),
    const User(id: 'Kiki', name: 'User K', avatarUrl: 'https://i.pravatar.cc/150?u=Kiki', role: 'member'),
    const User(id: 'Cindy', name: 'User C', avatarUrl: 'https://i.pravatar.cc/150?u=Cindy', role: 'member'),
  ];

  for (var user in users) {
    await db.collection('users').doc(user.id).set(user.toJson());
    print('Seeded user: ${user.id}');
  }
  print('Seeding complete.');
}
