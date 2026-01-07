import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  // --- EXISTING LOGIC VARIABLES ---
  bool _isLoading = true;
  List<Map<String, dynamic>> _groups = [];
  final Map<String, List<Map<String, dynamic>>> _groupMembersData = {};
  final Set<String> _selectedGroupIds = {};
  final Set<String> _selectedMemberPhones = {};

  late TextEditingController _messageController;
  int _charCount = 0;
  final int _maxChars = 160;

  // --- PREMIUM THEME COLORS ---
  static const Color kGold = Color(0xFFB8860B);
  static const Color kDarkText = Color(0xFF2D3436);
  static const Color kPremiumBg = Color(0xFFF8F9FA);

  @override
  void initState() {
    super.initState();
    String initialText = "I Saw Your Listing in SIGNPOST PHONE BOOK. I am Interested in your Products. Please Send Details/Call";
    _messageController = TextEditingController(text: initialText);
    _charCount = initialText.length;
    _fetchGroups();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  // --- UPDATED DATABASE FUNCTIONS ---

  Future<void> _fetchGroups() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;
      final response = await Supabase.instance.client
          .from('fav_groups')
          .select('id, group_name')
          .eq('user_id', user.id);

      setState(() {
        _groups = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  // லாஜிக் அப்டேட்: குரூப்பை டெலீட் செய்தால் மெம்பர்களும் டெலீட் ஆவார்கள்
  Future<void> _deleteGroup(String groupId) async {
    try {
      final supabase = Supabase.instance.client;

      // 1. முதலில் அந்த குரூப் ஐடியில் உள்ள மெம்பர்களை நீக்குகிறோம்
      await supabase
          .from('group_members')
          .delete()
          .eq('group_id', groupId);

      // 2. பிறகு குரூப்பை நீக்குகிறோம்
      await supabase
          .from('fav_groups')
          .delete()
          .eq('id', groupId);

      setState(() {
        _groups.removeWhere((g) => g['id'].toString() == groupId);
        _selectedGroupIds.remove(groupId);
        _groupMembersData.remove(groupId);
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Group and members removed")));
      }
    } catch (e) {
      debugPrint("Delete error: $e");
    }
  }

  Future<void> _deleteMember(String groupId, String phone) async {
    try {
      await Supabase.instance.client
          .from('group_members')
          .delete()
          .eq('group_id', groupId)
          .eq('member_mobile', phone);

      setState(() {
        _groupMembersData[groupId]?.removeWhere((m) => m['member_mobile'] == phone);
        _selectedMemberPhones.remove(phone);
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Member removed")));
    } catch (e) {
      debugPrint("Delete error: $e");
    }
  }

  Future<void> _toggleGroup(String groupId) async {
    setState(() {
      _selectedMemberPhones.clear();
      if (_selectedGroupIds.contains(groupId)) {
        _selectedGroupIds.remove(groupId);
      } else {
        _selectedGroupIds.clear();
        _selectedGroupIds.add(groupId);
      }
    });

    if (_selectedGroupIds.contains(groupId)) {
      try {
        final response = await Supabase.instance.client
            .from('group_members')
            .select('member_name, member_mobile')
            .eq('group_id', groupId);
        
        setState(() {
          _groupMembersData[groupId] = List<Map<String, dynamic>>.from(response);
        });
      } catch (e) {
        debugPrint("Error fetching members: $e");
      }
    }
  }

  void _sendBulkSMS() async {
    if (_selectedMemberPhones.isEmpty) return;
    final String numbers = _selectedMemberPhones.toList().join(',');
    final Uri smsUri = Uri(
      scheme: 'sms', 
      path: numbers, 
      queryParameters: {'body': _messageController.text}
    );
    if (await canLaunchUrl(smsUri)) {
      await launchUrl(smsUri);
    }
  }

  // --- PREMIUM UI DESIGN ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPremiumBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: kDarkText, size: 22),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("EXECUTIVE FAVORITES", 
          style: TextStyle(color: kDarkText, fontWeight: FontWeight.w900, letterSpacing: 1.5, fontSize: 16)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              color: kGold,
              onRefresh: _fetchGroups,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPremiumMessageBox(),
                    const SizedBox(height: 30),
                    const Text("SELECT COLLECTION GROUP", 
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.blueGrey, letterSpacing: 1.1)),
                    const SizedBox(height: 12),
                    _isLoading ? const Center(child: CircularProgressIndicator(color: kGold)) : _buildPremiumGroupList(),
                    if (_selectedGroupIds.isNotEmpty) ...[
                      const SizedBox(height: 35),
                      const Text("SELECT MEMBERS (MAX 10)", 
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.blueGrey, letterSpacing: 1.1)),
                      const SizedBox(height: 15),
                      _buildPremiumMembersList(),
                    ],
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
          _buildPremiumBottomButton(),
        ],
      ),
    );
  }

  Widget _buildPremiumMessageBox() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))],
        border: Border.all(color: kGold.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          TextField(
            controller: _messageController,
            maxLines: 4,
            onChanged: (val) => setState(() => _charCount = val.length),
            style: const TextStyle(fontSize: 14, color: kDarkText, height: 1.4, fontWeight: FontWeight.w500),
            decoration: const InputDecoration(border: InputBorder.none, hintText: "Type your message..."),
          ),
          const Divider(),
          Align(
            alignment: Alignment.centerRight,
            child: Text("${_maxChars - _charCount} characters left", 
              style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumGroupList() {
    return Column(
      children: _groups.map((group) {
        final id = group['id'].toString();
        final isSelected = _selectedGroupIds.contains(id);
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: isSelected ? kGold : Colors.transparent, width: 1.5),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
          ),
          child: ListTile(
            onTap: () => _toggleGroup(id),
            leading: Icon(isSelected ? Icons.folder_shared : Icons.folder_open_rounded, 
              color: isSelected ? kGold : Colors.grey, size: 24),
            title: Text(group['group_name'], 
              style: TextStyle(fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600, color: kDarkText)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isSelected) const Icon(Icons.check_circle_rounded, color: kGold, size: 20),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.delete_sweep_outlined, color: Colors.redAccent, size: 20),
                  onPressed: () => _showDeleteDialog("Group", () => _deleteGroup(id)),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPremiumMembersList() {
    List<Widget> members = [];
    for (var groupId in _selectedGroupIds) {
      if (_groupMembersData.containsKey(groupId)) {
        for (var member in _groupMembersData[groupId]!) {
          final phone = member['member_mobile'];
          final isMemSelected = _selectedMemberPhones.contains(phone);

          members.add(
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: isMemSelected ? const Color(0xFFFFFDF5) : Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: isMemSelected ? kGold.withOpacity(0.5) : Colors.grey.withOpacity(0.1)),
              ),
              child: ListTile(
                onTap: () {
                  setState(() {
                    if (isMemSelected) {
                      _selectedMemberPhones.remove(phone);
                    } else if (_selectedMemberPhones.length < 10) {
                      _selectedMemberPhones.add(phone);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Max 10 members only")));
                    }
                  });
                },
                leading: CircleAvatar(
                  backgroundColor: isMemSelected ? kGold : Colors.grey.shade100,
                  child: Text(member['member_name'][0].toUpperCase(), 
                    style: TextStyle(color: isMemSelected ? Colors.white : kGold, fontWeight: FontWeight.bold)),
                ),
                title: Text(member['member_name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                subtitle: Text(phone, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(isMemSelected ? Icons.check_box : Icons.check_box_outline_blank, 
                      color: isMemSelected ? kGold : Colors.grey),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent, size: 20),
                      onPressed: () => _showDeleteDialog("Member", () => _deleteMember(groupId, phone)),
                    )
                  ],
                ),
              ),
            ),
          );
        }
      }
    }
    return Column(children: members);
  }

  void _showDeleteDialog(String type, VoidCallback onDelete) {
    showDialog(
      context: context,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text("Remove $type?", style: const TextStyle(fontWeight: FontWeight.w900)),
          content: Text("This $type will be permanently removed. (Including its members if deleting a group)"),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              onPressed: () { onDelete(); Navigator.pop(context); }, 
              child: const Text("DELETE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumBottomButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(25, 15, 25, 40),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5))]
      ),
      child: SizedBox(
        width: double.infinity,
        height: 55,
        child: ElevatedButton.icon(
          onPressed: _selectedMemberPhones.isEmpty ? null : _sendBulkSMS,
          style: ElevatedButton.styleFrom(
            backgroundColor: kDarkText,
            disabledBackgroundColor: Colors.grey.shade300,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            elevation: 0,
          ),
          icon: const Icon(Icons.send_rounded, size: 18, color: kGold),
          label: Text("SEND SMS (${_selectedMemberPhones.length})", 
            style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 14, letterSpacing: 1.1)),
        ),
      ),
    );
  }
}