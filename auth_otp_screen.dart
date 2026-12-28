import 'package:flutter/material.dart';
import '../services/auth_verification_service.dart';
import 'status_select_screen.dart';

class AuthOtpScreen extends StatefulWidget {
  const AuthOtpScreen({super.key});

  @override
  State<AuthOtpScreen> createState() => _AuthOtpScreenState();
}

class _AuthOtpScreenState extends State<AuthOtpScreen> {
  final _service = AuthVerificationService();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();

  bool _otpSent = false;
  bool _loading = false;
  String? _error;

  Future<void> _sendOtp() async {
    if (_nameCtrl.text.trim().isEmpty || !_emailCtrl.text.contains('@')) {
      setState(() => _error = 'Enter your first name and a valid email address.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await _service.sendEmailOtp(_emailCtrl.text.trim());
      if (!mounted) return;
      setState(() {
        _loading = false;
        _otpSent = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('OTP sent to ${_emailCtrl.text.trim()}! Check your inbox.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not send OTP: $e';
      });
    }
  }

  Future<void> _verifyOtp() async {
    if (_otpCtrl.text.trim().length < 6) {
      setState(() => _error = 'Enter the full OTP code from your email.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final ok = await _service.verifyEmailOtp(_otpCtrl.text);
      if (!mounted) return;
      setState(() => _loading = false);
      if (!ok) {
        setState(() => _error = 'Invalid or expired OTP code.');
        return;
      }
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => StatusSelectScreen(userName: _nameCtrl.text.trim()),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Verification failed: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Email & OTP Login')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Step 1 of 4: Verify Email',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF092C2B)),
            ),
            const SizedBox(height: 8),
            const Text(
              'We will send a real verification code from Ahavia to your email inbox.',
              style: TextStyle(color: Colors.black54, fontSize: 13),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'First Name'),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email Address'),
            ),
            if (_otpSent) ...[
              const SizedBox(height: 18),
              TextField(
                controller: _otpCtrl,
                keyboardType: TextInputType.number,
                maxLength: 10,
                decoration: const InputDecoration(
                  labelText: 'Email OTP Code',
                  counterText: '',
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Colors.redAccent, fontSize: 13)),
            ],
            const Spacer(),
            ElevatedButton(
              onPressed: _loading ? null : (_otpSent ? _verifyOtp : _sendOtp),
              child: Text(_loading
                  ? 'Please wait...'
                  : (_otpSent ? 'Verify OTP & Continue' : 'Send Email OTP')),
            ),
          ],
        ),
      ),
    );
  }
}
