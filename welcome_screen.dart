import 'package:flutter/material.dart';
import 'auth_otp_screen.dart';
import 'home_shell.dart';
import '../models/user_profile.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _isTamil = false;

  @override
  Widget build(BuildContext context) {
    final badge = _isTamil
        ? '100% ஆவணங்கள் சரிபார்க்கப்பட்ட சமூகம்'
        : '100% Document-Verified Community';
    final headline = _isTamil
        ? 'இரு இதயங்கள் தங்கள் நிரந்தரத்தைக் கண்டறியும் இடம்.'
      
        : 'Where Two Hearts Find Their Forever.'
          
    final subtitle = _isTamil
        ? 'விவாகரத்து பெற்றவர்கள், விவாகரத்து நிலுவையில் உள்ளவர்கள் மற்றும் துணையை இழந்தவர்களுக்காக மட்டுமே.'
        : 'Exclusively for divorced, awaiting divorce, and widowed individuals. Every profile is verified — zero fake accounts.';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F4C49),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.verified_user, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Ahavia',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF092C2B),
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () => setState(() => _isTamil = !_isTamil),
                    child: Text(
                      _isTamil ? 'EN' : 'தமிழ்',
                      style: const TextStyle(
                        color: Color(0xFFC86D51),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFFB3D7D2)),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0F4C49),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                headline,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                  color: Color(0xFF092C2B),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 15, height: 1.5, color: Colors.black54),
              ),
              const SizedBox(height: 28),
              _TrustPillar(
                icon: Icons.mark_email_read_outlined,
                title: _isTamil ? 'மின்னஞ்சல் & OTP பாதுகாப்பு' : 'Email & OTP Authentication',
                subtitle: _isTamil ? 'உடனடி 6-இலக்க OTP உள்நுழைவு' : 'Secure passwordless verification',
              ),
              const SizedBox(height: 12),
              _TrustPillar(
                icon: Icons.face_retouching_natural,
                title: _isTamil ? 'ஆதார் e-KYC + நேரலை செல்ஃபி' : 'Aadhaar e-KYC + Live Selfie',
                subtitle: _isTamil ? 'பாதுகாப்பான அடையாள உறுதிப்படுத்தல்' : 'Masked UIDAI reference & liveness check',
              ),
              const SizedBox(height: 12),
              _TrustPillar(
                icon: Icons.description_outlined,
                title: _isTamil ? 'சட்ட ஆவணச் சரிபார்ப்பு' : 'Legal Status Verification',
                subtitle: _isTamil
                    ? 'விவாகரத்து வழக்கு/CNR எண் அல்லது இறப்புச் சான்றிதழ்'
                    : 'Divorce Case/CNR number or Spouse Death Certificate',
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AuthOtpScreen()),
                  );
                },
                child: Text(_isTamil ? 'சரிபார்ப்பைத் தொடங்குக' : 'Start Verification'),
              ),
              const SizedBox(height: 10),
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const HomeShell(
                          userName: 'Member',
                          userStatus: MaritalStatus.divorced,
                        ),
                      ),
                    );
                  },
                  child: Text(
                    _isTamil ? 'பயன்பாட்டு முன்னோட்டம்' : 'Preview Verified Community',
                    style: const TextStyle(color: Color(0xFF0F4C49)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrustPillar extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _TrustPillar({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE6DCCF)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF0F4C49)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
