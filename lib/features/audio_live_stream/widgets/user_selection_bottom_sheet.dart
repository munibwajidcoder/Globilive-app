import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:globilive/firebase_services/model/user_model.dart';
import 'package:globilive/widgets/custom_snackbar.dart';

/// A live Firestore-backed user that can be invited to a seat.
class SelectableUser {
  final String uid;
  final String name;
  final String image;
  final String bio;

  const SelectableUser({
    required this.uid,
    required this.name,
    required this.image,
    required this.bio,
  });

  factory SelectableUser.fromUserModel(UserModel u) => SelectableUser(
        uid: u.userId ?? '',
        name: u.name ?? 'Unknown',
        image: u.profilePicture ?? '',
        bio: u.bio ?? '',
      );
}

/// Bottom sheet that loads real app users from Firestore and lets the host
/// invite one of them to an audio/multi-guest stream seat.
///
/// Already-invited UIDs can be passed via [excludeUids] to hide duplicates.
class UserSelectionBottomSheet extends StatefulWidget {
  final ValueChanged<SelectableUser> onUserSelected;

  /// UIDs that are already seated — they are filtered out of the list.
  final Set<String> excludeUids;

  const UserSelectionBottomSheet({
    super.key,
    required this.onUserSelected,
    this.excludeUids = const {},
  });

  @override
  State<UserSelectionBottomSheet> createState() =>
      _UserSelectionBottomSheetState();
}

class _UserSelectionBottomSheetState extends State<UserSelectionBottomSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  final String _currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';

  List<SelectableUser> _allUsers = [];
  List<SelectableUser> _visible = [];
  bool _loading = true;
  int? _selectedIndex;

  @override
  void initState() {
    super.initState();
    _loadUsers();
    _searchCtrl.addListener(_applyFilter);
  }

  @override
  void dispose() {
    _searchCtrl
      ..removeListener(_applyFilter)
      ..dispose();
    super.dispose();
  }

  // ── Firestore fetch ───────────────────────────────────────────────────────

  Future<void> _loadUsers() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('globiliveUsers')
          .where('isOnline', isEqualTo: true)
          .limit(100)
          .get();

      final users = snap.docs
          .map((d) => UserModel.fromMap(d.data()))
          .where((u) =>
              u.userId != null &&
              u.userId != _currentUid &&
              !widget.excludeUids.contains(u.userId))
          .map((u) => SelectableUser.fromUserModel(u))
          .toList();

      // If very few online users, fall back to all users (offline-tolerant)
      final list = users.isNotEmpty ? users : await _fallbackAllUsers();

      if (mounted) {
        setState(() {
          _allUsers = list;
          _visible = List.of(list);
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint('UserSelectionBottomSheet: Firestore error: $e');
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<List<SelectableUser>> _fallbackAllUsers() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('globiliveUsers')
          .limit(100)
          .get();
      return snap.docs
          .map((d) => UserModel.fromMap(d.data()))
          .where((u) =>
              u.userId != null &&
              u.userId != _currentUid &&
              !widget.excludeUids.contains(u.userId))
          .map((u) => SelectableUser.fromUserModel(u))
          .toList();
    } catch (_) {
      return [];
    }
  }

  // ── Search filter ─────────────────────────────────────────────────────────

  void _applyFilter() {
    final q = _searchCtrl.text.trim().toLowerCase();
    setState(() {
      _visible = q.isEmpty
          ? List.of(_allUsers)
          : _allUsers
              .where((u) =>
                  u.name.toLowerCase().contains(q) ||
                  u.bio.toLowerCase().contains(q))
              .toList();
      if (_selectedIndex != null &&
          (_selectedIndex! < 0 || _selectedIndex! >= _visible.length)) {
        _selectedIndex = null;
      }
    });
  }

  // ── Actions ───────────────────────────────────────────────────────────────

  void _onSelect(int index) => setState(() => _selectedIndex = index);

  void _inviteSelected() {
    if (_selectedIndex == null) return;
    final selected = _visible[_selectedIndex!];

    // Remove from local list so same user isn't invited twice
    setState(() {
      _allUsers.removeWhere((u) => u.uid == selected.uid);
      _visible.removeWhere((u) => u.uid == selected.uid);
      _selectedIndex = null;
    });

    widget.onUserSelected(selected);
    showSnackbar(message: '${selected.name} has been invited to your stream 🎙️');
    Navigator.of(context).pop();
  }

  // ── UI ────────────────────────────────────────────────────────────────────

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
                  // Drag handle
                  Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Header row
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
                        // Live user count badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _loading
                                ? theme.colorScheme.surfaceVariant
                                : theme.colorScheme.primary.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: _loading
                              ? SizedBox(
                                  width: 12,
                                  height: 12,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: theme.colorScheme.primary,
                                  ),
                                )
                              : Text(
                                  '${_visible.length} online',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Search field
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      controller: _searchCtrl,
                      decoration: InputDecoration(
                        hintText: 'Search by name or bio',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  _applyFilter();
                                },
                              )
                            : null,
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // List area
                  Expanded(child: _buildList(theme)),
                ],
              ),

              // Floating Invite bar
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _selectedIndex == null
                      ? const SizedBox.shrink()
                      : _buildInviteBar(theme),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList(ThemeData theme) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_visible.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.person_off_outlined,
                size: 48, color: theme.colorScheme.outlineVariant),
            const SizedBox(height: 12),
            Text(
              _searchCtrl.text.isNotEmpty
                  ? 'No users match your search'
                  : 'No users available right now',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
      itemCount: _visible.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final u = _visible[i];
        final selected = _selectedIndex == i;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _onSelect(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: selected
                  ? theme.colorScheme.primary.withOpacity(0.10)
                  : theme.colorScheme.surfaceVariant.withOpacity(0.35),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outlineVariant,
                width: selected ? 1.5 : 1,
              ),
            ),
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                // Avatar
                CircleAvatar(
                  radius: 24,
                  backgroundColor: theme.colorScheme.surfaceVariant,
                  backgroundImage:
                      u.image.isNotEmpty ? NetworkImage(u.image) : null,
                  child: u.image.isEmpty
                      ? Text(
                          u.name.isNotEmpty
                              ? u.name[0].toUpperCase()
                              : '?',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        )
                      : null,
                ),
                const SizedBox(width: 12),

                // Name + bio
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              u.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          // Online dot
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: Color(0xFF00B894),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                      if (u.bio.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          u.bio,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(width: 12),
                // Radio indicator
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
    );
  }

  Widget _buildInviteBar(ThemeData theme) {
    final u = _visible[_selectedIndex!];
    return Container(
      key: const ValueKey('invite_bar'),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: theme.colorScheme.surfaceVariant,
              backgroundImage:
                  u.image.isNotEmpty ? NetworkImage(u.image) : null,
              child: u.image.isEmpty
                  ? Text(
                      u.name.isNotEmpty ? u.name[0].toUpperCase() : '?',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Invite ${u.name}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton.icon(
              onPressed: _inviteSelected,
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text('Invite'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    vertical: 12, horizontal: 20),
                textStyle: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
