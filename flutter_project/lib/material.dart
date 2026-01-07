import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: const Text("Search Page",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Search Bars
          Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Expanded(child: _buildSearchBox("Firm / Pe...")),
                const SizedBox(width: 10),
                Expanded(child: _buildSearchBox("Keywords")),
              ],
            ),
          ),
          const Divider(thickness: 1, color: Colors.black12),

          // List of Cards
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(15),
              children: const [
                BusinessCard(
                    title: "Shadows",
                    location: "Coimbatore, 641006",
                    phone: "98432 XXXXX"),
                BusinessCard(
                    title: "Tubex Systems",
                    location: "Coimbatore, 641045",
                    phone: "98430 XXXXX"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBox(String hint) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5)],
      ),
      child: TextField(
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          hintText: hint,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}

class BusinessCard extends StatelessWidget {
  final String title;
  final String location;
  final String phone;

  const BusinessCard(
      {super.key,
      required this.title,
      required this.location,
      required this.phone});

  void _showSaveGroupSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SaveGroupSheet(firmName: title),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFFFD700), width: 3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 5),
                  const Icon(Icons.stars, color: Colors.amber, size: 18),
                  const Icon(Icons.verified, color: Colors.green, size: 18),
                ],
              ),
              GestureDetector(
                onTap: () => _showSaveGroupSheet(context),
                child: const Icon(Icons.favorite_border,
                    color: Colors.pink, size: 28),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.location_on, size: 16, color: Colors.grey),
              Text(" $location", style: const TextStyle(color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.phone, size: 16, color: Colors.grey),
                  Text(" $phone", style: const TextStyle(color: Colors.grey)),
                  const SizedBox(width: 10),
                  const Icon(Icons.call, color: Colors.green, size: 24),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFB8860B), Color(0xFFFFD700)],
                  ),
                ),
                child: const Text("Enquire",
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SaveGroupSheet extends StatefulWidget {
  final String firmName;
  const SaveGroupSheet({super.key, required this.firmName});

  @override
  State<SaveGroupSheet> createState() => _SaveGroupSheetState();
}

class _SaveGroupSheetState extends State<SaveGroupSheet> {
  final List<String> groupNames = [
    "My Buyers",
    "My Sellers",
    "Family & Friends",
    "My List"
  ];
  final Set<String> selectedGroups = {};
  bool _isSaving = false;

  // SUPABASE SAVE FUNCTION
  Future<void> _handleSave() async {
    if (selectedGroups.isEmpty) {
      _showMessage("Please select at least one group");
      return;
    }

    setState(() => _isSaving = true);

    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;

      if (user == null) {
        _showMessage("User not logged in!");
        return;
      }

      // Preparing the list for batch insert
      final inserts = selectedGroups.map((group) => {
        'user_id': user.id,
        'group_name': group,
        // 'firm_name': widget.firmName, // Optional: if you add firm_name column to SQL
      }).toList();

      // Database-ல் சேமித்தல்
      await supabase.from('fav_groups').insert(inserts);

      if (mounted) {
        _showMessage("Saved to ${selectedGroups.length} group(s)!", isError: false);
        Navigator.pop(context); // Close sheet
      }
    } catch (e) {
      debugPrint("Save Error: $e");
      _showMessage("Failed to save data");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showMessage(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      padding: EdgeInsets.fromLTRB(
          20, 25, 20, MediaQuery.of(context).viewInsets.bottom + 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "Save ${widget.firmName} to Group",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          ...groupNames.map((name) => Column(
                children: [
                  ListTile(
                    onTap: () {
                      setState(() {
                        if (selectedGroups.contains(name)) {
                          selectedGroups.remove(name);
                        } else {
                          selectedGroups.add(name);
                        }
                      });
                    },
                    title: Text(name, style: const TextStyle(fontSize: 17)),
                    trailing: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black45, width: 2),
                        borderRadius: BorderRadius.circular(4),
                        color: selectedGroups.contains(name)
                            ? Colors.deepPurple
                            : Colors.transparent,
                      ),
                      child: selectedGroups.contains(name)
                          ? const Icon(Icons.check,
                              size: 18, color: Colors.white)
                          : null,
                    ),
                  ),
                  const Divider(height: 1),
                ],
              )),
          const SizedBox(height: 30),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF5252),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25)),
                  ),
                  child: const Text("Cancel"),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: OutlinedButton(
                  onPressed: _isSaving ? null : _handleSave,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: const Color(0xFFF3F0F8),
                    foregroundColor: Colors.deepPurple,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    side: const BorderSide(color: Colors.black12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25)),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text("Save",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}