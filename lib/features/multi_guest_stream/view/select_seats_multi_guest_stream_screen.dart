import 'dart:async';
import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/theme/colorscheme.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/widgets/custom_elevated_button.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:globilive/widgets/stream_countdown_widget.dart';

import 'package:globilive/firebase_services/providers/live_stream_provider.dart';
import 'package:globilive/features/explore/models/stream_model.dart';
import 'package:provider/provider.dart';

class SelectSeatsMultiGuestStreamScreen extends StatefulWidget {
  const SelectSeatsMultiGuestStreamScreen({super.key});

  @override
  State<SelectSeatsMultiGuestStreamScreen> createState() =>
      _SelectSeatsMultiGuestStreamScreenState();
}

class _SelectSeatsMultiGuestStreamScreenState
    extends State<SelectSeatsMultiGuestStreamScreen> {
  int? selectedSeats;
  final List<int> seatOptions = [2, 4, 9, 13, 16];
  int countdown = 0;

  void _startCountdown() {
    setState(() {
      countdown = 3;
    });
    Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (countdown > 1) {
        setState(() {
          countdown--;
        });
      } else {
        timer.cancel();
        try {
          await context.read<LiveStreamProvider>().startStream(
                title: "Multi Guest Stream",
                type: StreamType.multi,
              );
          if (mounted) {
            showSnackbar(
              message: "Your stream has been started",
              isError: false,
            );
            Future.delayed(const Duration(seconds: 1), () {
              Navigator.pushReplacementNamed(
                context,
                AppRouteNames.streamerMultiGuestLiveStreamscreen,
                arguments: {"seats": selectedSeats},
              );
            });
          }
        } catch (e) {
          showSnackbar(message: "Error starting stream: $e", isError: true);
          if (mounted) Navigator.pop(context);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: countdown > 0
          ? StreamCountdown(countdown: countdown)
          : Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(AppImages.audiolivebakground),
                  fit: BoxFit.cover,
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 40,
                    right: 16,
                    child: CircleAvatar(
                      backgroundColor: Colors.black54,
                      radius: 20,
                      child: IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: Icon(
                          Icons.close,
                          color: colorSchemeLight.surface,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Select Seats",
                          style: Theme.of(context).textTheme.displayLarge
                              ?.copyWith(
                                color: colorSchemeLight.surface,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 30),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 16,
                          runSpacing: 16,
                          children: seatOptions.map((seat) {
                            final isSelected = selectedSeats == seat;
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedSeats = seat;
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                width: 100,
                                height: 70,
                                decoration: BoxDecoration(
                                  shape: BoxShape.rectangle,
                                  gradient: isSelected
                                      ? LinearGradient(
                                          colors: [
                                            colorSchemeLight.primary,
                                            colorSchemeLight.secondary,
                                          ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        )
                                      : null,
                                  color: isSelected
                                      ? null
                                      : Colors.black.withOpacity(0.5),
                                  border: Border.all(
                                    color: isSelected
                                        ? colorSchemeLight.primary
                                        : Colors.white24,
                                    width: 2,
                                  ),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: colorSchemeLight.primary
                                                .withOpacity(0.6),
                                            blurRadius: 12,
                                            spreadRadius: 2,
                                          ),
                                        ]
                                      : [],
                                ),
                                child: Center(
                                  child: Text(
                                    seat.toString(),
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: colorSchemeLight.surface,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: 40,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: CustomElevatedButton(
                          borderRadius: 30,
                          text: "Continue",
                          onPressed: () {
                            if (selectedSeats == null) {
                              showSnackbar(
                                message: "Please select a seat option",
                                isError: true,
                              );
                              return;
                            }
                            _startCountdown();
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
