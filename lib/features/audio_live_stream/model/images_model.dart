import 'package:globilive/core/constants/app_images.dart';

class ImagesModel {
  final String? image;
  final bool? isSvg;

  ImagesModel({required this.image, required this.isSvg});
}

final List<ImagesModel> images = [
  ImagesModel(image: AppImages.profilePhoto, isSvg: false),
  ImagesModel(image: AppIcon.add, isSvg: true),
  ImagesModel(image: AppIcon.add, isSvg: true),
  ImagesModel(image: AppIcon.add, isSvg: true),
  ImagesModel(image: AppIcon.add, isSvg: true),
  ImagesModel(image: AppIcon.add, isSvg: true),
  ImagesModel(image: AppIcon.add, isSvg: true),
  ImagesModel(image: AppIcon.add, isSvg: true),
];
