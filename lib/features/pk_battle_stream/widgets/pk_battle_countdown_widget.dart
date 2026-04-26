import 'dart:async';
import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/firebase_services/providers/live_stream_provider.dart';
import 'package:globilive/firebase_services/services/pk_invite_service.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:provider/provider.dart';

class PkBattleCountdown extends StatefulWidget {
  final int initialCountdown;
  final String inviteId;
  const PkBattleCountdown({super.key, this.initialCountdown = 5, required this.inviteId});

  @override
  State<PkBattleCountdown> createState() => _PkBattleCountdownState();
}

class _PkBattleCountdownState extends State<PkBattleCountdown> {
  late int countdown;
  Timer? timer;
  StreamSubscription? _statusSubscription;
  final PkInviteService _inviteService = PkInviteService();

  @override
  void initState() {
    super.initState();
    countdown = widget.initialCountdown;
    _listenToInviteStatus();
  }

  void _listenToInviteStatus() {
    debugPrint("📡 Listening to PK invite status for: ${widget.inviteId}");
    _statusSubscription = _inviteService.listenToInvite(widget.inviteId).listen((invite) {
      if (invite == null) {
        debugPrint("⚠️ Invite not found: ${widget.inviteId}");
        return;
      }

      debugPrint("🔔 PK Invite status updated: ${invite.status}");

      if (invite.status == PkInviteStatus.accepted) {
        debugPrint("✅ Invite accepted! Starting countdown...");
        _startTimer(invite);
      } else if (invite.status == PkInviteStatus.declined) {
        debugPrint("❌ Invite declined by opponent.");
        if (mounted) {
          showSnackbar(message: "PK Invite Declined", isError: true);
          Navigator.pop(context);
        }
      }
    }, onError: (e) {
      debugPrint("❌ Error listening to invite status: $e");
    });
  }

  void _startTimer(PkInvite invite) {
    if (timer != null && timer!.isActive) return; // Prevent multiple timers
    
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (countdown > 1) {
        if (mounted) setState(() => countdown--);
      } else {
        t.cancel();
        if (mounted) {
          debugPrint("🚀 Countdown finished. Linking stream and navigating...");
          
          final provider = context.read<LiveStreamProvider>();
          
          // Update our own stream to PK mode and save opponent info for our viewers
          provider.linkStreamToPk(
            pkChannelId: provider.currentStreamId ?? '',
            opponentName: invite.inviteeName,
            opponentImage: invite.inviteeAvatar,
          );
          
          Navigator.pushReplacementNamed(
            context,
            AppRouteNames.streamerPkMatchScreen,
          );
        }
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    _statusSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(AppImages.audiolivebakground),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            decoration: BoxDecoration(
              color: colors.surface.withOpacity(0.2),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Your PK Battle is going\nto start In",
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.onPrimary,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 24),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: Text(
                    "$countdown",
                    key: ValueKey(countdown),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.displayLarge?.copyWith(
                      fontSize: 120,
                      fontWeight: FontWeight.bold,
                      color: colors.onPrimary,
                      shadows: [
                        Shadow(
                          blurRadius: 12,
                          color: Colors.black.withOpacity(0.4),
                          offset: const Offset(2, 4),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
