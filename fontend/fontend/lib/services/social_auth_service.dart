import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class SocialAuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);

  Future<String> signInWithGoogleAndGetFirebaseIdToken() async {
    final googleSignIn = GoogleSignIn(scopes: ['email']);

    await googleSignIn.signOut();

    final googleUser = await googleSignIn.signIn();

    if (googleUser == null) {
      throw Exception('Bạn đã hủy đăng nhập Google');
    }

    final googleAuth = await googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCredential =
        await FirebaseAuth.instance.signInWithCredential(credential);

    final idToken = await userCredential.user?.getIdToken();

    if (idToken == null) {
      throw Exception('Không lấy được Firebase ID Token');
    }

    return idToken;
  }

  Future<String> signInWithFacebookAndGetFirebaseIdToken() async {

    // QUAN TRỌNG
    await FacebookAuth.instance.logOut();
    

    final loginResult = await FacebookAuth.instance.login(
      permissions: const [
        'public_profile',
      ],
    );

    if (loginResult.status != LoginStatus.success) {
      throw Exception(
        loginResult.message ?? 'Đăng nhập Facebook thất bại.',
      );
    }

    final accessToken = loginResult.accessToken?.tokenString;

    if (accessToken == null || accessToken.isEmpty) {
      throw Exception(
        'Không lấy được Facebook access token.',
      );
    }

    final credential = FacebookAuthProvider.credential(
      accessToken,
    );

    final userCredential =
        await _firebaseAuth.signInWithCredential(
      credential,
    );

    final idToken =
        await userCredential.user?.getIdToken(true);

    if (idToken == null || idToken.isEmpty) {
      throw Exception(
        'Không lấy được Firebase ID token từ Facebook.',
      );
    }

    return idToken;
  }
  Future<void> signOut() async {
    await Future.wait([
      _firebaseAuth.signOut(),
      _googleSignIn.signOut(),
      FacebookAuth.instance.logOut(),
    ]);
  }
}
