import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/wallet/model/convert_model.dart';
import 'package:globilive/widgets/custom_elevated_button.dart';

class ConvertScreen extends StatefulWidget {
  const ConvertScreen({super.key});

  @override
  State<ConvertScreen> createState() => _ConvertScreenState();
}

class _ConvertScreenState extends State<ConvertScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: InkWell(
          onTap: () {
            Navigator.pop(context);
          },
          child: Icon(Icons.arrow_back, size: 24),
        ),
        title: Text(
          "Exchange Rewards",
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
        color: colorScheme(context).surface,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: ListView.separated(
          itemBuilder: (context, index) {
            final user = itemList[index];
            return Container(
              height: 128,
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0xFFAE7DE9), Color(0xFFEB7D8B)],
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      SvgPicture.asset(
                        AppIcon.daimondIcon,
                        height: 24,
                        width: 24,
                      ),
                      SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Diamonds",
                            style: textTheme(context).bodySmall?.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: colorScheme(context).surface,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            user.diamonds,
                            style: textTheme(context).bodySmall?.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: colorScheme(context).surface,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(width: 30),
                      Icon(
                        Icons.arrow_forward,
                        size: 28,
                        color: colorScheme(context).surface,
                      ),
                      SizedBox(width: 30),
                      SvgPicture.asset(AppIcon.beanIcon, height: 20, width: 20),
                      SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Beans",
                            style: textTheme(context).bodySmall?.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: colorScheme(context).surface,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            user.beans,
                            style: textTheme(context).bodySmall?.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: colorScheme(context).surface,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 15),
                  CustomElevatedButton(
                    backgroundColor: colorScheme(context).secondary,
                    textColor: colorScheme(context).surface,
                    borderColor: Colors.transparent,
                    borderRadius: 30,
                    height: 42,
                    width: 140,

                    text: "Convert",
                    onPressed: () {},
                  ),
                ],
              ),
            );
          },
          separatorBuilder: (context, index) {
            return SizedBox(height: 16);
          },
          itemCount: itemList.length,
        ),
      ),
    );
  }
}
