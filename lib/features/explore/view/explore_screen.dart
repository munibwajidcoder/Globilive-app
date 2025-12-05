import 'package:flutter/material.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/explore/widgets/audio_sream_card.dart';
import 'package:globilive/features/pk_battle_stream/models/matchmodal.dart';
import 'package:globilive/features/pk_battle_stream/view/viewer/viewer_pk_matches_list_screen.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:shimmer/shimmer.dart';
import 'package:globilive/features/explore/models/stream_model.dart';
import 'package:globilive/features/explore/widgets/stream_card_widget.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  List<StreamModel> allStreams = [];
  final List<String> _tabTitles = ["Live", "Audio", "Multi", "PK"];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadStreams();
  }

  Future<void> _loadStreams() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      allStreams = [
        ...List.generate(
          10,
          (index) => StreamModel(
            id: 'audio$index',
            title: 'Audio Stream $index',
            hostName: 'Host $index',
            viewers: 100 + index * 5,
            thumbnailUrl: '',
            type: StreamType.audio,
          ),
        ),
        ...List.generate(
          10,
          (index) => StreamModel(
            id: 'single$index',
            title: 'Single Stream $index',
            hostName: 'Host $index',
            viewers: 80 + index * 3,
            thumbnailUrl: 'https://picsum.photos/seed/single$index/400/200',
            type: StreamType.live,
          ),
        ),
        ...List.generate(
          10,
          (index) => StreamModel(
            id: 'multi$index',
            title: 'Multi Broadcast $index',
            hostName: 'Host $index',
            viewers: 200 + index * 10,
            thumbnailUrl: 'https://picsum.photos/seed/multi$index/400/200',
            type: StreamType.multi,
          ),
        ),
      ];
    });
  }

  @override
  void dispose() {
    _tabController.dispose(); // ✅ important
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
    final streams = allStreams.where((s) => s.type == type).toList();
    return _isLoading
        ? GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 0,
              crossAxisSpacing: 0,
              childAspectRatio: 0.8,
            ),
            itemCount: 6,
            itemBuilder: (context, index) => _buildShimmerCard(),
          )
        : GridView.builder(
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
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 1),
                  ),
                  child: stream.type == StreamType.audio
                      ? AudioStreamCardWidget(stream: stream)
                      : StreamCardWidget(
                          stream: stream,
                          onTap: () {
                            if (!mounted) return; // ✅ safe navigation
                            if (stream.type == StreamType.live) {
                              Navigator.pushNamed(
                                context,
                                AppRouteNames.viewerSingleLiveStreamScreen,
                              );
                            } else if (stream.type == StreamType.multi) {
                              Navigator.pushNamed(
                                context,
                                AppRouteNames.viewerMultiGuestLiveStreamscreen,
                              );
                            }
                          },
                        ),
                ),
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
              ViewerPkMatchesListScreen(matchups: matchups),
            ],
          ),
        ),
      ),
    );
  }
}
