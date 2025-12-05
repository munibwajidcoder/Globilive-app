import 'package:flutter/material.dart';
import 'package:globilive/features/pk_battle_stream/widgets/pk_battle_countdown_widget.dart';
import 'package:globilive/widgets/custom_snackbar.dart';

class PkBattleInviteBottomSheet extends StatefulWidget {
  const PkBattleInviteBottomSheet({super.key});

  @override
  State<PkBattleInviteBottomSheet> createState() =>
      _PkBattleInviteBottomSheetState();
}

class _PkBattleInviteBottomSheetState extends State<PkBattleInviteBottomSheet> {
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, String>> streamers = [
    {"name": "Ali Khan", "image": "https://i.pravatar.cc/150?img=1"},
    {"name": "Sara Malik", "image": "https://i.pravatar.cc/150?img=2"},
    {"name": "John Smith", "image": "https://i.pravatar.cc/150?img=3"},
    {"name": "Zara Sheikh", "image": "https://i.pravatar.cc/150?img=4"},
    {"name": "Bilal Ahmed", "image": "https://i.pravatar.cc/150?img=5"},
    {"name": "Ayesha Noor", "image": "https://i.pravatar.cc/150?img=6"},
    {"name": "Usman Raza", "image": "https://i.pravatar.cc/150?img=7"},
    {"name": "Maria Khan", "image": "https://i.pravatar.cc/150?img=8"},
    {"name": "Hamza Ali", "image": "https://i.pravatar.cc/150?img=9"},
    {"name": "Nida Yasir", "image": "https://i.pravatar.cc/150?img=10"},
  ];

  String selectedUser = "";

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, controller) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 50,
              height: 6,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(12),
              ),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: "Search streamer...",
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            // List of Streamers
            Expanded(
              child: ListView.builder(
                controller: controller,
                itemCount: streamers.length,
                itemBuilder: (context, index) {
                  final user = streamers[index];
                  final isSelected = selectedUser == user["name"];

                  if (_searchController.text.isNotEmpty &&
                      !user["name"]!.toLowerCase().contains(
                        _searchController.text.toLowerCase(),
                      )) {
                    return const SizedBox.shrink();
                  }

                  return ListTile(
                    leading: CircleAvatar(
                      backgroundImage: NetworkImage(user["image"]!),
                      radius: 25,
                    ),
                    title: Text(
                      user["name"]!,
                      style: const TextStyle(fontSize: 16),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : null,
                    onTap: () {
                      setState(() {
                        selectedUser = user["name"]!;
                      });
                    },
                  );
                },
              ),
            ),

            // Fixed Invite Button at Bottom
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: selectedUser.isNotEmpty
                      ? Colors.blue
                      : Colors.grey,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: selectedUser.isNotEmpty
                    ? () {
                        showSnackbar(message: "Invite sent to $selectedUser");
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const PkBattleCountdown(initialCountdown: 3),
                          ),
                        );
                      }
                    : null,
                child: Text(
                  selectedUser.isNotEmpty
                      ? "Invite $selectedUser"
                      : "Select a user to invite",
                  style: const TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
