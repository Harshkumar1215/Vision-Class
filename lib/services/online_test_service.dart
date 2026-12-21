import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class OnlineTestService {
  OnlineTestService({FirebaseAuth? auth, FirebaseDatabase? database})
    : auth = auth ?? FirebaseAuth.instance,
      database = database ?? FirebaseDatabase.instance;

  final FirebaseAuth auth;
  final FirebaseDatabase database;

  Future<bool> hasEligibleVisibleTest(int registeredClass) async {
    if (auth.currentUser == null) return false;
    try {
      final snapshot = await database
          .ref('visibleTests/$registeredClass')
          .orderByChild('active')
          .equalTo(true)
          .limitToFirst(1)
          .get();
      return snapshot.exists;
    } catch (_) {
      return false;
    }
  }
}
