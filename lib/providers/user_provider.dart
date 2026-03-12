import 'package:flutter_riverpod/flutter_riverpod.dart';
import './firestore_provider.dart';
import '../models/user_model.dart';

final allUsersProvider = StreamProvider<List<User>>((ref) {
  final firestore = ref.watch(firestoreServiceProvider);
  return firestore.getUsersStream();
});
