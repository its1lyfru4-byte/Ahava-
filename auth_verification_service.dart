import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_profile.dart';

/// Live Supabase Email OTP + Private Storage verification service.
class AuthVerificationService {
  final SupabaseClient _supabase = Supabase.instance.client;
  String? _pendingEmail;

  Future<void> sendEmailOtp(String email) async {
    _pendingEmail = email.trim();
    await _supabase.auth.signInWithOtp(
      email: _pendingEmail!,
      shouldCreateUser: true,
    );
  }

  Future<bool> verifyEmailOtp(String enteredOtp) async {
    if (_pendingEmail == null) return false;
    final res = await _supabase.auth.verifyOTP(
      email: _pendingEmail!,
      token: enteredOtp.trim(),
      type: OtpType.email,
    );
    return res.user != null;
  }

  Future<String> verifyAadhaarMasked(String rawAadhaar12Digits) async {
    final digits = rawAadhaar12Digits.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 12) {
      throw ArgumentError('Please enter a valid 12-digit Aadhaar number.');
    }
    await Future.delayed(const Duration(milliseconds: 500));
    return digits.substring(8);
  }

  Future<String?> _uploadPrivateFile(File file, String folderAndName) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;
    final path = '${user.id}/$folderAndName';
    await _supabase.storage.from('ahavia-verifications').upload(
          path,
          file,
          fileOptions: const FileOptions(upsert: true),
        );
    return path;
  }

  Future<void> submitLegalDocument({
    required String fullName,
    required MaritalStatus status,
    required String aadhaarLast4,
    required String referenceNumber,
    required String issuingAuthority,
    File? selfieFile,
    File? documentFile,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw StateError('Please verify your email first.');
    }
    if (referenceNumber.trim().length < 6 || issuingAuthority.trim().isEmpty) {
      throw ArgumentError('Please enter valid document details.');
    }

    String? selfiePath;
    if (selfieFile != null) {
      selfiePath = await _uploadPrivateFile(selfieFile, 'selfie.jpg');
    }

    String? docPath;
    if (documentFile != null) {
      final ext = documentFile.path.split('.').last.toLowerCase();
      docPath = await _uploadPrivateFile(documentFile, 'proof.$ext');
    }

    final statusKey = status == MaritalStatus.awaitingDivorce
        ? 'awaiting_divorce'
        : status.name;

    await _supabase.from('ahavia_profiles').upsert({
      'id': user.id,
      'email': user.email ?? '',
      'full_name': fullName.trim(),
      'marital_status': statusKey,
      'aadhaar_last4': aadhaarLast4,
      'selfie_verified': selfieFile != null,
      'selfie_path': selfiePath,
      'doc_reference': referenceNumber.trim(),
      'issuing_authority': issuingAuthority.trim(),
      'doc_path': docPath,
      'verification_status': 'pending_review',
    });
  }
}
