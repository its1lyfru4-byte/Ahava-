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
  List _members = [];
  List _incomingInterests = [];
  List _matches = [];
  Map _memberNames = {};

  String? _activeChatUserId;
  String? _activeChatName;
  List _messages = [];
  final _msgCtrl = TextEditingController();

  final _ageCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _professionCtrl = TextEditingController();
  final _childrenCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  bool _savingProfile = false;

  String get _myId => _supabase.auth.currentUser?.id ?? '';

  @override
  void initState() {
    super.initState();
    _refreshAll();
  }

  Future _refreshAll() async {
    if (_myId.isEmpty) return;
    setState(() => _loading = true);
    try {
      final me = await _supabase
          .from('ahavia_profiles')
          .select('verification_status, age, city, profession, children_info, bio')
          .eq('id', _myId)
          .maybeSingle();
      if (me != null) {
        _myVerificationStatus = '${me['verification_status'] ?? 'pending_review'}';
        _ageCtrl.text = me['age'] != null ? '${me['age']}' : '';
        _cityCtrl.text = '${me['city'] ?? ''}';
        _professionCtrl.text = '${me['profession'] ?? ''}';
        _childrenCtrl.text = '${me['children_info'] ?? ''}';
        _bioCtrl.text = '${me['bio'] ?? ''}';
      }

      final rows = await _supabase
          .from('ahavia_public_members')
          .select('id, full_name, marital_status, age, city, profession, children_info, bio, verification_status')
          .neq('id', _myId);

      _members = List.from(rows);
      _memberNames = {
        for (final m in _members) '${m['id']}': '${m['full_name'] ?? 'Member'}',
      };

      final interestRows = await _supabase
          .from('ahavia_interests')
          .select('id, from_user, to_user, status')
          .or('from_user.eq.$_myId,to_user.eq.$_myId');

      final allInterests = List.from(interestRows);
      _incomingInterests = allInterests
          .where((r) => r['to_user'] == _myId && r['status'] == 'pending')
          .toList();
      _matches = allInterests.where((r) => r['status'] == 'accepted').toList();

      if (_activeChatUserId != null) {
        await _loadMessages(_activeChatUserId!);
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future _saveMyProfileDetails() async {
    setState(() => _savingProfile = true);
    try {
      final parsedAge = int.tryParse(_ageCtrl.text.trim());
      await _supabase.from('ahavia_profiles').update({
        'age': (parsedAge != null && parsedAge >= 18 && parsedAge <= 99) ? parsedAge : null,
        'city': _cityCtrl.text.trim(),
        'profession': _professionCtrl.text.trim(),
        'children_info': _childrenCtrl.text.trim(),
        'bio': _bioCtrl.text.trim(),
      }).eq('id', _myId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile details saved!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save profile: $e')),
      );
    }
    if (mounted) setState(() => _savingProfile = false);
  }

  Future _sendInterest(String toUserId, String name) async {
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

  Future _respondInterest(String interestId, String status) async {
    await _supabase
        .from('ahavia_interests')
        .update({'status': status})
        .eq('id', interestId);
    _refreshAll();
  }

  Future _openChat(String otherUserId, String otherName) async {
    setState(() {
      _activeChatUserId = otherUserId;
      _activeChatName = otherName;
      _tab = 2;
    });
    await _loadMessages(otherUserId);
  }

  Future _loadMessages(String otherUserId) async {
    final rows = await _supabase
        .from('ahavia_messages')
        .select('id, sender_id, receiver_id, body, created_at')
        .or('and(sender_id.eq.$_myId,receiver_id.eq.$otherUserId),and(sender_id.eq.$otherUserId,receiver_id.eq.$_myId)')
        .order('created_at', ascending: true);
    if (mounted) {
      setState(() => _messages = List.from(rows));
    }
  }

  Future _sendMessage() async {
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

  Future _signOut() async {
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
                    final id = '${m['id']}';
                    final name = '${m['full_name'] ?? 'Member'}';
                    final ageStr = m['age'] != null ? ', ${m['age']}' : '';
                    final st = _formatStatus('${m['marital_status'] ?? 'divorced'}');
                    final city = '${m['city'] ?? ''}'.trim();
                    final profession = '${m['profession'] ?? ''}'.trim();
                    final children = '${m['children_info'] ?? ''}'.trim();
                    final bio = '${m['bio'] ?? ''}'.trim();

                    return Card(
                      margin: const EdgeInsets.only(bottom: 14),
                      color: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: const Color(0xFF0F4C49),
                                  foregroundColor: Colors.white,
                                  child: Text(name.isNotEmpty ? name[0].toUpperCase() : 'A'),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text('$name$ageStr', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                                          const SizedBox(width: 6),
                                          const Icon(Icons.verified, size: 16, color: Colors.green),
                                        ],
                                      ),
                                      Text(
                                        [st, if (city.isNotEmpty) city].join(' • '),
                                        style: const TextStyle(fontSize: 12, color: Colors.black54),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (profession.isNotEmpty || children.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  if (profession.isNotEmpty)
                                    Chip(label: Text(profession, style: const TextStyle(fontSize: 11))),
                                  if (children.isNotEmpty)
                                    Chip(label: Text(children, style: const TextStyle(fontSize: 11))),
                                ],
                              ),
                            ],
                            if (bio.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(bio, style: const TextStyle(fontSize: 13, height: 1.4, color: Colors.black87)),
                            ],
                            const SizedBox(height: 12),
                            ElevatedButton.icon(
                              onPressed: () => _sendInterest(id, name),
                              icon: const Icon(Icons.favorite_outline, size: 18),
                              label: const Text('Send Genuine Interest'),
                            ),
                          ],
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
              title: Text('${_memberNames['${r['from_user']}'] ?? 'Verified Member'}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    onPressed: () => _respondInterest('${r['id']}', 'declined'),
                    child: const Text('Decline'),
                  ),
                  FilledButton(
                    onPressed: () => _respondInterest('${r['id']}', 'accepted'),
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
            final otherId = '${r['from_user'] == _myId ? r['to_user'] : r['from_user']}';
            final otherName = '${_memberNames[otherId] ?? 'Verified Member'}';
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
                    '${m['body'] ?? ''}',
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.userName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(
            '${widget.userStatus.label} • ${isVerified ? "Verified ✓" : "Pending Review"}',
            style: TextStyle(
              color: isVerified ? Colors.green.shade700 : Colors.amber.shade900,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          const Text('Edit My Profile Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 10),
          TextField(
            controller: _ageCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Age (18–99)'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _cityCtrl,
            decoration: const InputDecoration(labelText: 'City (e.g. Chennai)'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _professionCtrl,
            decoration: const InputDecoration(labelText: 'Profession'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _childrenCtrl,
            decoration: const InputDecoration(labelText: 'Children (e.g. No children / 1 daughter)'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _bioCtrl,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'About Me & My Second Chapter'),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: _savingProfile ? null : _saveMyProfileDetails,
            child: Text(_savingProfile ? 'Saving...' : 'Save Profile Details'),
          ),
          const SizedBox(height: 18),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.lock_outline, color: Color(0xFF0F4C49)),
            title: Text('Privacy & DPDP Protection'),
            subtitle: Text('Email, Aadhaar digits, CNR numbers, selfies, and PDFs are never shared with members.'),
          ),
          const SizedBox(height: 10),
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
