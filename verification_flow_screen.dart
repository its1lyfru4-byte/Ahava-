import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/auth_verification_service.dart';
import 'home_shell.dart';

class VerificationFlowScreen extends StatefulWidget {
  final String userName;
  final MaritalStatus status;

  const VerificationFlowScreen({
    super.key,
    required this.userName,
    required this.status,
  });

  @override
  State<VerificationFlowScreen> createState() => _VerificationFlowScreenState();
}

class _VerificationFlowScreenState extends State<VerificationFlowScreen> {
  final _service = AuthVerificationService();
  final _aadhaarCtrl = TextEditingController();
  final _docRefCtrl = TextEditingController();
  final _issuerCtrl = TextEditingController();

  bool _aadhaarDone = false;
  bool _selfieDone = false;
  bool _loading = false;
  String? _last4;
  int _matchScore = 0;
  String? _error;

  Future<void> _verifyAadhaar() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final last4 = await _service.verifyAadhaarMasked(_aadhaarCtrl.text);
      if (!mounted) return;
      setState(() {
        _last4 = last4;
        _aadhaarDone = true;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _verifySelfie() async {
    setState(() => _loading = true);
    final score = await _service.runSelfieLivenessCheck();
    if (!mounted) return;
    setState(() {
      _selfieDone = true;
      _matchScore = score;
      _loading = false;
    });
  }

  Future<void> _submitDocument() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await _service.submitLegalDocument(
        fullName: widget.userName,
        status: widget.status,
        aadhaarLast4: _last4 ?? '0000',
        referenceNumber: _docRefCtrl.text,
        issuingAuthority: _issuerCtrl.text,
      );
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => HomeShell(
            userName: widget.userName,
            userStatus: widget.status,
          ),
        ),
        (_) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWidowed = widget.status == MaritalStatus.widowed;
    return Scaffold(
      appBar: AppBar(title: const Text('Identity & Status Verification')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionCard(
              title: 'Step 3A: Masked Aadhaar e-KYC',
              done: _aadhaarDone,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _aadhaarCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 12,
                    decoration: const InputDecoration(
                      labelText: '12-digit Aadhaar (never stored raw)',
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: (_loading || _aadhaarDone) ? null : _verifyAadhaar,
                    child: Text(_aadhaarDone
                        ? 'Verified (XXXX XXXX $_last4)'
                        : 'Verify Masked Aadhaar'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _SectionCard(
              title: 'Step 3B: Live Selfie Liveness Match',
              done: _selfieDone,
              child: ElevatedButton.icon(
                onPressed: (!_aadhaarDone || _selfieDone || _loading) ? null : _verifySelfie,
                icon: const Icon(Icons.camera_alt_outlined),
                label: Text(_selfieDone
                    ? 'Selfie Matched ($_matchScore%)'
                    : 'Run Live Selfie Check'),
              ),
            ),
            const SizedBox(height: 16),
            _SectionCard(
              title: 'Step 4: ${widget.status.requiredDocumentLabel}',
              done: false,
              child: Column(
                children: [
                  TextField(
                    controller: _docRefCtrl,
                    decoration: InputDecoration(
                      labelText: isWidowed
                          ? 'Death Certificate Number'
                          : 'Case / CNR Number',
                      hintText: isWidowed
                          ? 'TN-CHN-DC-2023-09412'
                          : 'TNCH04-001284-2022',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _issuerCtrl,
                    decoration: InputDecoration(
                      labelText: isWidowed
                          ? 'Issuing Municipality / CRS'
                          : 'Family Court Name',
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: (!_selfieDone || _loading) ? null : _submitDocument,
                    child: Text(_loading ? 'Submitting...' : 'Complete Verification'),
                  ),
                ],
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Colors.redAccent)),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final bool done;
  final Widget child;

  const _SectionCard({required this.title, required this.done, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: done ? Colors.green.shade400 : const Color(0xFFE6DCCF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              ),
              if (done) const Icon(Icons.check_circle, color: Colors.green, size: 20),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
