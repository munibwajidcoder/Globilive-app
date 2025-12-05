import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/constants.dart';

class LiveGoalBottomSheet extends StatefulWidget {
  const LiveGoalBottomSheet({super.key});

  @override
  State<LiveGoalBottomSheet> createState() => _LiveGoalBottomSheetState();
}

class _LiveGoalBottomSheetState extends State<LiveGoalBottomSheet> {
  late TextEditingController _goalController;
  bool _autoAddGoal = false;

  @override
  void initState() {
    super.initState();
    _goalController = TextEditingController(
      text: 'Help me achieve my first goal and I\'ll sing a song.',
    );
  }

  @override
  void dispose() {
    _goalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme(context).onSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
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
              // Header with close button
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
              // Goal expiry info
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  'The goal will expire in 4 hours.',
                  style: textTheme(context).bodySmall?.copyWith(
                    color: colorScheme(context).onPrimary.withOpacity(0.6),
                    fontSize: 13,
                  ),
                ),
              ),
              const Divider(height: 1, color: Colors.white10),
              const SizedBox(height: 16),

              // Describe your goal section
              Text(
                'Describe your goal',
                style: textTheme(context).labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme(context).onPrimary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 12),

              // Text field for goal
              TextField(
                controller: _goalController,
                maxLines: 3,
                style: textTheme(
                  context,
                ).bodySmall?.copyWith(color: colorScheme(context).onPrimary),
                decoration: InputDecoration(
                  hintText: 'Describe your goal here...',
                  hintStyle: textTheme(context).bodySmall?.copyWith(
                    color: colorScheme(context).onPrimary.withOpacity(0.4),
                  ),
                  filled: true,
                  fillColor: AppColors.surfaceGrey.withOpacity(0.15),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: colorScheme(context).primary.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: colorScheme(context).primary.withOpacity(0.2),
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

              // Total Gifts section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Gifts: 1',
                    style: textTheme(context).labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme(context).onPrimary,
                      fontSize: 14,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      // Add more gifts
                    },
                    label: Text(
                      'Gift',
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

              // Gift card (Flowers)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceGrey.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: colorScheme(context).primary.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    // Gift icon/avatar
                    Container(
                      height: 50,
                      width: 50,
                      decoration: BoxDecoration(
                        color: AppColors.appRed.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Center(
                        child: Text('🌸', style: TextStyle(fontSize: 24)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Gift details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Flowers',
                            style: textTheme(context).labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colorScheme(context).onPrimary,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Recommended based on your goal history.',
                            style: textTheme(context).bodySmall?.copyWith(
                              color: colorScheme(
                                context,
                              ).onPrimary.withOpacity(0.5),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Gift count
                    Column(
                      children: [
                        Text(
                          '1',
                          style: textTheme(context).labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colorScheme(context).onPrimary,
                            fontSize: 16,
                          ),
                        ),
                        Icon(
                          Icons.edit,
                          size: 14,
                          color: colorScheme(
                            context,
                          ).onPrimary.withOpacity(0.6),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () {
                        // Remove gift
                      },
                      icon: Icon(
                        Icons.close,
                        size: 18,
                        color: colorScheme(context).onPrimary.withOpacity(0.5),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Auto-add goal toggle
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 12,
                ),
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
                            style: textTheme(context).labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colorScheme(context).onPrimary,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Add this LIVE goal to all your future LIVE streams. You can change it anytime.',
                            style: textTheme(context).bodySmall?.copyWith(
                              color: colorScheme(
                                context,
                              ).onPrimary.withOpacity(0.5),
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
                        onChanged: (value) {
                          setState(() {
                            _autoAddGoal = value;
                          });
                        },
                        activeColor: const Color(0xFF00D4AA),
                        inactiveThumbColor: AppColors.textGrey,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Confirm button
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
                  onPressed: () {
                    // Handle confirm
                    Navigator.pop(context);
                  },
                  child: Text(
                    'Confirm',
                    style: textTheme(context).labelMedium?.copyWith(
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
