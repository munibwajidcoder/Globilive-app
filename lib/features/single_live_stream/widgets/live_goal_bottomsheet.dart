import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/widgets/custom_snackbar.dart';

class LiveGoalBottomSheet extends StatefulWidget {
  const LiveGoalBottomSheet({super.key});

  @override
  State<LiveGoalBottomSheet> createState() => _LiveGoalBottomSheetState();
}

class _LiveGoalBottomSheetState extends State<LiveGoalBottomSheet> {
  late TextEditingController _goalController;
  bool _autoAddGoal = false;
  bool _isSaving = false;
  bool _isLoading = true;

  // Persisted goal data loaded from Firestore
  String? _existingGoalId;
  int _giftCount = 1;

  static const String _giftEmoji = '🌸';
  static const String _giftName = 'Flowers';

  @override
  void initState() {
    super.initState();
    _goalController = TextEditingController();
    _loadExistingGoal();
  }

  @override
  void dispose() {
    _goalController.dispose();
    super.dispose();
  }

  // ── Firestore ─────────────────────────────────────────────────────────────

  Future<void> _loadExistingGoal() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      setState(() => _isLoading = false);
      return;
    }
    try {
      final snap = await FirebaseFirestore.instance
          .collection('globiliveUsers')
          .doc(uid)
          .collection('liveGoals')
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();

      if (snap.docs.isNotEmpty) {
        final data = snap.docs.first.data();
        _existingGoalId = snap.docs.first.id;
        _goalController.text = data['goal'] ?? '';
        _autoAddGoal = data['autoAdd'] ?? false;
        _giftCount = data['giftCount'] ?? 1;
      } else {
        // Default text for first-time users
        _goalController.text =
            'Help me achieve my first goal and I\'ll sing a song.';
      }
    } catch (e) {
      debugPrint('LiveGoalBottomSheet load error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveGoal() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final goal = _goalController.text.trim();
    if (goal.isEmpty) {
      showSnackbar(message: 'Please describe your goal first', isError: true);
      return;
    }

    setState(() => _isSaving = true);
    try {
      final payload = {
        'goal': goal,
        'autoAdd': _autoAddGoal,
        'giftCount': _giftCount,
        'giftEmoji': _giftEmoji,
        'giftName': _giftName,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      final ref = FirebaseFirestore.instance
          .collection('globiliveUsers')
          .doc(uid)
          .collection('liveGoals');

      if (_existingGoalId != null) {
        await ref.doc(_existingGoalId).update(payload);
      } else {
        final newDoc = await ref.add({
          ...payload,
          'createdAt': FieldValue.serverTimestamp(),
        });
        _existingGoalId = newDoc.id;
      }

      showSnackbar(message: 'LIVE goal saved ✅');
      if (mounted) Navigator.pop(context);
    } catch (e) {
      debugPrint('LiveGoalBottomSheet save error: $e');
      showSnackbar(message: 'Failed to save goal. Try again.', isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // ── UI ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme(context).onSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: _isLoading
          ? const SizedBox(
              height: 200,
              child: Center(child: CircularProgressIndicator()),
            )
          : SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 20,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Header ──────────────────────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Edit your LIVE goal',
                          style: textTheme(context).titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colorScheme(context).onPrimary,
                                fontSize: 18,
                              ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(
                            Icons.close,
                            color: colorScheme(context).onPrimary,
                            size: 24,
                          ),
                        ),
                      ],
                    ),

                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        'The goal will expire in 4 hours.',
                        style: textTheme(context).bodySmall?.copyWith(
                              color: colorScheme(context)
                                  .onPrimary
                                  .withOpacity(0.6),
                              fontSize: 13,
                            ),
                      ),
                    ),
                    const Divider(height: 1, color: Colors.white10),
                    const SizedBox(height: 16),

                    // ── Goal description ─────────────────────────────────
                    Text(
                      'Describe your goal',
                      style: textTheme(context).labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colorScheme(context).onPrimary,
                            fontSize: 14,
                          ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _goalController,
                      maxLines: 3,
                      maxLength: 200,
                      style: textTheme(context).bodySmall?.copyWith(
                            color: colorScheme(context).onPrimary,
                          ),
                      decoration: InputDecoration(
                        hintText: 'Describe your goal here…',
                        hintStyle: textTheme(context).bodySmall?.copyWith(
                              color: colorScheme(context)
                                  .onPrimary
                                  .withOpacity(0.4),
                            ),
                        filled: true,
                        fillColor: AppColors.surfaceGrey.withOpacity(0.15),
                        counterStyle: TextStyle(
                          color: colorScheme(context)
                              .onPrimary
                              .withOpacity(0.4),
                          fontSize: 11,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: colorScheme(context)
                                .primary
                                .withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: colorScheme(context)
                                .primary
                                .withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: colorScheme(context).primary,
                            width: 1.5,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Total Gifts row ──────────────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Gifts: $_giftCount',
                          style: textTheme(context).labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colorScheme(context).onPrimary,
                                fontSize: 14,
                              ),
                        ),
                        TextButton.icon(
                          onPressed: () =>
                              setState(() => _giftCount++),
                          label: Text(
                            'Add Gift',
                            style: textTheme(context).labelSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme(context).onPrimary,
                                  fontSize: 13,
                                ),
                          ),
                          icon: Icon(
                            Icons.add,
                            color: colorScheme(context).onPrimary,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // ── Gift card ────────────────────────────────────────
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceGrey.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: colorScheme(context)
                              .primary
                              .withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            height: 50,
                            width: 50,
                            decoration: BoxDecoration(
                              color: AppColors.appRed.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Center(
                              child: Text(
                                _giftEmoji,
                                style: TextStyle(fontSize: 24),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _giftName,
                                  style: textTheme(context)
                                      .labelMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color:
                                            colorScheme(context).onPrimary,
                                        fontSize: 14,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Recommended based on your goal history.',
                                  style: textTheme(context)
                                      .bodySmall
                                      ?.copyWith(
                                        color: colorScheme(context)
                                            .onPrimary
                                            .withOpacity(0.5),
                                        fontSize: 12,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          // ── +/- gift counter ──────────────────────────
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  if (_giftCount > 1) {
                                    setState(() => _giftCount--);
                                  }
                                },
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: Colors.white10,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.remove,
                                    size: 16,
                                    color: colorScheme(context).onPrimary,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8),
                                child: Text(
                                  '$_giftCount',
                                  style: textTheme(context)
                                      .labelMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color:
                                            colorScheme(context).onPrimary,
                                        fontSize: 16,
                                      ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => setState(() => _giftCount++),
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: Colors.white10,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.add,
                                    size: 16,
                                    color: colorScheme(context).onPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Auto-add toggle ──────────────────────────────────
                    Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceGrey.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Add this LIVE goal automatically',
                                  style: textTheme(context)
                                      .labelMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color:
                                            colorScheme(context).onPrimary,
                                        fontSize: 14,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Add this LIVE goal to all your future LIVE streams. You can change it anytime.',
                                  style: textTheme(context)
                                      .bodySmall
                                      ?.copyWith(
                                        color: colorScheme(context)
                                            .onPrimary
                                            .withOpacity(0.5),
                                        fontSize: 12,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Transform.scale(
                            scale: 0.9,
                            child: Switch(
                              value: _autoAddGoal,
                              onChanged: (v) =>
                                  setState(() => _autoAddGoal = v),
                              activeColor: const Color(0xFF00D4AA),
                              inactiveThumbColor: AppColors.textGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ── Confirm button ───────────────────────────────────
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.appRed,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        onPressed: _isSaving ? null : _saveGoal,
                        child: _isSaving
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                'Confirm',
                                style: textTheme(context)
                                    .labelMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      fontSize: 16,
                                    ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
    );
  }
}
