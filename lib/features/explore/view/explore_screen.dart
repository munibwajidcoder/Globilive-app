import 'package:flutter/material.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/explore/widgets/audio_sream_card.dart';
import 'package:globilive/features/pk_battle_stream/models/matchmodal.dart';
import 'package:globilive/features/pk_battle_stream/view/viewer/viewer_pk_matches_list_screen.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:shimmer/shimmer.dart';
import 'package:globilive/features/explore/models/stream_model.dart';
import 'package:globilive/features/explore/widgets/stream_card_widget.dart';
import 'package:globilive/firebase_services/providers/live_stream_provider.dart';
import 'package:provider/provider.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> _tabTitles = ["Live", "Audio", "Multi", "PK"];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget _buildShimmerCard() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          border: Border.all(color: Colors.white, width: 1),
        ),
      ),
    );
  }

  Widget _buildStreamGrid(StreamType type) {
    return StreamBuilder<List<StreamModel>>(
      stream: context.read<LiveStreamProvider>().getStreams(type),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 0,
              crossAxisSpacing: 0,
              childAspectRatio: 0.8,
            ),
            itemCount: 6,
            itemBuilder: (context, index) => _buildShimmerCard(),
          );
        }

        if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}", style: const TextStyle(color: Colors.white)));
        }

        final streams = snapshot.data ?? [];

        if (streams.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.tv_off, size: 64, color: Colors.white.withOpacity(0.5)),
                const SizedBox(height: 16),
                Text(
                  "No Active ${type.name.toUpperCase()} Streams",
                  style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          );
        }

        return GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 0,
            crossAxisSpacing: 0,
            childAspectRatio: 0.8,
          ),
          itemCount: streams.length,
          itemBuilder: (context, index) {
            final stream = streams[index];
            return TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: Duration(milliseconds: 300 + index * 30),
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.scale(
                    scale: 0.9 + (0.1 * value),
                    child: child,
                  ),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white.withOpacity(0.1), width: 0.5),
                ),
                child: stream.type == StreamType.audio
                    ? AudioStreamCardWidget(stream: stream)
                    : StreamCardWidget(
                        stream: stream,
                        onTap: () {
                          if (!mounted) return;
                          if (stream.type == StreamType.live) {
                            Navigator.pushNamed(
                              context,
                              AppRouteNames.viewerSingleLiveStreamScreen,
                              arguments: stream,
                            );
                          } else if (stream.type == StreamType.multi) {
                            Navigator.pushNamed(
                              context,
                              AppRouteNames.viewerMultiGuestLiveStreamscreen,
                              arguments: stream,
                            );
                          } else if (stream.type == StreamType.pk) {
                            Navigator.pushNamed(
                              context,
                              AppRouteNames.viewerPkMatchScreen,
                              arguments: stream,
                            );
                          }
                        },
                      ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildButtonTabBar(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: List.generate(_tabTitles.length, (index) {
          final bool isSelected = _tabController.index == index;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                if (!mounted) return;
                setState(() {
                  _tabController.index = index;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: isSelected
                      ? const LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Color(0xFFF17557),
                            Color(0xFF9C4BD4),
                            Color(0xFF5701FF),
                          ],
                          stops: [0.0, 0.5, 1.0],
                        )
                      : null,
                  color: isSelected ? null : Colors.transparent,
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: const Color(0xFF5701FF).withOpacity(0.25),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                  border: Border.all(
                    color: isSelected
                        ? Colors.white.withOpacity(0.25)
                        : Colors.transparent,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  _tabTitles[index],
                  style: textTheme(context).bodyLarge?.copyWith(
                    color: isSelected
                        ? theme.colorScheme.onPrimary
                        : theme.colorScheme.surface,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Explore Streams",
          style: textTheme(context).headlineSmall?.copyWith(
            color: colorScheme(context).surface,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: _buildButtonTabBar(context),
        ),
      ),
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
        child: SafeArea(
          child: TabBarView(
            controller: _tabController,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _buildStreamGrid(StreamType.live),
              _buildStreamGrid(StreamType.audio),
              _buildStreamGrid(StreamType.multi),
              _buildStreamGrid(StreamType.pk), // Make PK dynamic too
            ],
          ),
        ),
      ),
    );
  }
}
