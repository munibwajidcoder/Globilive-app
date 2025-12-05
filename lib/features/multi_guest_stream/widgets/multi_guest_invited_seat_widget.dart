import 'package:flutter/material.dart';
import 'package:globilive/features/multi_guest_stream/model/multi_guest_seat_user_model.dart';
import 'package:globilive/features/multi_guest_stream/widgets/seat_profile_bottomsheet_widget.dart';
import 'package:globilive/widgets/custom_snackbar.dart';

class MultiGuestInvitedSeat extends StatelessWidget {
  final MultiGuestSeatUser user;
  final int index;
  final bool canManage;
  final bool isMuted;
  final VoidCallback? onKickOut;
  final VoidCallback? onMute;
  final VoidCallback? onReport;
  final VoidCallback? onUnmute;

  const MultiGuestInvitedSeat({
    super.key,
    required this.user,
    required this.index,
    this.canManage = false,
    this.isMuted = false,
    this.onKickOut,
    this.onMute,
    this.onReport,
    this.onUnmute,
  });

  void _showProfileBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => SeatProfileBottomSheet(user: user),
    );
  }

  void _onLongPress(BuildContext context) {
    if (!canManage) {
      showSnackbar(message: 'Only the host can manage seats', isError: true);
      return;
    }
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Actions for ${user.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              dense: true,
              leading: Icon(isMuted ? Icons.mic : Icons.mic_off),
              title: Text(isMuted ? 'Unmute' : 'Mute'),
              onTap: () {
                Navigator.pop(context);
                if (isMuted) {
                  onUnmute?.call();
                } else {
                  onMute?.call();
                }
              },
            ),
            ListTile(
              dense: true,
              leading: const Icon(Icons.remove_circle),
              title: const Text('Kick Out'),
              onTap: () {
                Navigator.pop(context);
                onKickOut?.call();
              },
            ),
            ListTile(
              dense: true,
              leading: const Icon(Icons.report),
              title: const Text('Report'),
              onTap: () {
                Navigator.pop(context);
                onReport?.call();
              },
            ),
            ListTile(
              dense: true,
              leading: const Icon(Icons.cancel),
              title: const Text('Cancel'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () => _showProfileBottomSheet(context),
      onLongPress: () => _onLongPress(context),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SizedBox.expand(
            child: ClipRRect(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Only show the image, no blur, no circle avatar, no name
                  Image.network(
                    user.image,
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    errorBuilder: (_, __, ___) => Container(
                      color: theme.colorScheme.surfaceVariant.withOpacity(0.35),
                    ),
                  ),
                  Container(color: Colors.black.withOpacity(0.18)),
                  if (isMuted)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.55),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.mic_off,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  // Removed Center with CircleAvatar and name
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
