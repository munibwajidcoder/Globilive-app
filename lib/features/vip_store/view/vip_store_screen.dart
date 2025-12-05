import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/vip_store/model/gifts_model.dart';
import 'package:globilive/widgets/custom_elevated_button.dart';
import 'package:globilive/widgets/custom_glass_container.dart';
import 'package:globilive/widgets/custom_textform_field.dart';

class VipStoreScreen extends StatefulWidget {
  /// If true the AppBar title will show "Store" instead of "VIP Store".
  final bool showAsStore;

  const VipStoreScreen({super.key, this.showAsStore = false});

  @override
  State<VipStoreScreen> createState() => _VipStoreScreenState();
}

class _VipStoreScreenState extends State<VipStoreScreen> {
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  // track per-tab "show all" state: [Gift, Badges, Frames]
  final List<bool> _showAllTabs = [false, false];
  @override
  Widget build(BuildContext context) {
    final filteredGifts = _searchQuery.isEmpty
        ? gifts
        : gifts
              .where(
                (g) =>
                    g.name.toLowerCase().contains(_searchQuery.toLowerCase()),
              )
              .toList();
    // displayedGifts will be computed per-tab inside each TabBarView child

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          actionsPadding: EdgeInsets.only(right: 16),
          surfaceTintColor: AppColors.deepBlue,
          backgroundColor: AppColors.deepBlue,
          leading: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(
              Icons.arrow_back,
              size: 27,
              color: colorScheme(context).surface,
            ),
          ),
          title: Text(
            widget.showAsStore ? 'Store' : 'VIP Store',
            style: textTheme(context).bodyMedium?.copyWith(
              color: colorScheme(context).surface,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(
                _isSearching ? Icons.close : Icons.search,
                color: colorScheme(context).surface,
              ),
              onPressed: () {
                setState(() {
                  _isSearching = !_isSearching;
                  if (!_isSearching) {
                    _searchController.clear();
                    _searchQuery = '';
                  }
                });
              },
            ),
          ],
          bottom: _isSearching
              ? PreferredSize(
                  preferredSize: Size.fromHeight(56),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: CustomTextField(
                      textColor: colorScheme(context).surface,
                      backgroundColor: AppColors.deepBlue,
                      borderColor: colorScheme(context).primary,
                      hintText: "Search...",
                      hintColor: colorScheme(context).surface,
                      height: 45,
                      prefixIcon: Icon(
                        Icons.search,
                        color: colorScheme(context).surface,
                      ),
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                    ),
                  ),
                )
              : PreferredSize(
                  preferredSize: Size.fromHeight(60),
                  child: Builder(
                    builder: (context) {
                      final TabController tabController =
                          DefaultTabController.of(context);
                      return Container(
                        height: 50,
                        width: 355,
                        padding: EdgeInsets.only(top: 2),
                        alignment: Alignment.centerLeft,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(100),
                          color: Colors.transparent,
                        ),
                        child: Center(
                          child: TabBar(
                            controller: tabController,
                            dividerColor: Colors.transparent,
                            dividerHeight: 0,
                            indicator: BoxDecoration(),
                            labelPadding: EdgeInsets.zero,
                            padding: EdgeInsets.zero,
                            indicatorPadding: EdgeInsets.zero,
                            tabs: List.generate(2, (index) {
                              bool isSelected = tabController.index == index;
                              final tabTitles = ["Gift", "Frames"];
                              return Container(
                                height: 40,
                                width: 120,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(30),
                                  color: isSelected
                                      ? colorScheme(context).primary
                                      : Colors.transparent,
                                ),
                                child: Text(
                                  tabTitles[index],
                                  style: textTheme(context).bodySmall?.copyWith(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: colorScheme(context).surface,
                                  ),
                                ),
                              );
                            }),
                            onTap: (_) {
                              // Force rebuild to update colors
                              (context as Element).markNeedsBuild();
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
        body: Container(
          height: double.infinity,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF150A44),
                Color(0xFFF17557),
                Color(0xFF9C4BD4),
                Color(0xFF5701FF),
              ],
              stops: [0.0, 0.45, 0.75, 1.0],
            ),
          ),
          child: TabBarView(
            physics: NeverScrollableScrollPhysics(),
            children: [
              SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 18),

                    Builder(
                      builder: (context) {
                        final displayed = _showAllTabs[1]
                            ? filteredGifts
                            : filteredGifts.take(8).toList();
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 5,
                                mainAxisSpacing: 5,
                                mainAxisExtent: 190,
                              ),
                          itemCount: displayed.length,
                          itemBuilder: (context, index) {
                            final g = displayed[index];
                            return GlassContainer(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 8,
                              ),
                              border: Border.all(
                                color: colorScheme(context).surface,
                                width: 1.5,
                              ),
                              borderRadius: 12,
                              color: colorScheme(
                                context,
                              ).surface.withOpacity(0.2),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const SizedBox(height: 8),
                                  Container(
                                    height: 70,
                                    width: 70,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),

                                      image: DecorationImage(
                                        image: AssetImage(g.gift),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    g.name,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme(context).bodySmall
                                        ?.copyWith(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: colorScheme(context).surface,
                                        ),
                                  ),
                                  const SizedBox(height: 3),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.diamond,
                                        color: AppColors.appPink,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 2),
                                      Text(
                                        g.price,
                                        style: textTheme(context).bodySmall
                                            ?.copyWith(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: colorScheme(
                                                context,
                                              ).surface,
                                            ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  CustomElevatedButton(
                                    padding: EdgeInsets.zero,
                                    backgroundColor: colorScheme(
                                      context,
                                    ).primary,
                                    borderRadius: 12,
                                    // increase button height so label fits
                                    height: 32,
                                    width: 80,
                                    textStyle: textTheme(context).bodySmall
                                        ?.copyWith(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: colorScheme(context).surface,
                                        ),
                                    text: 'Purchase',

                                    onPressed: () {},
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    if (filteredGifts.length > 8)
                      CustomElevatedButton(
                        backgroundColor: _showAllTabs[1]
                            ? colorScheme(context).error
                            : colorScheme(context).surface,
                        borderColor: Colors.transparent,
                        height: 50,
                        width: double.infinity,
                        textColor: _showAllTabs[1]
                            ? colorScheme(context).surface
                            : colorScheme(context).onSurface,
                        borderRadius: 40,
                        text: _showAllTabs[1] ? 'Close' : 'Browse All',
                        onPressed: () {
                          setState(() {
                            _showAllTabs[1] = !_showAllTabs[1];
                          });
                        },
                      ),
                  ],
                ),
              ),

              // SingleChildScrollView(
              //   child: Column(
              //     children: [
              //       const SizedBox(height: 18),
              //       // Tab 2 (Frames)
              //       Builder(
              //         builder: (context) {
              //           final displayed = _showAllTabs[2]
              //               ? filteredGifts
              //               : filteredGifts.take(8).toList();
              //           return GridView.builder(
              //             shrinkWrap: true,
              //             physics: NeverScrollableScrollPhysics(),
              //             gridDelegate:
              //                 const SliverGridDelegateWithFixedCrossAxisCount(
              //                   crossAxisCount: 3,
              //                   crossAxisSpacing: 5,
              //                   mainAxisSpacing: 5,
              //                   mainAxisExtent: 190,
              //                 ),
              //             itemCount: displayed.length,
              //             itemBuilder: (context, index) {
              //               final g = displayed[index];
              //               return GlassContainer(
              //                 padding: const EdgeInsets.symmetric(
              //                   horizontal: 5,
              //                   vertical: 8,
              //                 ),
              //                 borderRadius: 12,
              //                 border: Border.all(
              //                   color: colorScheme(context).surface,
              //                   width: 1.5,
              //                 ),
              //                 color: colorScheme(
              //                   context,
              //                 ).surface.withOpacity(0.2),
              //                 child: Column(
              //                   crossAxisAlignment: CrossAxisAlignment.center,
              //                   children: [
              //                     const SizedBox(height: 8),
              //                     Container(
              //                       height: 70,
              //                       width: 70,
              //                       decoration: BoxDecoration(
              //                         borderRadius: BorderRadius.circular(35),

              //                         image: DecorationImage(
              //                           image: AssetImage(g.badge),
              //                           fit: BoxFit.cover,
              //                         ),
              //                       ),
              //                     ),
              //                     SizedBox(height: 8),
              //                     Text(
              //                       g.name,
              //                       textAlign: TextAlign.center,
              //                       maxLines: 2,
              //                       overflow: TextOverflow.ellipsis,
              //                       style: textTheme(context).bodySmall
              //                           ?.copyWith(
              //                             fontSize: 14,
              //                             fontWeight: FontWeight.w600,
              //                             color: colorScheme(context).surface,
              //                           ),
              //                     ),
              //                     const SizedBox(height: 3),
              //                     Row(
              //                       mainAxisAlignment: MainAxisAlignment.center,
              //                       children: [
              //                         Icon(
              //                           Icons.diamond,
              //                           color: AppColors.appPink,
              //                           size: 16,
              //                         ),
              //                         const SizedBox(width: 2),
              //                         Text(
              //                           g.price,
              //                           style: textTheme(context).bodySmall
              //                               ?.copyWith(
              //                                 fontSize: 14,
              //                                 fontWeight: FontWeight.w600,
              //                                 color: colorScheme(
              //                                   context,
              //                                 ).surface,
              //                               ),
              //                         ),
              //                       ],
              //                     ),
              //                     const SizedBox(height: 3),
              //                     CustomElevatedButton(
              //                       backgroundColor: colorScheme(
              //                         context,
              //                       ).primary,
              //                       borderRadius: 12,
              //                       // increase button height so label fits
              //                       height: 32,
              //                       width: 80,
              //                       textStyle: textTheme(context).bodySmall
              //                           ?.copyWith(
              //                             fontSize: 12,
              //                             fontWeight: FontWeight.w600,
              //                             color: colorScheme(context).surface,
              //                           ),
              //                       text: 'Purchase',

              //                       onPressed: () {},
              //                     ),
              //                   ],
              //                 ),
              //               );
              //             },
              //           );
              //         },
              //       ),
              //       const SizedBox(height: 20),
              //       if (filteredGifts.length > 8)
              //         CustomElevatedButton(
              //           backgroundColor: _showAllTabs[2]
              //               ? colorScheme(context).error
              //               : colorScheme(context).surface,
              //           borderColor: Colors.transparent,
              //           height: 50,
              //           width: double.infinity,
              //           textColor: _showAllTabs[2]
              //               ? colorScheme(context).surface
              //               : colorScheme(context).onSurface,
              //           borderRadius: 40,
              //           text: _showAllTabs[2] ? 'Close' : 'Browse All',
              //           onPressed: () {
              //             setState(() {
              //               _showAllTabs[2] = !_showAllTabs[2];
              //             });
              //           },
              //         ),
              //     ],
              //   ),
              // ),
              SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 18),
                    // Tab 0 (Gift)
                    Builder(
                      builder: (context) {
                        final displayed = _showAllTabs[0]
                            ? filteredGifts
                            : filteredGifts.take(8).toList();
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 5,
                                mainAxisSpacing: 5,
                                mainAxisExtent: 190,
                              ),
                          itemCount: displayed.length,
                          itemBuilder: (context, index) {
                            final g = displayed[index];
                            return GlassContainer(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 8,
                              ),
                              borderRadius: 12,
                              border: Border.all(
                                color: colorScheme(context).surface,
                                width: 1.5,
                              ),
                              color: colorScheme(
                                context,
                              ).surface.withOpacity(0.2),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const SizedBox(height: 8),
                                  Container(
                                    height: 70,
                                    width: 70,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(35),

                                      image: DecorationImage(
                                        image: AssetImage(g.frame),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    g.name,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme(context).bodySmall
                                        ?.copyWith(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: colorScheme(context).surface,
                                        ),
                                  ),
                                  const SizedBox(height: 3),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.diamond,
                                        color: AppColors.appPink,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 2),
                                      Text(
                                        g.price,
                                        style: textTheme(context).bodySmall
                                            ?.copyWith(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: colorScheme(
                                                context,
                                              ).surface,
                                            ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  CustomElevatedButton(
                                    padding: EdgeInsets.zero,
                                    backgroundColor: colorScheme(
                                      context,
                                    ).primary,
                                    borderRadius: 12,
                                    // increase button height so label fits
                                    height: 32,
                                    width: 80,
                                    textStyle: textTheme(context).bodySmall
                                        ?.copyWith(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: colorScheme(context).surface,
                                        ),
                                    text: 'Purchase',

                                    onPressed: () {},
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    if (filteredGifts.length > 8)
                      CustomElevatedButton(
                        backgroundColor: _showAllTabs[0]
                            ? colorScheme(context).error
                            : colorScheme(context).surface,
                        borderColor: Colors.transparent,
                        height: 50,
                        width: double.infinity,
                        textColor: _showAllTabs[0]
                            ? colorScheme(context).surface
                            : colorScheme(context).onSurface,
                        borderRadius: 40,
                        text: _showAllTabs[0] ? 'Close' : 'Browse All',
                        onPressed: () {
                          setState(() {
                            _showAllTabs[0] = !_showAllTabs[0];
                          });
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
