import 'package:flutter/material.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/widgets/custom_snackbar.dart';

enum StreamMode { audio, multiGuest }

/// A rich bottom sheet that lets the host visually switch between
/// Audio Stream and Multi-Guest Video Stream.
///
/// Usage:
/// ```dart
/// showStreamModeSwitcher(context, currentMode: StreamMode.audio, seatCount: 4);
/// ```
void showStreamModeSwitcher(
  BuildContext context, {
  required StreamMode currentMode,
  required int seatCount,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _StreamModeSwitcherSheet(
      currentMode: currentMode,
      seatCount: seatCount,
    ),
  );
}

class _StreamModeSwitcherSheet extends StatefulWidget {
  final StreamMode currentMode;
  final int seatCount;

  const _StreamModeSwitcherSheet({
    required this.currentMode,
    required this.seatCount,
  });

  @override
  State<_StreamModeSwitcherSheet> createState() =>
      _StreamModeSwitcherSheetState();
}

class _StreamModeSwitcherSheetState extends State<_StreamModeSwitcherSheet> {
  late StreamMode _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.currentMode;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(100),
            ),
          ),
          const SizedBox(height: 20),

          // Title
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF6C5CE7).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.swap_horiz_rounded,
                  color: Color(0xFF6C5CE7),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Switch Stream Mode',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                  Text(
                    'Choose how your live stream runs',
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Mode cards
          _ModeCard(
            icon: Icons.mic_rounded,
            color: const Color(0xFF00B894),
            title: 'Audio Only',
            subtitle: 'Voice-based stream with a seat grid.\nNo video — great for podcasts & discussions.',
            badge: 'Low data usage',
            badgeColor: const Color(0xFF00B894),
            isSelected: _selected == StreamMode.audio,
            isCurrent: widget.currentMode == StreamMode.audio,
            onTap: () => setState(() => _selected = StreamMode.audio),
          ),
          const SizedBox(height: 14),
          _ModeCard(
            icon: Icons.video_camera_front_rounded,
            color: const Color(0xFF6C5CE7),
            title: 'Multi-Guest Video',
            subtitle: 'Video stream with multiple visible guests.\nIdeal for panels, collabs & group shows.',
            badge: 'HD Video + Audio',
            badgeColor: const Color(0xFF6C5CE7),
            isSelected: _selected == StreamMode.multiGuest,
            isCurrent: widget.currentMode == StreamMode.multiGuest,
            onTap: () => setState(() => _selected = StreamMode.multiGuest),
          ),
          const SizedBox(height: 28),

          // Action button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _selected == widget.currentMode
                  ? null
                  : () => _confirm(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C5CE7),
                disabledBackgroundColor: Colors.grey[200],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: Text(
                _selected == widget.currentMode
                    ? 'Already in this mode'
                    : 'Switch to ${_selected == StreamMode.audio ? "Audio Only" : "Multi-Guest Video"}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: _selected == widget.currentMode
                      ? Colors.grey[400]
                      : Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your current guests and seat layout will be preserved.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }

  void _confirm(BuildContext context) {
    Navigator.pop(context); // close sheet

    final targetRoute = _selected == StreamMode.audio
        ? AppRouteNames.streamerAudioLiveStreamScreen
        : AppRouteNames.streamerMultiGuestLiveStreamscreen;

    final modeLabel = _selected == StreamMode.audio
        ? 'Audio Only'
        : 'Multi-Guest Video';

    Navigator.pushReplacementNamed(
      context,
      targetRoute,
      arguments: {'seats': widget.seatCount},
    );

    showSnackbar(message: 'Switched to $modeLabel stream 🎙️');
  }
}

class _ModeCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String badge;
  final Color badgeColor;
  final bool isSelected;
  final bool isCurrent;
  final VoidCallback onTap;

  const _ModeCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.badgeColor,
    required this.isSelected,
    required this.isCurrent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.06) : Colors.grey[50],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color : Colors.grey[200]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(width: 14),

            // Text block
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? color : const Color(0xFF1A1A2E),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (isCurrent)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'CURRENT',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey[600],
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey[500], height: 1.4),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: badgeColor.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: badgeColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Radio indicator
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? color : Colors.grey[300]!,
                  width: 2,
                ),
                color: isSelected ? color : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
