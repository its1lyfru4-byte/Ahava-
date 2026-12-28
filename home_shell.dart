import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_profile.dart';
import 'welcome_screen.dart';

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
  final _supabase = Supabase.instance.client;
  int _tab = 0;
  bool _loading = false;

  String _myVerificationStatus = 'pending_review';
  String _filter = 'all';
  List> _members = [];
  List> _incomingInterests = [];
  List> _matches = [];
  Map<String, String> _memberNames = {};

  String? _activeChatUserId;
  String? _activeChatName;
  List> _messages = [];
  final _msgCtrl = TextEditingController();

  String get _myId => _supabase.auth.currentUser?.id ?? '';

  @override
  void initState() {
    super.initState();
    _refreshAll();
  }

  Future<void> _refreshAll() async {
    if (_myId.isEmpty) return;
    setState(() => _loading = true);
    try {
      // 1. My own status
      final me = await _supabase
          .from('ahavia_profiles')
          .select('verification_status')
          .eq('id', _myId)
          .maybeSingle();
      if (me != null) {
        _myVerificationStatus = me['verification_status'] as String? ?? 'pending_review';
      }

      // 2. Public verified members (safe fields only — zero private docs/email/Aadhaar)
      final rows = await _supabase
          .from('ahavia_public_members')
          .select('id, full_name, marital_status, verification_status')
          .neq('id', _myId);

      _members = List>.from(rows);
      _memberNames = {
        for (final m in _members) (m['id'] as String): (m['full_name'] as String? ?? 'Member'),
      };

      // 3. Interests & matches
      final interestRows = await _supabase
          .from('ahavia_interests')
          .select('id, from_user, to_user, status')
          .or('from_user.eq.$_myId,to_user.eq.$_myId');

      final allInterests = List>.from(interestRows);
      _incomingInterests = allInterests
          .where((r) => r['to_user'] == _myId && r['status'] == 'pending')
          .toList();
      _matches = allInterests.where((r) => r['status'] == 'accepted').toList();

      if (_activeChatUserId != null) {
        await _loadMessages(_activeChatUserId!);
      }
    } catch (_) {
      // Keep UI responsive even offline
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _sendInterest(String toUserId, String name) async {
    try {
      await _supabase.from('ahavia_interests').upsert({
        'from_user': _myId,
        'to_user': toUserId,
        'status': 'pending',
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Interest sent to $name!')),
      );
      _refreshAll();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not send interest: $e')),
      );
    }
  }

  Future<void> _respondInterest(String interestId, String status) async {
    await _supabase
        .from('ahavia_interests')
        .update({'status': status})
        .eq('id', interestId);
    _refreshAll();
  }

  Future<void> _openChat(String otherUserId, String otherName) async {
    setState(() {
      _activeChatUserId = otherUserId;
      _activeChatName = otherName;
      _tab = 2;
    });
    await _loadMessages(otherUserId);
  }

  Future<void> _loadMessages(String otherUserId) async {
    final rows = await _supabase
        .from('ahavia_messages')
        .select('id, sender_id, receiver_id, body, created_at')
        .or('and(sender_id.eq.$_myId,receiver_id.eq.$otherUserId),and(sender_id.eq.$otherUserId,receiver_id.eq.$_myId)')
        .order('created_at', ascending: true);
    if (mounted) {
      setState(() => _messages = List>.from(rows));
    }
  }

  Future<void> _sendMessage() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || _activeChatUserId == null) return;
    _msgCtrl.clear();
    await _supabase.from('ahavia_messages').insert({
      'sender_id': _myId,
      'receiver_id': _activeChatUserId!,
      'body': text,
    });
    await _loadMessages(_activeChatUserId!);
  }

  Future<void> _signOut() async {
    await _supabase.auth.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (_) => false,
    );
  }

  String _formatStatus(String raw) {
    switch (raw) {
      case 'awaiting_divorce':
        return 'Awaiting Divorce';
      case 'widowed':
        return 'Widowed';
      default:
        return 'Divorced';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isVerified = _myVerificationStatus == 'verified';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ahavia', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            onPressed: _refreshAll,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Chip(
              avatar: Icon(
                isVerified ? Icons.verified_user : Icons.hourglass_top,
                size: 16,
                color: isVerified ? Colors.green : Colors.amber.shade800,
              ),
              label: Text(
                isVerified ? 'Verified' : 'In Review',
                style: const TextStyle(fontSize: 11),
              ),
            ),
          )
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : IndexedStack(
              index: _tab,
              children: [
                _buildDiscover(),
                _buildMatches(),
                _buildMessages(),
                _buildProfile(isVerified),
              ],
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) {
          setState(() => _tab = i);
          _refreshAll();
        },
        destinations: [
          const NavigationDestination(icon: Icon(Icons.explore_outlined), label: 'Discover'),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: _incomingInterests.isNotEmpty,
              label: Text('${_incomingInterests.length}'),
              child: const Icon(Icons.favorite_outline),
            ),
            label: 'Matches',
          ),
          const NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Messages'),
          const NavigationDestination(icon: Icon(Icons.shield_outlined), label: 'Trust'),
        ],
      ),
    );
  }

  Widget _buildDiscover() {
    final filtered = _filter == 'all'
        ? _members
        : _members.where((m) => m['marital_status'] == _filter).toList();

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              for (final entry in {
                'all': 'All Verified',
                'divorced': 'Divorced',
                'awaiting_divorce': 'Awaiting',
                'widowed': 'Widowed',
              }.entries)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(entry.value),
                    selected: _filter == entry.key,
                    onSelected: (_) => setState(() => _filter = entry.key),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'No other verified members in this filter yet. Once you approve members in Supabase, they appear here automatically.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54),
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final m = filtered[i];
                    final id = m['id'] as String;
                    final name = m['full_name'] as String? ?? 'Member';
                    final st = _formatStatus(m['marital_status'] as String? ?? 'divorced');
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      color: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFF0F4C49),
                          foregroundColor: Colors.white,
                          child: Text(name.isNotEmpty ? name[0].toUpperCase() : 'A'),
                        ),
                        title: Row(
                          children: [
                            Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(width: 6),
                            const Icon(Icons.verified, size: 16, color: Colors.green),
                          ],
                        ),
                        subtitle: Text('$st • Document Verified'),
                        trailing: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(84, 36),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          onPressed: () => _sendInterest(id, name),
                          child: const Text('Connect', style: TextStyle(fontSize: 12)),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildMatches() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Received Interests (${_incomingInterests.length})',
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
        const SizedBox(height: 8),
        if (_incomingInterests.isEmpty)
          const Text('No pending requests right now.', style: TextStyle(color: Colors.black45)),
        for (final r in _incomingInterests)
          Card(
            color: Colors.white,
            child: ListTile(
              title: Text(_memberNames[r['from_user']] ?? 'Verified Member'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    onPressed: () => _respondInterest(r['id'] as String, 'declined'),
                    child: const Text('Decline'),
                  ),
                  FilledButton(
                    onPressed: () => _respondInterest(r['id'] as String, 'accepted'),
                    child: const Text('Accept'),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 20),
        Text('Mutual Matches (${_matches.length})',
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
        const SizedBox(height: 8),
        if (_matches.isEmpty)
          const Text('Accepted connections appear here.', style: TextStyle(color: Colors.black45)),
        for (final r in _matches)
          Builder(builder: (_) {
            final otherId = (r['from_user'] == _myId ? r['to_user'] : r['from_user']) as String;
            final otherName = _memberNames[otherId] ?? 'Verified Member';
            return Card(
              color: Colors.white,
              child: ListTile(
                leading: const Icon(Icons.favorite, color: Color(0xFFC86D51)),
                title: Text(otherName, style: const TextStyle(fontWeight: FontWeight.bold)),
                trailing: TextButton.icon(
                  onPressed: () => _openChat(otherId, otherName),
                  icon: const Icon(Icons.chat_bubble_outline, size: 16),
                  label: const Text('Chat'),
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildMessages() {
    if (_activeChatUserId == null) {
      return const Center(
        child: Text('Open a mutual match to start messaging.', style: TextStyle(color: Colors.black54)),
      );
    }
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: Colors.white,
          child: Text('Chat with ${_activeChatName ?? "Member"}',
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _messages.length,
            itemBuilder: (_, i) {
              final m = _messages[i];
              final isMe = m['sender_id'] == _myId;
              return Align(
                alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isMe ? const Color(0xFF0F4C49) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    m['body'] as String? ?? '',
                    style: TextStyle(color: isMe ? Colors.white : Colors.black87),
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          color: Colors.white,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _msgCtrl,
                  decoration: const InputDecoration(hintText: 'Write a respectful message...'),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _sendMessage,
                icon: const Icon(Icons.send),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProfile(bool isVerified) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.userName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('Status: ${widget.userStatus.label}', style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 6),
          Text(
            isVerified
                ? 'Verification: Approved ✓ (visible to other verified members)'
                : 'Verification: Pending Review (documents uploaded safely)',
            style: TextStyle(
              color: isVerified ? Colors.green.shade700 : Colors.amber.shade900,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.lock_outline, color: Color(0xFF0F4C49)),
            title: Text('Privacy & DPDP Protection'),
            subtitle: Text('Email, Aadhaar digits, CNR numbers, selfies, and PDFs are never shared with members.'),
          ),
          const Spacer(),
          OutlinedButton(
            onPressed: _signOut,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              foregroundColor: Colors.redAccent,
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}
