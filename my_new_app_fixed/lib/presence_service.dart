import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class PresenceService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseDatabase _database = FirebaseDatabase.instance;

  void initialize() {
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  void _onAuthStateChanged(User? user) {
    if (user != null) {
      // User is signed in
      final userStatusDatabaseRef = _database.ref('/status/${user.uid}');

      final isOfflineForDatabase = {
        'presence': false,
        'last_seen': ServerValue.timestamp,
      };

      final isOnlineForDatabase = {
        'presence': true,
        'last_seen': ServerValue.timestamp,
      };

      // Set online status and last_seen timestamp
      userStatusDatabaseRef.set(isOnlineForDatabase);

      // Set up onDisconnect hook
      userStatusDatabaseRef.onDisconnect().set(isOfflineForDatabase);
    } else {
      // User is signed out
      // The onDisconnect hook will handle setting the status to offline
    }
  }
}
