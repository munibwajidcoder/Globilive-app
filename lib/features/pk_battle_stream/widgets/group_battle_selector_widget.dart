import 'dart:ui';
import 'package:flutter/material.dart';

class GroupBattleSelector extends StatelessWidget {
  final Function(BattleUserModel) onSelected;
  const GroupBattleSelector({super.key, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final List<BattleUserModel> users = [
      BattleUserModel(
        name: "User 1",
        avatar: "https://i.pravatar.cc/150?img=1",
      ),
      BattleUserModel(
        name: "User 2",
        avatar: "https://i.pravatar.cc/150?img=2",
      ),
      BattleUserModel(
        name: "User 3",
        avatar: "https://i.pravatar.cc/150?img=3",
      ),
      BattleUserModel(
        name: "User 4",
        avatar: "https://i.pravatar.cc/150?img=4",
      ),
      BattleUserModel(
        name: "User 5",
        avatar: "https://i.pravatar.cc/150?img=5",
      ),
      BattleUserModel(
        name: "User 6",
        avatar: "https://i.pravatar.cc/150?img=6",
      ),
      BattleUserModel(
        name: "User 7",
        avatar: "https://i.pravatar.cc/150?img=7",
      ),
      BattleUserModel(
        name: "User 8",
        avatar: "https://i.pravatar.cc/150?img=8",
      ),
      BattleUserModel(
        name: "User 9",
        avatar: "https://i.pravatar.cc/150?img=9",
      ),
      BattleUserModel(
        name: "User 10",
        avatar: "https://i.pravatar.cc/150?img=10",
      ),
    ];
    BattleUserModel? selected;

    return StatefulBuilder(
      builder: (context, setState) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            color: Theme.of(context).colorScheme.surface,
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Select a user for Group Battle",
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: users.length,
                      separatorBuilder: (_, __) =>
                          Divider(height: 1, color: Colors.white12),
                      itemBuilder: (context, index) {
                        final user = users[index];
                        final isSelected = selected == user;
                        return ListTile(
                          leading: CircleAvatar(
                            radius: 22,
                            backgroundColor: Colors.grey[300],
                            backgroundImage: NetworkImage(user.avatar),
                          ),
                          title: Text(
                            user.name,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                          trailing: isSelected
                              ? Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: 26,
                                )
                              : null,
                          onTap: () {
                            setState(() {
                              selected = user;
                            });
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    if (selected != null)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.primary.withOpacity(0.85),
                            foregroundColor: Theme.of(
                              context,
                            ).colorScheme.onPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                            onSelected(selected!);
                          },
                          child: const Text("Invite"),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BattleUserModel {
  final String name;
  final String avatar;
  BattleUserModel({required this.name, required this.avatar});
}
