import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Service for handling Google Sign In authentication
class GoogleSignInService {
  static final GoogleSignInService _instance = GoogleSignInService._internal();
  factory GoogleSignInService() => _instance;
  GoogleSignInService._internal();

  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);

  /// Sign in with Google and return the id token
  /// Returns null if sign in is cancelled or fails
  Future<String?> signIn() async {
    try {
      debugPrint('Starting Google Sign In...');
      final GoogleSignInAccount? account = await _googleSignIn.signIn();

      if (account == null) {
        debugPrint('Google Sign In cancelled by user');
        return null;
      }

      debugPrint('Google Sign In successful, getting authentication...');
      final GoogleSignInAuthentication authentication =
          await account.authentication;

      final String? idToken = authentication.idToken;

      if (idToken == null) {
        debugPrint('Failed to get id token from Google Sign In');
        return null;
      }

      debugPrint('Successfully obtained Google id token');
      return idToken;
    } on PlatformException catch (e) {
      debugPrint('Google Sign In PlatformException: ${e.code} - ${e.message}');

      // Handle channel error (usually means Google Sign In is not configured)
      if (e.code == 'channel-error' || e.message?.contains('channel') == true) {
        throw Exception(
          'Google Sign In ยังไม่ได้ตั้งค่า\n'
          'กรุณาตรวจสอบ:\n'
          'Android: ต้องมี google-services.json และ SHA-1 fingerprint\n'
          'iOS: ต้องมี GoogleService-Info.plist และ URL scheme',
        );
      }

      rethrow;
    } catch (e) {
      debugPrint('Google Sign In error: $e');
      rethrow;
    }
  }

  /// Sign out from Google
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      debugPrint('Google Sign Out successful');
    } catch (e) {
      debugPrint('Google Sign Out error: $e');
      rethrow;
    }
  }

  /// Check if user is currently signed in
  Future<bool> isSignedIn() async {
    return await _googleSignIn.isSignedIn();
  }

  /// Get current signed in account
  Future<GoogleSignInAccount?> getCurrentUser() async {
    return await _googleSignIn.currentUser;
  }
}
