// lib/widgets/like_button.dart
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:globilive/features/short_video/viewmodel/following_provider.dart';
import 'package:globilive/features/short_video/viewmodel/for_you_provider.dart';
import 'package:globilive/features/short_video/viewmodel/stem_provider.dart';
import 'package:globilive/features/short_video/viewmodel/explore_provider.dart';
import 'package:provider/provider.dart';

class LikeButton extends StatefulWidget {
  final int index;

  /// Optional scope identifier for the feed/tab (e.g. 'forYou','following',
  /// 'stem','explore'). When provided the like state cache is kept separate
  /// per-scope which ensures likes on one tab don't affect other tabs.
  final String? scope;

  const LikeButton({super.key, required this.index, this.scope});

  @override
  State<LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<LikeButton> {
  bool _isLiked = false;
  int _likeCount = 0;
  bool _initialized = false;

  // Cache per-provider+index state so likes are isolated per tab/screen
  // and survive widget rebuilds within the same app session.
  static final Map<String, Map<String, dynamic>> _stateCache = {};

  dynamic _resolveProvider(BuildContext context) {
    // Try to find a provider instance among the known providers.
    try {
      return Provider.of<ForYouProvider>(context, listen: false);
    } catch (_) {}
    try {
      return Provider.of<FollowingProvider>(context, listen: false);
    } catch (_) {}
    try {
      return Provider.of<StemProvider>(context, listen: false);
    } catch (_) {}
    try {
      return Provider.of<ExploreProvider>(context, listen: false);
    } catch (_) {}
    return null;
  }

  void _initFromProvider() {
    if (_initialized) return;
    final provider = _resolveProvider(context);
    String providerKey = provider != null
        ? provider.runtimeType.toString()
        : 'local';
    String key = '${widget.scope ?? providerKey}::${widget.index}';

    // If we already have cached local state for this provider+index, use it.
    if (_stateCache.containsKey(key)) {
      final cached = _stateCache[key]!;
      _isLiked = cached['isLiked'] as bool? ?? false;
      _likeCount = cached['likeCount'] as int? ?? 0;
    } else if (provider != null) {
      try {
        final reel = provider.reels[widget.index];
        _isLiked = reel.isLiked ?? false;
        _likeCount = reel.likeCount ?? 0;
      } catch (_) {}

      // store initial snapshot in cache so other rebuilds use the same local state
      _stateCache[key] = {'isLiked': _isLiked, 'likeCount': _likeCount};
    } else {
      // No provider and no cache: default values
      _isLiked = false;
      _likeCount = 0;
      _stateCache[key] = {'isLiked': _isLiked, 'likeCount': _likeCount};
    }
    _initialized = true;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _initFromProvider();
  }

  void _onTap() {
    setState(() {
      _isLiked = !_isLiked;
      _likeCount = _isLiked ? _likeCount + 1 : max(0, _likeCount - 1);
    });
    // Update cache so other instances for the same provider+index keep the
    // same local state across rebuilds within the app session.
    final provider = _resolveProvider(context);
    final providerKey = provider != null
        ? provider.runtimeType.toString()
        : 'local';
    final key = '${widget.scope ?? providerKey}::${widget.index}';
    _stateCache[key] = {'isLiked': _isLiked, 'likeCount': _likeCount};

    if (provider != null) {
      try {
        // still notify provider to perform any backend sync; provider's
        // notifyListeners may rebuild provider consumers but local cache
        // ensures this button's UI stays as the user expects.
        provider.toggleLike(widget.index);
      } catch (_) {
        // ignore if provider doesn't implement toggleLike
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Local state drives the UI so likes are independent per-screen.
    return Column(
      children: [
        GestureDetector(
          onTap: _onTap,
          child: Icon(
            Icons.favorite,
            color: _isLiked
                ? Theme.of(context).colorScheme.error
                : Theme.of(context).colorScheme.onPrimary,
            size: 40,
          ),
        ),
        Text(
          "${_likeCount}",
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
      ],
    );
  }
}
