import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final GoogleSignIn _googleSignIn =
      GoogleSignIn();

  Future register({
    required String email,
    required String password,
  }) async {
    UserCredential userCredential =
        await _auth
            .createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    await createUserDocument(
      userCredential.user!,
    );

    return userCredential;
  }

  Future login({
    required String email,
    required String password,
  }) async {
    UserCredential userCredential =
        await _auth
            .signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    await updateFcmToken(
      userCredential.user!,
    );

    return userCredential;
  }

  Future loginGoogle() async {
    final GoogleSignInAccount?
        googleUser =
        await _googleSignIn.signIn();

    if (googleUser == null) {
      return;
    }

    final GoogleSignInAuthentication
        googleAuth =
        await googleUser.authentication;

    final credential =
        GoogleAuthProvider.credential(
      accessToken:
          googleAuth.accessToken,
      idToken:
          googleAuth.idToken,
    );

    UserCredential userCredential =
        await _auth.signInWithCredential(
      credential,
    );

    await createUserDocument(
      userCredential.user!,
    );

    await updateFcmToken(
      userCredential.user!,
    );
  }

  Future createUserDocument(
    User user,
  ) async {
    final userDoc = _firestore
        .collection('users')
        .doc(user.uid);

    final snapshot =
        await userDoc.get();

    String? token =
        await FirebaseMessaging
            .instance
            .getToken();

    if (!snapshot.exists) {
      await userDoc.set({
        'uid': user.uid,
        'email':
            user.email ?? '',
        'name':
            user.displayName ?? '',
        'role': 'customer',
        'fcmToken': token,
        'createdAt':
            Timestamp.now(),
      });
    }
  }

  Future updateFcmToken(
    User user,
  ) async {
    String? token =
        await FirebaseMessaging
            .instance
            .getToken();

    await _firestore
        .collection('users')
        .doc(user.uid)
        .set({
      'fcmToken': token,
    }, SetOptions(
      merge: true,
    ));
  }

  Future logout() async {
    await _googleSignIn.signOut();

    await _auth.signOut();
  }
}