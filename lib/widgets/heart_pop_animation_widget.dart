import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:lottie/lottie.dart';

class HeartPopWidget extends StatefulWidget {
  const HeartPopWidget({super.key});

  @override
  State<HeartPopWidget> createState() => HeartPopWidgetState();
}

class HeartPopWidgetState extends State<HeartPopWidget>
    with TickerProviderStateMixin {
  late AnimationController _heartPopController;

  @override
  void initState() {
    super.initState();
    _heartPopController = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _heartPopController.dispose();
    super.dispose();
  }

  // Method to play the animation
  void playAnimation() {
    _heartPopController.reset();
    _heartPopController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Lottie.asset(
      AppAnimations.heartPop,
      controller: _heartPopController,
      fit: BoxFit.fill,
      repeat: false,
      onLoaded: (composition) {
        _heartPopController.duration = composition.duration;
      },
    );
  }
}

class StartAnimationButton extends StatelessWidget {
  final VoidCallback onPressed;

  const StartAnimationButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: SvgPicture.asset(AppIcon.heartAnimationIcon),
      iconSize: 40,
    );
  }
}
