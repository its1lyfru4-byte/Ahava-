import 'package:flutter/material.dart';
import '../models/user_profile.dart';

class HomeShell extends StatefulWidget {
  final String userName;
  final MaritalStatus userStatus;

  const HomeShell({
    super.key,
    required this.userName,
    required this.userStatus,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ahavia', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Chip(
              avatar: Icon(Icons.verified_user, size: 16, color: Color(0xFF0F4C49)),
              label: Text('Verified', style: TextStyle(fontSize: 12)),
            ),
          )
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: [
          _buildDiscover(),
          const Center(child: Text('Mutual Connections appear here.')),
          const Center(child: Text('Encrypted, screenshot-protected chat.')),
          _buildProfile(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.explore_outlined), label: 'Discover'),
          NavigationDestination(icon: Icon(Icons.favorite_outline), label: 'Matches'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Messages'),
          NavigationDestination(icon: Icon(Icons.shield_outlined), label: 'Trust'),
        ],
      ),
    );
  }

  Widget _buildDiscover() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sampleProfiles.length,
      itemBuilder: (context, index) {
        final p = sampleProfiles[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 14),
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${p.firstName}, ${p.age}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F7F6),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        p.status.label,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF0F4C49)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text('${p.profession} • ${p.city}', style: const TextStyle(color: Colors.black54, fontSize: 13)),
                const SizedBox(height: 10),
                Text(p.bio, style: const TextStyle(fontSize: 13, height: 1.4)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.verified, size: 16, color: Colors.green),
                    const SizedBox(width: 6),
                    Text(
                      '4/4 Verified • ${p.verification.issuingAuthority ?? ''}',
                      style: const TextStyle(fontSize: 11, color: Colors.green, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfile() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Welcome, ${widget.userName}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('Status: ${widget.userStatus.label}', style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 20),
          const ListTile(
            leading: Icon(Icons.lock_outline, color: Color(0xFF0F4C49)),
            title: Text('Privacy & DPDP Protection'),
            subtitle: Text('Aadhaar digits, CNR numbers, and death certificates are never shown to members.'),
          ),
        ],
      ),
    );
  }
}
