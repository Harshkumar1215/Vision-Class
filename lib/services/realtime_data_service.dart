import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class RealtimeDataService {
  RealtimeDataService({FirebaseAuth? auth, FirebaseDatabase? database})
    : auth = auth ?? FirebaseAuth.instance,
      database = database ?? FirebaseDatabase.instance;

  final FirebaseAuth auth;
  final FirebaseDatabase database;

  String? get uid => auth.currentUser?.uid;

  Future<Map<String, dynamic>> loadProfile() async {
    final userId = uid;
    if (userId == null) return <String, dynamic>{};
    final snapshot = await database.ref('users/$userId').get();
    if (snapshot.value is! Map) {
      final user = auth.currentUser;
      return <String, dynamic>{
        'displayName': user?.displayName ?? '',
        'email': user?.email ?? '',
      };
    }
    return Map<String, dynamic>.from(snapshot.value! as Map);
  }

  Future<void> updateProfile({
    required String displayName,
    required String schoolName,
    required int selectedClass,
  }) async {
    final userId = uid;
    if (userId == null) return;
    if (!const {8, 9, 10}.contains(selectedClass)) {
      throw ArgumentError.value(selectedClass, 'selectedClass');
    }
    final user = auth.currentUser!;
    await auth.currentUser!.updateDisplayName(displayName.trim());
    await database.ref('users/$userId').update({
      'displayName': displayName.trim(),
      'schoolName': schoolName.trim(),
      'email': (user.email ?? '').trim().toLowerCase(),
      'selectedClass': selectedClass,
      'accountStatus': 'active',
      'updatedAt': ServerValue.timestamp,
    });
  }
}
