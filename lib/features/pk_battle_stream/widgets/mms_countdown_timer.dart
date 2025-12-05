import 'package:flutter/material.dart';
import 'package:flutter_countdown_timer/current_remaining_time.dart';
import 'package:flutter_countdown_timer/flutter_countdown_timer.dart';

class MMSSCountdownTimer extends StatelessWidget {
  final int endTime;
  final TextStyle? textStyle;
  final Widget? endWidget;
  final VoidCallback? onEnd;

  const MMSSCountdownTimer({
    super.key,
    required this.endTime,
    this.textStyle,
    this.endWidget,
    this.onEnd,
  });

  String _formatDuration(Duration duration) {
    final int minutes = duration.inMinutes;
    final int seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return CountdownTimer(
      endTime: endTime,
      widgetBuilder: (_, CurrentRemainingTime? time) {
        if (time == null) {
          if (onEnd != null) onEnd!();
          return endWidget ?? const SizedBox.shrink();
        }
        final duration = Duration(
          minutes: time.min ?? 0,
          seconds: time.sec ?? 0,
        );
        return Text(_formatDuration(duration), style: textStyle);
      },
    );
  }
}