import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile_model.dart';

class AccountService {
  AccountService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  Stream<List<UserProfileModel>> streamAccounts() {
    return _usersCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => UserProfileModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<void> updateRole({required String uid, required UserRole role}) async {
    await _usersCollection.doc(uid).update({'role': role.name});
  }

  Future<void> updateStatus({
    required String uid,
    required bool isActive,
  }) async {
    await _usersCollection.doc(uid).update({'isActive': isActive});
  }

  Future<void> deleteAccountProfile(String uid) async {
    await _usersCollection.doc(uid).delete();
  }
}
