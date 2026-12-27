import 'dart:math';
import '../models/user_profile.dart';

/// Handles Email+OTP, Masked Aadhaar e-KYC, Live Selfie Liveness,
/// and Divorce CNR / Death Certificate verification.
///
/// Replace the simulated methods below with real backend API calls
/// (e.g. Supabase Auth, DigiLocker/IDfy/HyperVerge KYC, eCourts CNR lookup).
class AuthVerificationService {
  String? _lastGeneratedOtp;

  /// Step 1: Send 6-digit OTP to user's email
  Future<String> sendEmailOtp(String email) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final rng = Random();
    _lastGeneratedOtp = (100000 + rng.nextInt(900000)).toString();
    return _lastGeneratedOtp!;
  }

  /// Step 1b: Verify entered OTP
  Future<bool> verifyEmailOtp(String enteredOtp) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _lastGeneratedOtp != null && enteredOtp.trim() == _lastGeneratedOtp;
  }

  /// Step 2: Masked Aadhaar e-KYC via DigiLocker / UIDAI Offline XML
  /// NEVER persist raw 12-digit Aadhaar numbers.
  Future<String> verifyAadhaarMasked(String rawAadhaar12Digits) async {
    final digits = rawAadhaar12Digits.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 12) {
      throw ArgumentError('Please enter a valid 12-digit Aadhaar number.');
    }
    await Future.delayed(const Duration(milliseconds: 700));
    return digits.substring(8); // Returns masked last 4 digits only
  }

  /// Step 3: Live Selfie Liveness & Aadhaar Photo Match
  Future<int> runSelfieLivenessCheck() async {
    await Future.delayed(const Duration(seconds: 2));
    return 97; // Simulated 97% confidence match
  }

  /// Step 4: Status-specific legal document check
  /// - Divorced / Awaiting Divorce: Family Court CNR / Case Number (eCourts API + manual review)
  /// - Widowed: Civil Registration System (CRS) Death Certificate Number + manual review
  Future<bool> submitLegalDocument({
    required MaritalStatus status,
    required String referenceNumber,
    required String issuingAuthority,
  }) async {
    if (referenceNumber.trim().length < 6 || issuingAuthority.trim().isEmpty) {
      throw ArgumentError('Please enter valid document details.');
    }
    await Future.delayed(const Duration(milliseconds: 800));
    return true;
  }
}
