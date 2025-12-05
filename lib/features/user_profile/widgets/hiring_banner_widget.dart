import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:globilive/core/constants/app_images.dart';

class HiringBannerCarousel extends StatelessWidget {
  const HiringBannerCarousel({super.key});

  @override
  Widget build(BuildContext context) {
    // 🧩 Banner Data
    final List<Map<String, dynamic>> hiringBanners = [
      {
        'title': 'We are Hiring Super Admins\nContact us now to get your seat!',
        'email': 'globilive777@gmail.com',
        'phones': ['+447514757338', '+923136536046'],
      },
      {
        'title': 'We are Hiring TopUp Agents\nContact us now to get your seat!',
        'email': 'globilive777@gmail.com',
        'phones': ['+447514757338', '+923136536046'],
      },
      {
        'title': 'We are Hiring Agencies\nContact us now to get your seat!',
        'email': 'globilive777@gmail.com',
        'phones': ['+447514757338', '+923136536046'],
      },
    ];

    // 🌈 Generate smooth gradient transitions
    final List<List<Color>> bannerGradients = [];
    Color currentColor = const Color(0xFF6A11CB); // Start color
    for (int i = 0; i < hiringBanners.length; i++) {
      final nextColor = Color.lerp(
        currentColor,
        Colors.primaries[i % Colors.primaries.length],
        0.6,
      )!;
      bannerGradients.add([currentColor, nextColor]);
      currentColor = nextColor;
    }

    return CarouselSlider(
      options: CarouselOptions(
        height: 180,
        autoPlay: true,
        enlargeCenterPage: true,
        viewportFraction: 0.9,
        enableInfiniteScroll: true,
        autoPlayInterval: const Duration(seconds: 4),
        autoPlayAnimationDuration: const Duration(milliseconds: 800),
        autoPlayCurve: Curves.fastOutSlowIn,
      ),
      items: List.generate(hiringBanners.length, (index) {
        final data = hiringBanners[index];
        final gradientColors = bannerGradients[index % bannerGradients.length];
        final Color startColor = gradientColors[0];
        final Color endColor = gradientColors[1];

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 8.0),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [startColor, endColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: endColor.withOpacity(0.22),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 14.0,
                vertical: 12.0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                data['title'],
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      height: 1.15,
                                      fontSize: 14,
                                    ),
                              ),
                            ),
                            Container(
                              margin: const EdgeInsets.only(left: 12),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white24,
                                shape: BoxShape.circle,
                              ),
                              child: SvgPicture.asset(
                                AppIcon.tagCrown,
                                height: 28,
                                width: 28,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.email,
                              color: Colors.white.withOpacity(0.95),
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                data['email'],
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: Colors.white.withOpacity(0.95),
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    SvgPicture.asset(
                                      AppIcon.whtspp,
                                      height: 16,
                                      width: 16,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${data['phones'][0]}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(width: 12),
                            // second phone chip (different visual)
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.06),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.white24),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SvgPicture.asset(
                                      AppIcon.whtspp,
                                      height: 16,
                                      width: 16,
                                      color: Colors.greenAccent.shade100,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${data['phones'][1]}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Colors.white70,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // decorative icon on the right
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
