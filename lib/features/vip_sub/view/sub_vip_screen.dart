import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/vip_sub/model/benefits_model.dart';
import 'package:globilive/features/vip_sub/widgets/bottomsheet_widget.dart';
import 'package:globilive/widgets/custom_elevated_button.dart';
import 'package:globilive/widgets/custom_glass_container.dart';

class VipSubScreen extends StatefulWidget {
  const VipSubScreen({super.key});

  @override
  State<VipSubScreen> createState() => _VipSubScreenState();
}

class _VipSubScreenState extends State<VipSubScreen> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: DecoratedBox(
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
          child: NestedScrollView(
            // lets the floating SliverAppBar appear as you scroll down
            floatHeaderSlivers: true,
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              // 1) FLOATING APP BAR: shows back + title, scrolls away when you scroll up,
              // reappears when you scroll down.
              SliverAppBar(
                systemOverlayStyle: SystemUiOverlayStyle.light,
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                floating: true,
                snap: true,
                pinned: false,
                titleSpacing: 0,
                leading: IconButton(
                  icon: Icon(
                    Icons.arrow_back,
                    size: 28,
                    color: colorScheme(context).surface,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
                title: Text(
                  'VIP Subscription',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: colorScheme(context).surface,
                  ),
                ),
              ),

              // 2) PINNED TAB CONTAINER: stays at the top; content scrolls beneath it.
              SliverPersistentHeader(
                pinned: true,
                delegate: _TabsHeaderDelegate(
                  buildTabs: (ctx) => Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8,
                    ),
                    child: Container(
                      height: 45,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(100),
                        color: colorScheme(ctx).surface,
                      ),
                      child: TabBar(
                        dividerColor: Colors.transparent,
                        indicatorSize: TabBarIndicatorSize.tab,
                        indicator: BoxDecoration(
                          color: colorScheme(ctx).tertiary,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        labelStyle: textTheme(ctx).bodySmall?.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        labelColor: colorScheme(ctx).onPrimary,
                        unselectedLabelColor: colorScheme(ctx).onSurface,
                        tabs: const [
                          Tab(text: 'Monthly'),
                          Tab(text: 'Weekly'),
                          Tab(text: 'Yearly'),
                        ],
                      ),
                    ),
                  ),
                  height: 61,
                ),
              ),
            ],

            body: TabBarView(
              physics: const NeverScrollableScrollPhysics(),
              children: [
                // ---- Monthly tab ----
                SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GlassContainer(
                            padding: EdgeInsets.zero,
                            height: 120,
                            width: 100,
                            borderRadius: 20,
                            color: colorScheme(
                              context,
                            ).surface.withOpacity(0.5),
                            blur: 10,
                            child: Column(
                              children: [
                                Container(
                                  alignment: Alignment.center,
                                  height: 28,
                                  width: double.infinity,
                                  color: AppColors.lightBrown.withOpacity(0.6),
                                  child: Text(
                                    "Bronze",
                                    style: textTheme(context).bodyMedium
                                        ?.copyWith(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: colorScheme(context).onSurface,
                                        ),
                                  ),
                                ),
                                const SizedBox(height: 22),
                                Text(
                                  "19\$",
                                  style: textTheme(context).bodyMedium
                                      ?.copyWith(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: colorScheme(context).onSurface,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          GlassContainer(
                            padding: EdgeInsets.zero,
                            height: 120,
                            width: 100,
                            borderRadius: 20,
                            color: colorScheme(
                              context,
                            ).surface.withOpacity(0.5),
                            blur: 10,
                            child: Column(
                              children: [
                                Container(
                                  alignment: Alignment.center,
                                  height: 28,
                                  width: double.infinity,
                                  color: AppColors.giftGreyColor.withOpacity(
                                    0.6,
                                  ),
                                  child: Text(
                                    "Silver",
                                    style: textTheme(context).bodyMedium
                                        ?.copyWith(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: colorScheme(context).onSurface,
                                        ),
                                  ),
                                ),
                                const SizedBox(height: 22),
                                Text(
                                  "69\$",
                                  style: textTheme(context).bodyMedium
                                      ?.copyWith(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: colorScheme(context).onSurface,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          GlassContainer(
                            padding: EdgeInsets.zero,
                            height: 120,
                            width: 100,
                            borderRadius: 20,
                            color: colorScheme(
                              context,
                            ).surface.withOpacity(0.5),
                            blur: 10,
                            child: Column(
                              children: [
                                Container(
                                  alignment: Alignment.center,
                                  height: 25,
                                  width: double.infinity,
                                  color: AppColors.lightOrange.withOpacity(0.9),
                                  child: Text(
                                    "Gold",
                                    style: textTheme(context).bodyMedium
                                        ?.copyWith(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: colorScheme(context).onSurface,
                                        ),
                                  ),
                                ),
                                const SizedBox(height: 22),
                                Text(
                                  "96\$",
                                  style: textTheme(context).bodyMedium
                                      ?.copyWith(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: colorScheme(context).onSurface,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        itemCount: benefitsData.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 15),
                        itemBuilder: (context, index) {
                          final benefit = benefitsData[index];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                benefit.title,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.surface,
                                    ),
                              ),
                              Text(
                                benefit.description,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurface.withOpacity(0.5),
                                    ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 25),
                      GlassContainer(
                        height: 330,
                        width: double.infinity,
                        borderRadius: 12,
                        color: colorScheme(context).surface.withOpacity(0.5),
                        blur: 10,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            RichText(
                              text: const TextSpan(
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                                children: [
                                  TextSpan(
                                    text: "Benefits: ",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        "immediate return 💎65 after 7 days additionally, purchase provides a chance to win extra rewards",
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Grid of items
                            GridView.count(
                              crossAxisCount: 3,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              mainAxisSpacing: 15,
                              crossAxisSpacing: 15,
                              children: const [
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.diamond,
                                      color: Colors.white,
                                      size: 36,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "80 Diamonds",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ],
                                ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.card_giftcard,
                                      color: Colors.white,
                                      size: 36,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "Gifts",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ],
                                ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.workspace_premium,
                                      color: Colors.white,
                                      size: 36,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "11 Privileges",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ],
                                ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.verified,
                                      color: Colors.white,
                                      size: 36,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "Vip Badges",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ],
                                ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.emoji_emotions,
                                      color: Colors.white,
                                      size: 36,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "Emoji packs",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ],
                                ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.event,
                                      color: Colors.white,
                                      size: 36,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "Private Event",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 22),
                      CustomElevatedButton(
                        borderColor: Colors.transparent,
                        borderRadius: 100,
                        textColor: colorScheme(context).surface,
                        backgroundColor: AppColors.tagBlue,
                        text: "Subscribe Now",
                        onPressed: () {
                          showOffersBottomSheet(context);
                        },
                      ),
                      SizedBox(height: 22),
                    ],
                  ),
                ),
                //--------- Weekly Tab---------
                SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GlassContainer(
                            padding: EdgeInsets.zero,
                            height: 120,
                            width: 100,
                            borderRadius: 20,
                            color: colorScheme(
                              context,
                            ).surface.withOpacity(0.5),
                            blur: 10,
                            child: Column(
                              children: [
                                Container(
                                  alignment: Alignment.center,
                                  height: 28,
                                  width: double.infinity,
                                  color: AppColors.lightBrown.withOpacity(0.6),
                                  child: Text(
                                    "Bronze",
                                    style: textTheme(context).bodyMedium
                                        ?.copyWith(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: colorScheme(context).onSurface,
                                        ),
                                  ),
                                ),
                                const SizedBox(height: 22),
                                Text(
                                  "19\$",
                                  style: textTheme(context).bodyMedium
                                      ?.copyWith(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: colorScheme(context).onSurface,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          GlassContainer(
                            padding: EdgeInsets.zero,
                            height: 120,
                            width: 100,
                            borderRadius: 20,
                            color: colorScheme(
                              context,
                            ).surface.withOpacity(0.5),
                            blur: 10,
                            child: Column(
                              children: [
                                Container(
                                  alignment: Alignment.center,
                                  height: 28,
                                  width: double.infinity,
                                  color: AppColors.giftGreyColor.withOpacity(
                                    0.6,
                                  ),
                                  child: Text(
                                    "Silver",
                                    style: textTheme(context).bodyMedium
                                        ?.copyWith(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: colorScheme(context).onSurface,
                                        ),
                                  ),
                                ),
                                const SizedBox(height: 22),
                                Text(
                                  "69\$",
                                  style: textTheme(context).bodyMedium
                                      ?.copyWith(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: colorScheme(context).onSurface,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          GlassContainer(
                            padding: EdgeInsets.zero,
                            height: 120,
                            width: 100,
                            borderRadius: 20,
                            color: colorScheme(
                              context,
                            ).surface.withOpacity(0.5),
                            blur: 10,
                            child: Column(
                              children: [
                                Container(
                                  alignment: Alignment.center,
                                  height: 25,
                                  width: double.infinity,
                                  color: AppColors.lightOrange.withOpacity(0.9),
                                  child: Text(
                                    "Gold",
                                    style: textTheme(context).bodyMedium
                                        ?.copyWith(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: colorScheme(context).onSurface,
                                        ),
                                  ),
                                ),
                                const SizedBox(height: 22),
                                Text(
                                  "96\$",
                                  style: textTheme(context).bodyMedium
                                      ?.copyWith(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: colorScheme(context).onSurface,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        itemCount: benefitsData.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 15),
                        itemBuilder: (context, index) {
                          final benefit = benefitsData[index];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                benefit.title,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.surface,
                                    ),
                              ),
                              Text(
                                benefit.description,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurface.withOpacity(0.5),
                                    ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 25),
                      GlassContainer(
                        height: 330,
                        width: double.infinity,
                        borderRadius: 12,
                        color: colorScheme(context).surface.withOpacity(0.5),
                        blur: 10,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            RichText(
                              text: const TextSpan(
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                                children: [
                                  TextSpan(
                                    text: "Benefits: ",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        "immediate return 💎65 after 7 days additionally, purchase provides a chance to win extra rewards",
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Grid of items
                            GridView.count(
                              crossAxisCount: 3,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              mainAxisSpacing: 15,
                              crossAxisSpacing: 15,
                              children: const [
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.diamond,
                                      color: Colors.white,
                                      size: 36,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "80 Diamonds",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ],
                                ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.card_giftcard,
                                      color: Colors.white,
                                      size: 36,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "Gifts",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ],
                                ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.workspace_premium,
                                      color: Colors.white,
                                      size: 36,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "11 Privileges",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ],
                                ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.verified,
                                      color: Colors.white,
                                      size: 36,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "Vip Badges",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ],
                                ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.emoji_emotions,
                                      color: Colors.white,
                                      size: 36,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "Emoji packs",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ],
                                ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.event,
                                      color: Colors.white,
                                      size: 36,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "Private Event",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 22),
                      CustomElevatedButton(
                        borderColor: Colors.transparent,
                        borderRadius: 100,
                        textColor: colorScheme(context).surface,
                        backgroundColor: AppColors.tagBlue,
                        text: "Subscribe Now",
                        onPressed: () {
                          showOffersBottomSheet(context);
                        },
                      ),
                      SizedBox(height: 22),
                    ],
                  ),
                ),
                //----------Yearly Tab----------
                SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GlassContainer(
                            padding: EdgeInsets.zero,
                            height: 120,
                            width: 100,
                            borderRadius: 20,
                            color: colorScheme(
                              context,
                            ).surface.withOpacity(0.5),
                            blur: 10,
                            child: Column(
                              children: [
                                Container(
                                  alignment: Alignment.center,
                                  height: 28,
                                  width: double.infinity,
                                  color: AppColors.lightBrown.withOpacity(0.6),
                                  child: Text(
                                    "Bronze",
                                    style: textTheme(context).bodyMedium
                                        ?.copyWith(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: colorScheme(context).onSurface,
                                        ),
                                  ),
                                ),
                                const SizedBox(height: 22),
                                Text(
                                  "19\$",
                                  style: textTheme(context).bodyMedium
                                      ?.copyWith(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: colorScheme(context).onSurface,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          GlassContainer(
                            padding: EdgeInsets.zero,
                            height: 120,
                            width: 100,
                            borderRadius: 20,
                            color: colorScheme(
                              context,
                            ).surface.withOpacity(0.5),
                            blur: 10,
                            child: Column(
                              children: [
                                Container(
                                  alignment: Alignment.center,
                                  height: 28,
                                  width: double.infinity,
                                  color: AppColors.giftGreyColor.withOpacity(
                                    0.6,
                                  ),
                                  child: Text(
                                    "Silver",
                                    style: textTheme(context).bodyMedium
                                        ?.copyWith(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: colorScheme(context).onSurface,
                                        ),
                                  ),
                                ),
                                const SizedBox(height: 22),
                                Text(
                                  "69\$",
                                  style: textTheme(context).bodyMedium
                                      ?.copyWith(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: colorScheme(context).onSurface,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          GlassContainer(
                            padding: EdgeInsets.zero,
                            height: 120,
                            width: 100,
                            borderRadius: 20,
                            color: colorScheme(
                              context,
                            ).surface.withOpacity(0.5),
                            blur: 10,
                            child: Column(
                              children: [
                                Container(
                                  alignment: Alignment.center,
                                  height: 25,
                                  width: double.infinity,
                                  color: AppColors.lightOrange.withOpacity(0.9),
                                  child: Text(
                                    "Gold",
                                    style: textTheme(context).bodyMedium
                                        ?.copyWith(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: colorScheme(context).onSurface,
                                        ),
                                  ),
                                ),
                                const SizedBox(height: 22),
                                Text(
                                  "96\$",
                                  style: textTheme(context).bodyMedium
                                      ?.copyWith(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: colorScheme(context).onSurface,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        itemCount: benefitsData.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 15),
                        itemBuilder: (context, index) {
                          final benefit = benefitsData[index];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                benefit.title,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.surface,
                                    ),
                              ),
                              Text(
                                benefit.description,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurface.withOpacity(0.5),
                                    ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 25),
                      GlassContainer(
                        height: 330,
                        width: double.infinity,
                        borderRadius: 12,
                        color: colorScheme(context).surface.withOpacity(0.5),
                        blur: 10,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            RichText(
                              text: const TextSpan(
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                                children: [
                                  TextSpan(
                                    text: "Benefits: ",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        "immediate return 💎65 after 7 days additionally, purchase provides a chance to win extra rewards",
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Grid of items
                            GridView.count(
                              crossAxisCount: 3,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              mainAxisSpacing: 15,
                              crossAxisSpacing: 15,
                              children: const [
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.diamond,
                                      color: Colors.white,
                                      size: 36,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "80 Diamonds",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ],
                                ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.card_giftcard,
                                      color: Colors.white,
                                      size: 36,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "Gifts",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ],
                                ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.workspace_premium,
                                      color: Colors.white,
                                      size: 36,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "11 Privileges",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ],
                                ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.verified,
                                      color: Colors.white,
                                      size: 36,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "Vip Badges",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ],
                                ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.emoji_emotions,
                                      color: Colors.white,
                                      size: 36,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "Emoji packs",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ],
                                ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.event,
                                      color: Colors.white,
                                      size: 36,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "Private Event",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 22),
                      CustomElevatedButton(
                        borderColor: Colors.transparent,
                        borderRadius: 100,
                        textColor: colorScheme(context).surface,
                        backgroundColor: AppColors.tagBlue,
                        text: "Subscribe Now",
                        onPressed: () {
                          showOffersBottomSheet(context);
                        },
                      ),
                      SizedBox(height: 22),
                    ],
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

/// Delegate that renders a pinned, rounded TabBar as a sliver header.
class _TabsHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget Function(BuildContext) buildTabs;
  final double height;

  _TabsHeaderDelegate({required this.buildTabs, required this.height});

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    // Slight elevation when content scrolls under the tabs
    final showShadow = overlapsContent || shrinkOffset > 0;
    return Material(
      color: Colors.transparent,
      elevation: showShadow ? 0 : 0,
      child: buildTabs(context),
    );
  }

  @override
  bool shouldRebuild(covariant _TabsHeaderDelegate oldDelegate) {
    return oldDelegate.height != height || oldDelegate.buildTabs != buildTabs;
  }
}
