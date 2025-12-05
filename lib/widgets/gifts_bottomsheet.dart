import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/pk_battle_stream/models/gift_tab_pkmatch_modal.dart';
import 'package:globilive/features/pk_battle_stream/viewmodel/giftstab_provider.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class GiftsBottomSheet extends StatelessWidget {
  const GiftsBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final int itemsPerPage = 8;
    final int pageCount = (giftTabItem.length / itemsPerPage).ceil();
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.55,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          color: Colors.white.withOpacity(0.3),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: ChangeNotifierProvider(
            create: (_) => GiftTabProvider(),
            child: Consumer<GiftTabProvider>(
              builder: (context, giftTabProvider, child) {
                return Column(
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Text(
                      "Gifts",
                      style: textTheme(context).titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme(context).surface,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: PageView.builder(
                            controller: giftTabProvider.pageController,
                            itemCount: pageCount,
                            itemBuilder: (context, pageIndex) {
                              final List<GiftTabItem> currentPageItems =
                                  giftTabItem
                                      .skip(pageIndex * itemsPerPage)
                                      .take(itemsPerPage)
                                      .toList();

                              return GridView.builder(
                                padding: const EdgeInsets.all(16),
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 3,
                                      childAspectRatio: 0.84,
                                      crossAxisSpacing: 12,
                                      mainAxisSpacing: 12,
                                    ),
                                itemCount: currentPageItems.length,
                                itemBuilder: (context, index) {
                                  return Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      color: Colors.white.withOpacity(0.15),
                                      border: Border.all(
                                        color: Colors.white.withOpacity(0.2),
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: [
                                        Row(
                                          children: [
                                            const Spacer(),
                                            Padding(
                                              padding: const EdgeInsets.all(
                                                8.0,
                                              ),
                                              child: SvgPicture.asset(
                                                currentPageItems[index].topIcon,
                                                height: 16,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Image.asset(
                                          height: 40,
                                          width: 40,
                                          currentPageItems[index].imagePath,
                                        ),
                                        Text(
                                          currentPageItems[index].title,
                                          style: textTheme(context).labelSmall
                                              ?.copyWith(
                                                letterSpacing: 0,
                                                color: colorScheme(
                                                  context,
                                                ).onSurface.withOpacity(0.8),
                                              ),
                                        ),
                                        const SizedBox(height: 4),
                                        Wrap(
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          children: [
                                            SvgPicture.asset(
                                              currentPageItems[index]
                                                  .bottomIcon,
                                              height: 14,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              currentPageItems[index]
                                                  .bottomCount,
                                              style: textTheme(context)
                                                  .labelSmall
                                                  ?.copyWith(fontSize: 10),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SmoothPageIndicator(
                      controller: giftTabProvider.pageController,
                      count: pageCount,
                      effect: WormEffect(
                        activeDotColor: colorScheme(context).primary,
                        dotColor: colorScheme(context).surface,
                        dotHeight: 8,
                        dotWidth: 8,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
