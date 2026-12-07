import 'package:google_sign_in/google_sign_in.dart';

class GoogleSignInService {
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  Future<void>? _initialization;

  Future<void> initialize() {
    return _initialization ??= _googleSignIn.initialize();
  }

  Future<Map<String, String?>> signIn() async {
    await initialize();

    final GoogleSignInAccount account = await _googleSignIn.authenticate();

    final String? idToken = account.authentication.idToken;
    final String? name = account.displayName;

    if (idToken == null || idToken.isEmpty) {
      throw Exception('Google ID Token is missing');
    }

    return {'idToken': idToken, 'name': name};
  }

  // Future<void> signOut() async {
  //   await initialize();
  //   await _googleSignIn.signOut();
  // }
}
