import 'package:flutter/material.dart';
import 'package:globilive/widgets/custom_snackbar.dart';

class SelectableUser {
  final String name;
  final String image;
  final String bio;
  const SelectableUser({
    required this.name,
    required this.image,
    required this.bio,
  });
}

class MultiGuestUserSelectionBottomSheet extends StatefulWidget {
  final ValueChanged<dynamic> onUserSelected;
  final List<SelectableUser>? users;
  const MultiGuestUserSelectionBottomSheet({
    super.key,
    required this.onUserSelected,
    this.users,
  });

  @override
  State<MultiGuestUserSelectionBottomSheet> createState() =>
      _MultiGuestUserSelectionBottomSheetState();
}

class _MultiGuestUserSelectionBottomSheetState extends State<MultiGuestUserSelectionBottomSheet> {
  late List<SelectableUser> _allUsers;
  late List<SelectableUser> _visibleUsers;
  final TextEditingController _searchCtrl = TextEditingController();
  int? _selectedIndex; 

  @override
  void initState() {
    super.initState();
    _allUsers = widget.users ?? _buildDefaultUsers();
    _visibleUsers = List.of(_allUsers);
    _searchCtrl.addListener(_applyFilter);
  }

  @override
  void dispose() {
    _searchCtrl.removeListener(_applyFilter);
    _searchCtrl.dispose();
    super.dispose();
  }

  void _applyFilter() {
    final q = _searchCtrl.text.trim().toLowerCase();
    setState(() {
      if (q.isEmpty) {
        _visibleUsers = List.of(_allUsers);
      } else {
        _visibleUsers = _allUsers
            .where(
              (u) =>
                  u.name.toLowerCase().contains(q) ||
                  u.bio.toLowerCase().contains(q),
            )
            .toList();
      }
      if (_selectedIndex != null &&
          (_selectedIndex! < 0 || _selectedIndex! >= _visibleUsers.length)) {
        _selectedIndex = null;
      }
    });
  }

  void _onSelect(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _inviteSelected() {
    if (_selectedIndex == null) return;
    final selected = _visibleUsers[_selectedIndex!];
    widget.onUserSelected(selected);
    setState(() {
      _allUsers.removeWhere(
        (u) => u.name == selected.name && u.image == selected.image,
      );
      _visibleUsers.removeWhere(
        (u) => u.name == selected.name && u.image == selected.image,
      );
      _selectedIndex = null;
    });
    showSnackbar(message: '${selected.name} has been added to your stream');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: FractionallySizedBox(
        heightFactor: 0.9,
        child: Material(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          child: Stack(
            children: [
              Column(
                children: [
                  const SizedBox(height: 8),
                  Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Text(
                          'Invite a user',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceVariant,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${_visibleUsers.length}',
                            style: theme.textTheme.labelSmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      controller: _searchCtrl,
                      decoration: InputDecoration(
                        hintText: 'Search users',
                        prefixIcon: const Icon(Icons.search),
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: _visibleUsers.isEmpty
                        ? Center(
                            child: Text(
                              'No users available',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
                            itemCount: _visibleUsers.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, i) {
                              final u = _visibleUsers[i];
                              final selected = _selectedIndex == i;
                              return InkWell(
                                onTap: () => _onSelect(i),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? theme.colorScheme.primary.withOpacity(
                                            0.10,
                                          )
                                        : theme.colorScheme.surfaceVariant
                                              .withOpacity(0.35),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: selected
                                          ? theme.colorScheme.primary
                                          : theme.colorScheme.outlineVariant,
                                      width: 1,
                                    ),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 24,
                                        backgroundImage: NetworkImage(u.image),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              u.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.titleSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              u.bio,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.labelMedium
                                                  ?.copyWith(
                                                    color: theme
                                                        .colorScheme
                                                        .onSurfaceVariant,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Icon(
                                        selected
                                            ? Icons.radio_button_checked
                                            : Icons.radio_button_off,
                                        color: selected
                                            ? theme.colorScheme.primary
                                            : theme.colorScheme.outline,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _selectedIndex == null
                      ? const SizedBox.shrink()
                      : Container(
                          key: const ValueKey('invite_bar'),
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                          color: theme.colorScheme.surface,
                          child: SafeArea(
                            top: false,
                            child: SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: _inviteSelected,
                                icon: const Icon(
                                  Icons.person_add_alt_1_rounded,
                                ),
                                label: const Text('Invite'),
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  textStyle: theme.textTheme.titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<SelectableUser> _buildDefaultUsers() {
    const bios = [
      'Music lover',
      'Tech enthusiast',
      'Traveler',
      'Gamer',
      'Foodie',
      'Photographer',
      'Artist',
      'Streamer',
      'Fitness',
      'Reader',
      'Coder',
      'Designer',
    ];
    final List<SelectableUser> res = [];
    for (int i = 1; i <= 40; i++) {
      res.add(
        SelectableUser(
          name: 'User $i',
          image: 'https://i.pravatar.cc/300?img=${(i % 70) + 1}',
          bio: bios[i % bios.length],
        ),
      );
    }
    return res;
  }
}

