import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  // Logic remains untouched
  final TextEditingController _firmController = TextEditingController();
  final TextEditingController _keywordController = TextEditingController();
  
  List<Map<String, dynamic>> _allProfiles = [];
  List<Map<String, dynamic>> _filteredProfiles = [];
  bool _isLoading = true;

  // Premium Theme Colors (Matching Favorites Page)
  static const Color kGold = Color(0xFFB8860B);
  static const Color kDarkText = Color(0xFF2D3436);
  static const Color kPremiumBg = Color(0xFFF8F9FA);

  @override
  void initState() {
    super.initState();
    _fetchProfiles();
  }

  Future<void> _fetchProfiles() async {
    try {
      final response = await Supabase.instance.client
          .from('profiles')
          .select('id, business_name, mobile_number, city, keywords'); 
      
      setState(() {
        _allProfiles = List<Map<String, dynamic>>.from(response);
        _filteredProfiles = _allProfiles;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Supabase Error: $e");
      setState(() => _isLoading = false);
    }
  }

  void _filterResults() {
    final firmQuery = _firmController.text.toLowerCase();
    final keywordQuery = _keywordController.text.toLowerCase();

    setState(() {
      _filteredProfiles = _allProfiles.where((profile) {
        final name = (profile['business_name'] ?? "").toString().toLowerCase();
        final keywords = (profile['keywords'] ?? "").toString().toLowerCase();
        return name.contains(firmQuery) && keywords.contains(keywordQuery);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPremiumBg,
      appBar: AppBar(
        title: const Text(
          "EXECUTIVE SEARCH",
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5, color: kDarkText, fontSize: 16),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0.5,
      ),
      body: Column(
        children: [
          // Premium Search Header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 25),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))],
            ),
            child: Row(
              children: [
                Expanded(child: _buildPremiumSearchField("Firm Name", _firmController, Icons.business_center_rounded)),
                const SizedBox(width: 12),
                Expanded(child: _buildPremiumSearchField("Keywords", _keywordController, Icons.lightbulb_outline_rounded)),
              ],
            ),
          ),
          
          Expanded(
            child: _isLoading 
              ? const Center(child: CircularProgressIndicator(color: kGold))
              : _filteredProfiles.isEmpty 
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
                    physics: const BouncingScrollPhysics(),
                    itemCount: _filteredProfiles.length,
                    itemBuilder: (context, index) {
                      final profile = _filteredProfiles[index];
                      return BusinessCard(
                        id: profile['id'].toString(), 
                        title: profile['business_name'] ?? "Premium Member",
                        location: profile['city'] ?? "Location Hidden",
                        phone: profile['mobile_number']?.toString() ?? "Hidden",
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumSearchField(String hint, TextEditingController controller, IconData icon) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3F6),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: TextField(
        controller: controller,
        onChanged: (_) => _filterResults(),
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kDarkText),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: kGold, size: 18),
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.w500),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.manage_search_rounded, size: 80, color: Colors.grey.withOpacity(0.3)),
        const SizedBox(height: 16),
        Text("No results match your criteria", 
          style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }
}

class BusinessCard extends StatelessWidget {
  final String id, title, location, phone;
  static const Color kGold = Color(0xFFB8860B);
  static const Color kDarkText = Color(0xFF2D3436);

  const BusinessCard({super.key, required this.id, required this.title, required this.location, required this.phone});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: kGold.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 6))],
        border: Border.all(color: kGold.withOpacity(0.2), width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Gold Left Border Accent
            Positioned(left: 0, top: 0, bottom: 0, child: Container(width: 5, color: kGold)),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(title.toUpperCase(), 
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: kDarkText, letterSpacing: 0.5)),
                      ),
                      const Icon(Icons.verified_rounded, color: kGold, size: 22),
                    ],
                  ),
                  const SizedBox(height: 15),
                  _buildPremiumInfoRow(Icons.location_on_outlined, location),
                  const SizedBox(height: 8),
                  _buildPremiumInfoRow(Icons.phone_android_rounded, phone),
                  const Divider(height: 30, thickness: 0.8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (context) => SaveGroupSheet(firmName: title, memberMobile: phone),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.pink.withOpacity(0.05),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.pink.withOpacity(0.1))
                          ),
                          child: const Icon(Icons.favorite_rounded, color: Colors.pink, size: 20),
                        ),
                      ),
                      _buildPremiumEnquireButton(),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: kGold.withOpacity(0.7)),
        const SizedBox(width: 10),
        Text(text, style: TextStyle(color: Colors.blueGrey.shade700, fontWeight: FontWeight.w600, fontSize: 13)),
      ],
    );
  }

  Widget _buildPremiumEnquireButton() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          colors: [kDarkText, Color(0xFF434343)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [BoxShadow(color: kDarkText.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))]
      ),
      child: const Row(
        children: [
          Icon(Icons.mail_rounded, color: kGold, size: 16),
          SizedBox(width: 8),
          Text("ENQUIRE", 
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1.1)),
        ],
      ),
    );
  }
}

class SaveGroupSheet extends StatefulWidget {
  final String firmName, memberMobile;
  const SaveGroupSheet({super.key, required this.firmName, required this.memberMobile});

  @override
  State<SaveGroupSheet> createState() => _SaveGroupSheetState();
}

class _SaveGroupSheetState extends State<SaveGroupSheet> {
  final List<String> groupNames = ["My Buyers", "My Sellers", "Family & Friends", "My List"];
  String? _selectedGroupName;
  bool _isSaving = false;

  // Colors matching the theme
  static const Color kGold = Color(0xFFB8860B);
  static const Color kDarkText = Color(0xFF2D3436);

  Future<void> _saveToSupabase() async {
    if (_selectedGroupName == null) return;
    setState(() => _isSaving = true);
    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;
      var groupRes = await supabase.from('fav_groups').select('id').eq('user_id', user!.id).eq('group_name', _selectedGroupName!).maybeSingle();

      if (groupRes == null) {
        final newGroup = await supabase.from('fav_groups').insert({'user_id': user.id, 'group_name': _selectedGroupName,}).select('id').single();
        groupRes = newGroup;
      }

      await supabase.from('group_members').upsert({
        'group_id': groupRes['id'],
        'member_name': widget.firmName,
        'member_mobile': widget.memberMobile,
      }, onConflict: 'group_id, member_mobile');

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Collection Updated!"), backgroundColor: kGold),
        );
      }
    } catch (e) {
      debugPrint("Save Error: $e");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.vertical(top: Radius.circular(30))
      ),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10))),
          const SizedBox(height: 25),
          const Text("SAVE TO COLLECTION", 
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: kDarkText, letterSpacing: 1.2)),
          const SizedBox(height: 25),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: groupNames.map((name) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: _selectedGroupName == name ? kGold.withOpacity(0.05) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _selectedGroupName == name ? kGold : Colors.grey.shade200),
                ),
                child: CheckboxListTile(
                  title: Text(name, style: TextStyle(fontWeight: FontWeight.bold, color: _selectedGroupName == name ? kGold : kDarkText, fontSize: 14)),
                  value: _selectedGroupName == name,
                  activeColor: kGold,
                  checkboxShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                  onChanged: (val) {
                    setState(() => _selectedGroupName = val == true ? name : null);
                  },
                ),
              )).toList(),
            ),
          ),
          const SizedBox(height: 30),
          Row(
            children: [
              Expanded(child: TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL", style: TextStyle(color: Color.fromARGB(255, 17, 16, 16), fontWeight: FontWeight.bold)))),
              const SizedBox(width: 15),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kDarkText, 
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), 
                    padding: const EdgeInsets.all(16),
                    elevation: 0
                  ),
                  onPressed: _isSaving ? null : _saveToSupabase,
                  child: _isSaving 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                    : const Text("SAVE NOW", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}