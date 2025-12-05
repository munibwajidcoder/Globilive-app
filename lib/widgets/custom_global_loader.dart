import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:globilive/core/constants/constants.dart';

class CustomGlobalLoader extends StatelessWidget {
  final bool isLoading;

  const CustomGlobalLoader({super.key, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    if (!isLoading) return const SizedBox.shrink();

    return Container(
      color: Colors.black.withOpacity(0.4),
      child: Center(
        child: SpinKitSpinningLines(
          color: colorScheme(context).secondary,
          size: 70,
        ),
      ),
    );
  }
}
