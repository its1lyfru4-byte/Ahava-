import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import 'verification_flow_screen.dart';

class StatusSelectScreen extends StatefulWidget {
  final String userName;
  const StatusSelectScreen({super.key, required this.userName});

  @override
  State<StatusSelectScreen> createState() => _StatusSelectScreenState();
}

class _StatusSelectScreenState extends State<StatusSelectScreen> {
  MaritalStatus _selected = MaritalStatus.divorced;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your Chapter')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Step 2 of 4: Marital Status',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF092C2B)),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ahavia is strictly exclusive to these three journeys.',
              style: TextStyle(color: Colors.black54, fontSize: 13),
            ),
            const SizedBox(height: 24),
            ...MaritalStatus.values.map((status) {
              final selected = _selected == status;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () => setState(() => _selected = status),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected ? const Color(0xFF0F4C49) : const Color(0xFFE6DCCF),
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                status.label,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Requires: ${status.requiredDocumentLabel}',
                                style: const TextStyle(fontSize: 12, color: Colors.black54),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          selected ? Icons.check_circle : Icons.circle_outlined,
                          color: selected ? const Color(0xFF0F4C49) : Colors.black26,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => VerificationFlowScreen(
                      userName: widget.userName,
                      status: _selected,
                    ),
                  ),
                );
              },
              child: const Text('Continue to Aadhaar & Selfie Check'),
            ),
          ],
        ),
      ),
    );
  }
}
