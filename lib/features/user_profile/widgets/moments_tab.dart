// import 'dart:developer';
// import 'dart:io';
// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/gestures.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:globilive/core/constants/app_colors.dart';
// import 'package:globilive/core/constants/app_images.dart';
// import 'package:globilive/core/constants/constants.dart';
// import 'package:globilive/features/user_profile/models/model_post_model.dart';
// import 'package:globilive/features/user_profile/models/moment_model.dart';
// import 'package:globilive/features/user_profile/viewmodel/profile_controller.dart';
// import 'package:globilive/features/user_profile/viewmodel/share_provider.dart';
// import 'package:globilive/features/user_profile/widgets/comment_section.dart';
// import 'package:globilive/features/user_profile/widgets/full_screen_media_screen.dart';
// import 'package:provider/provider.dart';
// import 'package:shimmer/shimmer.dart';
// import 'package:smooth_page_indicator/smooth_page_indicator.dart';
// import 'package:video_player/video_player.dart';

// class MomentsTab extends StatefulWidget {
//   const MomentsTab({super.key});

//   @override
//   State<MomentsTab> createState() => _MomentsTabState();
// }

// class _MomentsTabState extends State<MomentsTab> {
//   final Map<int, PageController> _pageControllers = {};
//   final Map<int, int> _currentPages = {};

//   @override
//   Widget build(BuildContext context) {
//     return Consumer<ProfileController>(
//       builder: (context, controller, child) {
//         return moments.isEmpty
//             ? Center(
//                 child: Text(
//                   'No moments available. Create a new post!',
//                   style: Theme.of(context).textTheme.bodyLarge,
//                 ),
//               )
//             : ListView.builder(
//                 itemCount: momentPostList.length + 1,
//                 itemBuilder: (context, index) {
//                   if (index == 0) {
//                     return ListTile(
//                       onTap: () {
//                         //!   Navigator.pushNamed(AppRoute.post);
//                       },
//                       leading: CircleAvatar(
//                         backgroundImage: AssetImage(AppImages.profilePhoto),
//                       ),
//                       title: Text(
//                         "What's on your mind?",
//                         style: textTheme(
//                           context,
//                         ).titleSmall?.copyWith(color: AppColors.textGrey),
//                       ),
//                     );
//                   } else {
//                     final moment = momentPostList[index - 1];
//                     return Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         if (moment.isReported)
//                           buildReportedMessage(moment)
//                         else
//                           _buildPostContent(context, moment, index - 1),
//                         const SizedBox(height: 20),
//                       ],
//                     );
//                   }
//                 },
//               );
//       },
//     );
//   }

//   Widget _buildPostContent(BuildContext context, MomentPost moment, int index) {
//     _pageControllers[index] ??= PageController();

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         ListTile(
//           contentPadding: const EdgeInsets.symmetric(horizontal: 7.0),
//           leading: CircleAvatar(
//             backgroundImage: AssetImage(moment.profileImage),
//           ),
//           title: Text(
//             moment.authorName,
//             style: Theme.of(
//               context,
//             ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
//           ),
//           subtitle: Text(
//             moment.location,
//             style: Theme.of(
//               context,
//             ).textTheme.labelSmall?.copyWith(color: AppColors.textGrey),
//           ),
//           trailing: IconButton(
//             onPressed: () {
//               _showOptionsDialog(context, moment);
//             },
//             icon: const Icon(Icons.more_vert),
//           ),
//         ),
//         if (moment.mediaUrls.isNotEmpty)
//           _buildMediaSlider(context, moment, index),
//         Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 8),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   Text('${moment.likes} Likes'),
//                   const Spacer(),
//                   IconButton(
//                     onPressed: () {
//                       setState(() {
//                         moment.isLiked = !moment.isLiked;
//                         moment.isLiked ? moment.likes++ : moment.likes--;
//                       });
//                     },
//                     icon: Icon(
//                       size: 20,
//                       moment.isLiked
//                           ? CupertinoIcons.heart_fill
//                           : CupertinoIcons.heart,
//                       color: moment.isLiked
//                           ? AppColors.appRed
//                           : Theme.of(context).colorScheme.outline,
//                     ),
//                   ),
//                   IconButton(
//                     onPressed: () {
//                       showModalBottomSheet(
//                         context: context,
//                         isScrollControlled: true,
//                         backgroundColor: Colors.transparent,
//                         builder: (_) => const CommentBottomSheet(),
//                       );
//                     },
//                     icon: SvgPicture.asset(AppIcon.commentIcon2),
//                   ),
//                   Consumer<ShareProvider>(
//                     builder: (context, value, child) {
//                       return IconButton(
//                         onPressed: () {
//                           value.shareVideo(moment.profileImage);
//                         },
//                         icon: SvgPicture.asset(AppIcon.sendIcon),
//                       );
//                     },
//                   ),
//                 ],
//               ),
//               RichText(
//                 text: TextSpan(
//                   children: [
//                     TextSpan(
//                       text: '${moment.authorName} ',
//                       style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     TextSpan(
//                       text: moment.isExpanded
//                           ? moment.caption
//                           : moment.caption.length > 50
//                           ? '${moment.caption.substring(0, 50)}...'
//                           : moment.caption,
//                       style: Theme.of(context).textTheme.bodyMedium,
//                     ),
//                     if (moment.caption.length > 50)
//                       TextSpan(
//                         text: moment.isExpanded ? ' less' : ' more',
//                         style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                           fontWeight: FontWeight.w600,
//                         ),
//                         recognizer: TapGestureRecognizer()
//                           ..onTap = () {
//                             setState(() {
//                               moment.isExpanded = !moment.isExpanded;
//                             });
//                           },
//                       ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 6),
//               TextButton(
//                 onPressed: () {
//                   showModalBottomSheet(
//                     context: context,
//                     isScrollControlled: true,
//                     backgroundColor: Colors.transparent,
//                     builder: (_) => const CommentBottomSheet(),
//                   );
//                 },
//                 child: Text(
//                   'View all ${moment.commentCount} comments',
//                   style: Theme.of(
//                     context,
//                   ).textTheme.bodyLarge?.copyWith(color: AppColors.textGrey),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildMediaSlider(BuildContext context, MomentPost moment, int index) {
//     final controller = _pageControllers[index]!;
//     _currentPages[index] ??= 0; // Ensure initial page is tracked

//     return Stack(
//       alignment: Alignment.bottomCenter,
//       children: [
//         SizedBox(
//           height: 350,
//           child: PageView.builder(
//             controller: controller,
//             itemCount: moment.mediaUrls.length,
//             onPageChanged: (newPage) {
//               setState(() {
//                 _currentPages[index] = newPage;
//               });
//             },
//             itemBuilder: (context, mediaIndex) {
//               log(moment.mediaUrls.toString());
//               final mediaUrl = moment.mediaUrls[mediaIndex];
//               print('mediaUrl: $mediaUrl'); // Log the mediaUrl

//               // If mediaUrl is a local image (starts with 'file://')
//               if (!mediaUrl.contains('http')) {
//                 return GestureDetector(
//                   onTap: () {
//                     _showFullScreenMedia(context, mediaUrl);
//                   },
//                   child: Image.file(
//                     File(mediaUrl), // Local file path
//                     fit: BoxFit.cover,
//                   ),
//                 );
//               }
//               // If mediaUrl is a network image
//               else if (mediaUrl.startsWith('http://') ||
//                   mediaUrl.startsWith('https://')) {
//                 return CachedNetworkImage(
//                   imageUrl: mediaUrl, // URL of the image
//                   fit: BoxFit.cover,
//                   placeholder: (context, url) => Shimmer.fromColors(
//                     baseColor: AppColors.greyText,
//                     highlightColor: AppColors.greyText.withOpacity(0.5),
//                     child: Container(color: AppColors.greyText),
//                   ),
//                   errorWidget: (context, url, error) => const Center(
//                     child: Text(
//                       'Error loading image',
//                       style: TextStyle(color: Colors.red),
//                     ),
//                   ),
//                 );
//               } else {
//                 // Handle unsupported format
//                 return const Center(child: Text("Unsupported image format"));
//               }
//             },
//           ),
//         ),
//         if (moment.mediaUrls.length > 1)
//           Positioned(
//             bottom: 10,
//             child: SmoothPageIndicator(
//               controller: controller,
//               count: moment.mediaUrls.length,
//               effect: ScrollingDotsEffect(
//                 activeDotColor: Theme.of(context).colorScheme.onPrimary,
//                 dotColor: AppColors.greyText,
//                 dotHeight: 8,
//                 dotWidth: 8,
//                 spacing: 8,
//               ),
//             ),
//           ),
//       ],
//     );
//   }

//   Widget _buildVideoPlayer(String videoUrl) {
//     final VideoPlayerController controller =
//         VideoPlayerController.network(videoUrl)
//           ..initialize().then((_) {
//             setState(() {});
//           });

//     return FutureBuilder(
//       future: controller.initialize(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.done) {
//           return AspectRatio(
//             aspectRatio: controller.value.aspectRatio,
//             child: VideoPlayer(controller),
//           );
//         } else if (snapshot.hasError) {
//           return const Center(
//             child: Text(
//               "Error loading video",
//               style: TextStyle(color: Colors.red),
//             ),
//           );
//         } else {
//           return const Center(child: CircularProgressIndicator());
//         }
//       },
//     );
//   }

//   void _showOptionsDialog(BuildContext context, MomentPost moment) {
//     showDialog(
//       context: context,
//       builder: (context) {
//         return Dialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(10),
//           ),
//           child: Padding(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 TextButton(
//                   onPressed: () {
//                     //! Navigator.pop();
//                     //! context.pushNamed(AppRoute.reportpage);
//                   },
//                   child: Text(
//                     "Report",
//                     style: Theme.of(context).textTheme.titleSmall,
//                   ),
//                 ),
//                 TextButton(
//                   onPressed: () {},
//                   child: Text(
//                     "Copy Link",
//                     style: Theme.of(context).textTheme.titleSmall,
//                   ),
//                 ),
//                 TextButton(
//                   onPressed: () {},
//                   child: Text(
//                     "Share Link",
//                     style: Theme.of(context).textTheme.titleSmall,
//                   ),
//                 ),
//                 TextButton(
//                   onPressed: () {},
//                   child: Text(
//                     "Unfollow",
//                     style: Theme.of(context).textTheme.titleSmall,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget buildReportedMessage(MomentPost moment) {
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         children: [
//           const Icon(Icons.check_circle, color: Colors.green, size: 40),
//           const SizedBox(height: 16),
//           Text(
//             "Thanks for reporting this post",
//             style: Theme.of(
//               context,
//             ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
//             textAlign: TextAlign.center,
//           ),
//           const SizedBox(height: 8),
//           Text(
//             "We use spam reports as an indicator to understand problems that we're having with spam.",
//             style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//               color: AppColors.textGrey.withOpacity(0.7),
//             ),
//             textAlign: TextAlign.center,
//           ),
//           const SizedBox(height: 16),
//           TextButton(
//             onPressed: () {
//               setState(() {
//                 moment.isReported = false;
//               });
//             },
//             child: Text(
//               "Show Post",
//               style: Theme.of(
//                 context,
//               ).textTheme.bodyMedium?.copyWith(color: Colors.red),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showFullScreenMedia(BuildContext context, String mediaUrl) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => FullScreenMediaPage(mediaUrl: mediaUrl),
//       ),
//     );
//   }
// }
