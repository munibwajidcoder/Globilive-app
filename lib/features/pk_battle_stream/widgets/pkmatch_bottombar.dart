import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/pk_battle_stream/models/chatmodal.dart';
import 'package:globilive/widgets/gifts_bottomsheet.dart';
import 'package:globilive/widgets/heart_pop_animation_widget.dart';
import 'package:globilive/widgets/custom_textform_field.dart';

class PkMatchBottomBar extends StatefulWidget {
  final GlobalKey<HeartPopWidgetState> heartpopkey;
  final Function(ChatMessage) onSendMessage;
  const PkMatchBottomBar({
    super.key,
    required this.heartpopkey,
    required this.onSendMessage,
  });

  @override
  State<PkMatchBottomBar> createState() => _PkMatchBottomBarState();
}

class _PkMatchBottomBarState extends State<PkMatchBottomBar> {
  final TextEditingController messageController = TextEditingController();

  void _sendMessage() {
    if (messageController.text.isNotEmpty) {
      widget.onSendMessage(
        ChatMessage(username: "You", message: messageController.text),
      );
      messageController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          color: Colors.transparent,
          child: Row(
            children: [
              Expanded(
                child: CustomTextField(
                  textColor: colorScheme(context).onSurface,
                  controller: messageController,
                  fillColor: Colors.white,
                  borderColor: colorScheme(context).surface,
                  hintText: 'Enter comment here',
                  suffixIcon: IconButton(
                    onPressed: _sendMessage,
                    icon: Icon(Icons.send_rounded, color: AppColors.appPurple),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              StartAnimationButton(
                onPressed: () {
                  widget.heartpopkey.currentState?.playAnimation();
                },
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) {
                      return SizedBox(
                        height: MediaQuery.of(context).size.height * 0.7,
                        child: const GiftsBottomSheet(),
                      );
                    },
                  );
                },
                icon: SvgPicture.asset(AppIcon.giftScreenIcon),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
