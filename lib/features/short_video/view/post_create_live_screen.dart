import 'package:flutter/material.dart';
import 'package:globilive/features/short_video/view/camera_preview_screen.dart';
// import 'package:globilive/features/short_video/view/create_screen.dart';

class PostCreateLiveScreen extends StatefulWidget {
  final int initialIndex;
  const PostCreateLiveScreen({super.key, this.initialIndex = 0});

  @override
  State<PostCreateLiveScreen> createState() => _PostCreateLiveScreenState();
}

class _PostCreateLiveScreenState extends State<PostCreateLiveScreen> {
  @override
  Widget build(BuildContext context) {
    return CameraPreviewScreen();
    // const double tabBarHeight = 64.0;

    // return DefaultTabController(
    //   length: 2,
    //   initialIndex: widget.initialIndex,
    //   child: Scaffold(
    //     backgroundColor: Colors.black,
    //     body: Column(
    //       children: [
    //         // Expanded area for TabBarView - the body will not be overlapped by the TabBar
    //         Expanded(
    //           child: TabBarView(
    //             physics: const NeverScrollableScrollPhysics(),
    //             children: [
    //               // Use the embeddable body widgets (no nested Scaffold)
    //               CameraPreviewScreen(),
    //               CreateScreenBody(),
    //             ],
    //           ),
    //         ),

    //         // Space separator + TabBar at the bottom (fixed height)
    //         Container(
    //           height: tabBarHeight,
    //           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    //           color: Colors.transparent,
    //           child: SafeArea(
    //             top: false,
    //             child: Material(
    //               color: Colors.transparent,
    //               child: Container(
    //                 decoration: BoxDecoration(
    //                   color: Colors.black.withOpacity(0.35),
    //                   borderRadius: BorderRadius.circular(28),
    //                   border: Border.all(color: Colors.white24),
    //                 ),
    //                 padding: const EdgeInsets.symmetric(
    //                   horizontal: 6,
    //                   vertical: 6,
    //                 ),
    //                 child: TabBar(
    //                   // Removes the underline indicator
    //                   indicatorColor: Colors.transparent,
    //                   dividerColor: Colors.transparent,

    //                   // Centers tabs
    //                   tabAlignment: TabAlignment.center,
    //                   // (for older Flutter versions)
    //                   // isScrollable: false,

    //                   // Only change text color
    //                   labelColor: Colors.white,
    //                   unselectedLabelColor: Colors.grey,

    //                   labelStyle: const TextStyle(
    //                     fontWeight: FontWeight.w600,
    //                     fontSize: 14,
    //                   ),
    //                   unselectedLabelStyle: const TextStyle(
    //                     fontWeight: FontWeight.w500,
    //                     fontSize: 14,
    //                   ),

    //                   tabs: const [
    //                     Tab(text: 'POST'),
    //                     Tab(text: 'CREATE'),
    //                   ],
    //                 ),
    //               ),
    //             ),
    //           ),
    //         ),
    //       ],
    //     ),
    //   ),
    // );
  }
}
