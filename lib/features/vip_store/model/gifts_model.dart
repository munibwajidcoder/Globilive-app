import 'package:globilive/core/constants/app_images.dart';

class GiftsModel {
  final String gift;
  final String name;
  final String price;
  final String badge;
  final String frame;

  GiftsModel({
    required this.gift,
    required this.name,
    required this.price,
    required this.badge,
    required this.frame,
  });

  Map<String, dynamic> toJson() {
    return {
      'profileUrl': gift,
      'name': name,
      'price': price,
      'badge': badge,
      'frame': frame,
    };
  }
}

List<GiftsModel> gifts = [
  GiftsModel(
    gift: AppImages.gift1,
    name: 'Dark Fantasy',
    price: '100',
    badge: AppImages.badge1,
    frame: AppImages.frame1,
  ),
  GiftsModel(
    gift: AppImages.gift2,
    name: 'Mystic Aura',
    price: '200',
    badge: AppImages.badge2,
    frame: AppImages.frame2,
  ),
  GiftsModel(
    gift: AppImages.gift3,
    name: 'Shaphire',
    price: '300',
    badge: AppImages.badge3,
    frame: AppImages.frame3,
  ),
  GiftsModel(
    gift: AppImages.gift4,
    name: 'Blade',
    price: '400',
    badge: AppImages.badge4,
    frame: AppImages.frame4,
  ),
  GiftsModel(
    gift: AppImages.gift5,
    name: 'Coin',
    price: '400',
    badge: AppImages.badge5,
    frame: AppImages.frame5,
  ),
  GiftsModel(
    gift: AppImages.gift6,
    name: 'Scroll',
    price: '400',
    badge: AppImages.badge6,
    frame: AppImages.frame6,
  ),
  GiftsModel(
    gift: AppImages.gift7,
    name: 'Ring',
    price: '400',
    badge: AppImages.badge7,
    frame: AppImages.frame7,
  ),
  GiftsModel(
    gift: AppImages.gift8,
    name: 'Beer',
    price: '400',
    badge: AppImages.badge8,
    frame: AppImages.frame8,
  ),
  GiftsModel(
    gift: AppImages.gift1,
    name: 'Dark Fantasy',
    price: '100',
    badge: AppImages.badge1,
    frame: AppImages.frame1,
  ),
  GiftsModel(
    gift: AppImages.gift2,
    name: 'Mystic Aura',
    price: '200',
    badge: AppImages.badge2,
    frame: AppImages.frame2,
  ),
  GiftsModel(
    gift: AppImages.gift3,
    name: 'Shaphire',
    price: '300',
    badge: AppImages.badge3,
    frame: AppImages.frame3,
  ),
  GiftsModel(
    gift: AppImages.gift4,
    name: 'Blade',
    price: '400',
    badge: AppImages.badge4,
    frame: AppImages.frame4,
  ),
  GiftsModel(
    gift: AppImages.gift5,
    name: 'Coin',
    price: '400',
    badge: AppImages.badge5,
    frame: AppImages.frame5,
  ),
  GiftsModel(
    gift: AppImages.gift6,
    name: 'Scroll',
    price: '400',
    badge: AppImages.badge6,
    frame: AppImages.frame6,
  ),
  GiftsModel(
    gift: AppImages.gift7,
    name: 'Ring',
    price: '400',
    badge: AppImages.badge7,
    frame: AppImages.frame7,
  ),
  GiftsModel(
    gift: AppImages.gift8,
    name: 'Beer',
    price: '400',
    badge: AppImages.badge8,
    frame: AppImages.frame8,
  ),
];
