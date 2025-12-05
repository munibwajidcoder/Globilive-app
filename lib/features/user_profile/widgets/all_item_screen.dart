import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import 'package:flutter_svg/svg.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/user_profile/models/all_item_ecommercial_model.dart';
import 'package:globilive/features/user_profile/widgets/category_widget.dart';


class AllItemPage extends StatefulWidget {
  const AllItemPage({super.key});

  @override
  State<AllItemPage> createState() => _AllItemPageState();
}

class _AllItemPageState extends State<AllItemPage> {
  final List<AllItemEcommerceModel> items = [
    AllItemEcommerceModel(
      title: "Orange Summer",
      price: "97",
      rating: 4.9,
      image:
          'https://static.vecteezy.com/system/resources/previews/005/346/410/non_2x/close-up-portrait-of-smiling-handsome-young-caucasian-man-face-looking-at-camera-on-isolated-light-gray-studio-background-photo.jpg',
    ),
    AllItemEcommerceModel(
      title: "Peach Kiss",
      price: "59",
      rating: 4.8,
      image:
          'https://static.vecteezy.com/system/resources/previews/005/346/410/non_2x/close-up-portrait-of-smiling-handsome-young-caucasian-man-face-looking-at-camera-on-isolated-light-gray-studio-background-photo.jpg',
    ),
    AllItemEcommerceModel(
      title: "Puf Saleve",
      price: "43",
      rating: 4.7,
      image:
          'https://static.vecteezy.com/system/resources/previews/005/346/410/non_2x/close-up-portrait-of-smiling-handsome-young-caucasian-man-face-looking-at-camera-on-isolated-light-gray-studio-background-photo.jpg',
    ),
    AllItemEcommerceModel(
      title: "Saphire Suit",
      price: "125",
      rating: 4.9,
      image:
          'https://static.vecteezy.com/system/resources/previews/005/346/410/non_2x/close-up-portrait-of-smiling-handsome-young-caucasian-man-face-looking-at-camera-on-isolated-light-gray-studio-background-photo.jpg',
    ),
    AllItemEcommerceModel(
      title: "Puf Saleve",
      price: "43",
      rating: 4.7,
      image:
          'https://static.vecteezy.com/system/resources/previews/005/346/410/non_2x/close-up-portrait-of-smiling-handsome-young-caucasian-man-face-looking-at-camera-on-isolated-light-gray-studio-background-photo.jpg',
    ),
    AllItemEcommerceModel(
      title: "Saphire Suit",
      price: "125",
      rating: 4.9,
      image:
          'https://static.vecteezy.com/system/resources/previews/005/346/410/non_2x/close-up-portrait-of-smiling-handsome-young-caucasian-man-face-looking-at-camera-on-isolated-light-gray-studio-background-photo.jpg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorScheme(context).surface,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            // SliverAppBar for the AppBar content
            SliverAppBar(
              automaticallyImplyLeading: false,
              backgroundColor: Colors.transparent,
              elevation: 0,
              expandedHeight: 250, 
              flexibleSpace: ClipRRect(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(25),
                  bottomRight: Radius.circular(25),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.tagRed,
                        Color.fromRGBO(153, 38, 44, 0.78),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: FlexibleSpaceBar(
                    background: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 40),
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color:
                                        Theme.of(context).colorScheme.surface,
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          decoration: InputDecoration(
                                            hintText: "Search here...",
                                            hintStyle: TextStyle(
                                                fontSize: 12,
                                                color: AppColors.greyText),
                                            border: InputBorder.none,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                    horizontal: 15,
                                                    vertical: 14),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        width: 51,
                                        decoration: BoxDecoration(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                          borderRadius:
                                              BorderRadius.circular(25),
                                        ),
                                        child: IconButton(
                                          icon: Icon(
                                            Icons.search,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onPrimary,
                                          ),
                                          onPressed: () {},
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              GestureDetector(
                                onTap: () {
                                 //!  Navigator.pushNamed(AppRoute.myCart);
                                },
                                child: Container(
                                  height: 40,
                                  width: 40,
                                  decoration: BoxDecoration(
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: SvgPicture.asset(
                                      AppIcon.cart,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                CategoryWidget(
                                  ontap: () {
                                  //!   Navigator.pushNamed(AppRoute.plant);
                                  },
                                  imagePath: AppImages.shoe,
                                  label: 'Women\nFashion',
                                ),
                                CategoryWidget(
                                  ontap: () {
                                  //!   Navigator.pushNamed(AppRoute.plant);
                                  },
                                  imagePath: AppImages.shirt,
                                  label: 'Men\nFashion',
                                ),
                                CategoryWidget(
                                  ontap: () {
                                  //!   Navigator.pushNamed(AppRoute.plant);
                                  },
                                  imagePath: AppImages.cloth,
                                  label: 'Child\nFashion',
                                ),
                                CategoryWidget(
                                  ontap: () {
                                    //! Navigator.pushNamed(AppRoute.plant);
                                  },
                                  imagePath: AppImages.food,
                                  label: 'Food\n& Fashion',
                                ),
                                CategoryWidget(
                                  ontap: () {
                                   //!  Navigator.pushNamed(AppRoute.plant);
                                  },
                                  imagePath: AppImages.kitchen,
                                  label: 'Kitchen\nTools',
                                ),
                                CategoryWidget(
                                  ontap: () {
                                   //!  Navigator.pushNamed(AppRoute.plant);
                                  },
                                  imagePath: AppImages.furniture,
                                  label: 'Furniture\n',
                                ),
                                CategoryWidget(
                                  ontap: () {
                                 //!    Navigator.pushNamed(AppRoute.plant);
                                  },
                                  imagePath: AppImages.guitar,
                                  label: 'Hobby\n',
                                ),
                                CategoryWidget(
                                  ontap: () {
                                  //!   Navigator.pushNamed(AppRoute.plant);
                                  },
                                  imagePath: AppImages.electronic,
                                  label: 'Electronics\n',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ];
        },
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: MasonryGridView.builder(
            gridDelegate: SliverSimpleGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
            ),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return GestureDetector(
                onTap: () {
                 //!  Navigator.pushNamed(AppRoute.allItemDetailPage);
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        Container(
                          height: index.isEven ? 200 : 250,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.2),
                                blurRadius: 5,
                              ),
                            ],
                          ),
                          clipBehavior: Clip.hardEdge,
                          child: CachedNetworkImage(
                            imageUrl: item.image,
                            fit: BoxFit.cover,
                            placeholder: (context, url) =>
                                Center(child: CircularProgressIndicator()),
                            errorWidget: (context, url, error) =>
                                Icon(Icons.error),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 12,
                              ),
                            ),
                            Row(
                              children: [
                                RatingBarIndicator(
                                  rating: item.rating,
                                  itemBuilder: (context, index) => Icon(
                                    Icons.star,
                                    color: Colors.yellow,
                                  ),
                                  itemCount: 5,
                                  itemSize: 16,
                                  direction: Axis.horizontal,
                                ),
                                //  Icon(Icons.star, color: Colors.yellow, size: 16),
                                Text(
                                  item.rating.toString(),
                                  style: TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Spacer(),
                        Text(
                          "\$${item.price}",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
