import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/pk_battle_stream/models/matchmodal.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:shimmer/shimmer.dart';

class ViewerPkMatchesListScreen extends StatefulWidget {
  const ViewerPkMatchesListScreen({super.key, required this.matchups});
  final List<Matchup> matchups;

  @override
  State<ViewerPkMatchesListScreen> createState() =>
      _ViewerPkMatchesListScreenState();
}

class _ViewerPkMatchesListScreenState extends State<ViewerPkMatchesListScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  void navigateToMatchScreen(BuildContext context, int index) {
    Navigator.pushNamed(
      context,
      AppRouteNames.viewerPkMatchScreen,
      arguments: {'index': index},
    );
  }

  Widget _buildShimmerCard() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        height: 200,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          border: Border.all(color: Colors.white, width: 1),
          borderRadius: BorderRadius.circular(15),
        ),
      ),
    );
  }

  Widget _buildPkCard(int index) {
    final matchup = widget.matchups[index];
    final double width = MediaQuery.of(context).size.width;
    final double totalVotes = matchup.leftUserVotes + matchup.rightUserVotes > 0
        ? matchup.leftUserVotes + matchup.rightUserVotes
        : 1;

    return GestureDetector(
      onTap: () => navigateToMatchScreen(context, index),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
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
          border: Border.all(color: Colors.white, width: 1),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: 180,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    right: width / 2.8,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(15),
                      ),
                      child: ClipPath(
                        clipper: LeftClipper(),
                        child: Image.network(
                          matchup.leftUserImage,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    left: width / 2.3,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.horizontal(
                        right: Radius.circular(15),
                      ),
                      child: ClipPath(
                        clipper: RightClipper(),
                        child: Image.network(
                          matchup.rightUserImage,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: Image.asset(
                      AppImages.vs,
                      width: 50,
                      height: 50,
                      fit: BoxFit.contain,
                    ),
                  ),
                  Positioned(
                    bottom: 10,
                    left: 10,
                    child: Row(
                      children: [
                        SvgPicture.asset(AppIcon.starYellow),
                        const SizedBox(width: 2),
                        Text(
                          matchup.leftUserName,
                          style: textTheme(context).bodyMedium?.copyWith(
                            color: colorScheme(context).onPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: 10,
                    left: (width / 2) + 10,
                    child: Row(
                      children: [
                        SvgPicture.asset(AppIcon.starBlue),
                        const SizedBox(width: 2),
                        Text(
                          matchup.rightUserName,
                          style: textTheme(context).bodyMedium?.copyWith(
                            color: colorScheme(context).onPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Image.asset(AppImages.lose),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Image.asset(AppImages.win),
                  ),
                ],
              ),
            ),
            Stack(
              alignment: Alignment.center,
              children: [
                LinearProgressIndicator(
                  value: matchup.leftUserVotes / totalVotes,
                  backgroundColor: Colors.red,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Colors.purple,
                  ),
                  minHeight: 20,
                  borderRadius: BorderRadius.circular(20),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        '${matchup.leftUserVotes.toInt()}',
                        style: textTheme(context).labelSmall?.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        '${matchup.rightUserVotes.toInt()}',
                        style: textTheme(context).labelSmall?.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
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
        child: _isLoading
            ? ListView.builder(
                itemCount: 10,
                itemBuilder: (context, index) => _buildShimmerCard(),
              )
            : ListView.builder(
                itemCount: widget.matchups.length,
                itemBuilder: (context, index) {
                  return TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: Duration(milliseconds: 400 + index * 50),
                    builder: (context, value, child) {
                      return Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(50 * (1 - value), 0),
                          child: child,
                        ),
                      );
                    },
                    child: _buildPkCard(index),
                  );
                },
              ),
      ),
    );
  }
}

class LeftClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.moveTo(0, 0);
    path.lineTo(0, size.height);
    path.lineTo(size.width * 0.7, size.height);
    path.lineTo(size.width * 0.9, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class RightClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.moveTo(size.width * 0.2, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
