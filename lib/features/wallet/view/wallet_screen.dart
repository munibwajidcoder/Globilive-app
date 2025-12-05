import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/wallet/viewmodel/timer_provider.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/widgets/custom_elevated_button.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  int currentCount = 0;
  final int totalCount = 130;

  void updateCount(int newCount) {
    setState(() {
      currentCount = newCount;
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isDone = currentCount >= totalCount;
    final timerProvider = Provider.of<TabTimerProvider>(context);
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        surfaceTintColor: colorScheme(context).surface,
        backgroundColor: colorScheme(context).surface,
        leading: InkWell(
          onTap: () {
            Navigator.pop(context);
          },
          child: Icon(
            Icons.arrow_back,
            size: 24,
            color: colorScheme(context).onSurface,
          ),
        ),
        title: Text(
          "Wallet",
          style: textTheme(context).bodySmall?.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: colorScheme(context).onSurface,
          ),
        ),
      ),
      body: Container(
        height: double.infinity,
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(color: colorScheme(context).surface),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colorScheme(context).primary.withOpacity(0.12),
                      colorScheme(context).tertiary.withOpacity(0.10),
                      colorScheme(context).surface.withOpacity(0.08),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme(context).primary.withOpacity(0.08),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colorScheme(context).primary,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme(
                              context,
                            ).primary.withOpacity(0.15),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: CachedNetworkImage(
                        imageUrl: AppNetworkImages.networkEleven,
                        imageBuilder: (context, imageProvider) => Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            image: DecorationImage(
                              image: imageProvider,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        placeholder: (context, url) => Shimmer.fromColors(
                          baseColor: Colors.grey.shade300,
                          highlightColor: Colors.grey.shade100,
                          child: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.error, size: 32),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "User ID: 610030",
                            style: textTheme(context).bodyLarge?.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: colorScheme(context).primary,
                            ),
                          ),
                          SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                Icons.access_time,
                                size: 16,
                                color: colorScheme(context).tertiary,
                              ),
                              SizedBox(width: 3),
                              Text(
                                "Time: 610030",
                                style: textTheme(context).bodyMedium?.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: colorScheme(context).onSurface,
                                ),
                              ),
                              SizedBox(width: 10),
                              Icon(
                                Icons.hourglass_bottom,
                                size: 16,
                                color: colorScheme(context).tertiary,
                              ),
                              SizedBox(width: 3),
                              Text(
                                "Hours: 610030",
                                style: textTheme(context).bodyMedium?.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: colorScheme(context).onSurface,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 18,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            colorScheme(context).primary.withOpacity(0.6),
                            colorScheme(context).tertiary.withOpacity(0.5),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme(
                              context,
                            ).primary.withOpacity(0.10),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.arrow_downward,
                                color: colorScheme(context).surface,
                                size: 22,
                              ),
                              SizedBox(width: 8),
                              Text(
                                "Recieved",
                                style: textTheme(context).bodyLarge?.copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme(context).surface,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          Text(
                            "678",
                            style: textTheme(context).bodyLarge?.copyWith(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: colorScheme(context).surface,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "Diamonds",
                            style: textTheme(context).bodyMedium?.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: colorScheme(context).surface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 18,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            colorScheme(context).tertiary.withOpacity(0.6),
                            colorScheme(context).primary.withOpacity(0.5),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme(
                              context,
                            ).tertiary.withOpacity(0.10),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.arrow_upward,
                                color: colorScheme(context).surface,
                                size: 22,
                              ),
                              SizedBox(width: 8),
                              Text(
                                "Sent",
                                style: textTheme(context).bodyLarge?.copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme(context).surface,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          Text(
                            "678",
                            style: textTheme(context).bodyLarge?.copyWith(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: colorScheme(context).surface,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "Beans",
                            style: textTheme(context).bodyMedium?.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: colorScheme(context).surface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Container(
                height: 120,
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colorScheme(context).tertiary.withOpacity(0.6),
                      colorScheme(context).primary.withOpacity(0.5),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme(context).primary.withOpacity(0.10),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: colorScheme(context).surface,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme(
                              context,
                            ).primary.withOpacity(0.12),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: SvgPicture.asset(
                        AppIcon.daimondIcon,
                        height: 32,
                        width: 32,
                      ),
                    ),
                    SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Account Balance",
                            style: textTheme(context).bodyMedium?.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: colorScheme(context).primary,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            "130 Diamonds",
                            style: textTheme(context).bodyLarge?.copyWith(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: colorScheme(context).surface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),
              Container(
                height: 170,
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colorScheme(context).tertiary.withOpacity(0.6),
                      colorScheme(context).primary.withOpacity(0.5),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme(context).tertiary.withOpacity(0.10),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.monetization_on,
                          color: colorScheme(context).primary,
                          size: 28,
                        ),
                        SizedBox(width: 10),
                        Text(
                          "Current estimated total earnings",
                          style: textTheme(context).bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colorScheme(context).primary,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Text(
                      "\$678",
                      style: textTheme(context).bodyLarge?.copyWith(
                        fontSize: 28,
                        color: colorScheme(context).surface,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          "Current Beans: 128000",
                          style: textTheme(context).bodyMedium?.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: colorScheme(context).surface,
                          ),
                        ),
                        Spacer(),
                        CustomElevatedButton(
                          width: 100,
                          height: 40,
                          borderRadius: 40,
                          text: 'Withdraw',
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 40),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 100,
                    width: double.infinity,

                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.purple, width: 1.5),
                      color: Colors.white,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          AppIcon.daimondBagIcon,
                          height: 40,
                          width: 40,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Recharge 130 Diamond",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              SizedBox(height: 5),
                              Row(
                                children: [
                                  SizedBox(width: 10),
                                  Icon(
                                    Icons.person,
                                    size: 14,
                                    color: AppColors.lightgrey,
                                  ),
                                  SizedBox(width: 4),
                                  Text("1 Day", style: TextStyle(fontSize: 12)),

                                  SizedBox(width: 22),
                                  Icon(
                                    Icons.circle,
                                    size: 14,
                                    color: Colors.amber,
                                  ),
                                  SizedBox(width: 4),
                                  Text("X130", style: TextStyle(fontSize: 12)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isDone
                                    ? Theme.of(context).colorScheme.primary
                                    : Colors.grey[200],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                isDone ? "Done" : "Undone",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDone
                                      ? Theme.of(context).colorScheme.surface
                                      : Colors.grey,
                                ),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              "$currentCount/$totalCount",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  Positioned(
                    top: -12,
                    right: 12,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.access_time, size: 14, color: Colors.grey),
                          SizedBox(width: 4),
                          Text(
                            timerProvider.formatDuration(
                              timerProvider.diamondDuration,
                            ),
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 40),
              InkWell(
                onTap: () {
                  Navigator.pushNamed(context, AppRouteNames.convertScreen);
                },
                child: Container(
                  height: 60,
                  width: double.infinity,

                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: colorScheme(context).surface,
                    border: Border.all(color: Colors.purple, width: 1.5),
                  ),
                  child: ListTile(
                    minLeadingWidth: 10,
                    leading: Icon(
                      Icons.attach_money_sharp,
                      size: 25,
                      color: colorScheme(context).onSurface,
                    ),
                    title: Text(
                      "Exchange Rewards",
                      style: textTheme(context).bodyLarge?.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 18,
                      color: colorScheme(context).onSurface,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 15),
              InkWell(
                onTap: () {
                  Navigator.pushNamed(context, AppRouteNames.transactionScreen);
                },
                child: Container(
                  height: 60,
                  width: double.infinity,

                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: colorScheme(context).surface,
                    border: Border.all(color: Colors.purple, width: 1.5),
                  ),
                  child: ListTile(
                    minLeadingWidth: 10,
                    leading: Icon(
                      Icons.attach_money_sharp,
                      size: 25,
                      color: colorScheme(context).onSurface,
                    ),
                    title: Text(
                      "Withdrawal History",
                      style: textTheme(context).bodyLarge?.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 18,
                      color: colorScheme(context).onSurface,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
