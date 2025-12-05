import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:globilive/core/theme/colorscheme.dart';
import 'package:globilive/features/multi_guest_stream/model/multi_guest_seat_user_model.dart';
import 'package:globilive/features/multi_guest_stream/widgets/multi_guest_invited_seat_widget.dart';
import 'package:globilive/widgets/custom_snackbar.dart';

class MultiGuestViewerSeatGrid extends StatelessWidget {
  final int seatCount;
  final double? width;
  final double? height;
  final String hostName;
  final String hostImage;
  final Map<int, MultiGuestSeatUser> invitedUsers;
  final Set<int> mutedIndices;

  const MultiGuestViewerSeatGrid({
    super.key,
    required this.seatCount,
    this.width,
    this.height,
    required this.hostName,
    required this.hostImage,
    this.invitedUsers = const {},
    this.mutedIndices = const {},
  });

  Widget _withCellBorder(ThemeData theme, Widget child) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant, width: 1),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = width ?? MediaQuery.of(context).size.width;
    final screenHeight = height ?? MediaQuery.of(context).size.height;

    Widget wrapSized(Widget child) =>
        SizedBox(width: screenWidth, height: screenHeight, child: child);

    if (seatCount == 1) {
      return wrapSized(
        _buildSeatCell(context: context, index: 0, theme: theme, isLarge: true),
      );
    }

    if (seatCount == 2) {
      return wrapSized(
        Row(
          children: [
            Expanded(
              child: _buildSeatCell(context: context, index: 0, theme: theme),
            ),
            Expanded(
              child: _buildSeatCell(context: context, index: 1, theme: theme),
            ),
          ],
        ),
      );
    }

    if (seatCount == 4 || seatCount == 16) {
      final cross = seatCount == 4 ? 2 : 4;
      return wrapSized(
        LayoutBuilder(
          builder: (context, constraints) {
            final rowsCount = (seatCount / cross).ceil();
            final cellW = constraints.maxWidth / cross;
            final cellH = constraints.maxHeight / rowsCount;
            final aspect = cellW / cellH;
            return GridView.builder(
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cross,
                crossAxisSpacing: 0,
                mainAxisSpacing: 0,
                childAspectRatio: aspect,
              ),
              itemCount: seatCount,
              itemBuilder: (context, index) {
                return _buildSeatCell(
                  context: context,
                  index: index,
                  theme: theme,
                );
              },
            );
          },
        ),
      );
    }

    if (seatCount == 9) {
      final smallIndices = List<int>.generate(8, (i) => i + 1);
      return wrapSized(
        _buildSplitLayout(theme: theme, smallIndices: smallIndices),
      );
    }

    if (seatCount == 13) {
      final smallIndices = List<int>.generate(12, (i) => i + 1);
      return wrapSized(
        _buildQuadrant13Layout(theme: theme, smallIndices: smallIndices),
      );
    }

    return wrapSized(
      LayoutBuilder(
        builder: (context, constraints) {
          const cross = 4;

          return GridView.builder(
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cross,
              crossAxisSpacing: 0,
              mainAxisSpacing: 0,
              childAspectRatio: 1,
            ),
            itemBuilder: (context, index) =>
                _buildSeatCell(context: context, index: index, theme: theme),
            itemCount: seatCount,
          );
        },
      ),
    );
  }

  Widget _buildSplitLayout({
    required ThemeData theme,
    required List<int> smallIndices,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final halfW = constraints.maxWidth / 2.0;
        final fullH = constraints.maxHeight;

        const cols = 2;
        final rows = (smallIndices.length / cols).ceil();
        final cellAspect = (halfW / cols) / (fullH / rows);

        return Row(
          children: [
            SizedBox(
              width: halfW,
              height: fullH,
              child: _buildSeatCell(
                context: context,
                index: 0,
                theme: theme,
                isLarge: true,
              ),
            ),
            SizedBox(
              width: halfW,
              height: fullH,
              child: GridView.builder(
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 0,
                  mainAxisSpacing: 0,
                  childAspectRatio: cellAspect,
                ),
                itemCount: smallIndices.length,
                itemBuilder: (context, i) {
                  final idx = smallIndices[i];
                  return _buildSeatCell(
                    context: context,
                    index: idx,
                    theme: theme,
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildQuadrant13Layout({
    required ThemeData theme,
    required List<int> smallIndices,
  }) {
    final g1 = smallIndices.sublist(0, 4);
    final g2 = smallIndices.sublist(4, 8);
    final g3 = smallIndices.sublist(8, 12);

    Widget buildQuadrantGrid(List<int> group) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final aspect = constraints.maxWidth / constraints.maxHeight;
          return GridView.builder(
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 0,
              mainAxisSpacing: 0,
              childAspectRatio: aspect,
            ),
            itemCount: group.length,
            itemBuilder: (context, i) {
              final idx = group[i];
              return _buildSeatCell(context: context, index: idx, theme: theme);
            },
          );
        },
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final halfW = constraints.maxWidth / 2;
        final halfH = constraints.maxHeight / 2;

        return Column(
          children: [
            SizedBox(
              height: halfH,
              child: Row(
                children: [
                  SizedBox(
                    width: halfW,
                    height: halfH,
                    child: _buildSeatCell(
                      context: context,
                      index: 0,
                      theme: theme,
                      isLarge: true,
                    ),
                  ),
                  SizedBox(
                    width: halfW,
                    height: halfH,
                    child: buildQuadrantGrid(g1),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: halfH,
              child: Row(
                children: [
                  SizedBox(
                    width: halfW,
                    height: halfH,
                    child: buildQuadrantGrid(g2),
                  ),
                  SizedBox(
                    width: halfW,
                    height: halfH,
                    child: buildQuadrantGrid(g3),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSeatCell({
    required BuildContext context,
    required int index,
    required ThemeData theme,
    bool isLarge = false,
  }) {
    if (index == 0) {
      return _withCellBorder(
        theme,
        LayoutBuilder(
          builder: (context, constraints) {
            final minSide = constraints.biggest.shortestSide;
            final avatarRadius = (minSide * (isLarge ? 0.28 : 0.23)).clamp(
              18.0,
              64.0,
            );
            return Stack(
              fit: StackFit.expand,
              children: [
                ImageFiltered(
                  imageFilter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: Image.network(
                    hostImage,
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    errorBuilder: (_, __, ___) => Container(
                      color: theme.colorScheme.surfaceVariant.withOpacity(0.35),
                    ),
                  ),
                ),
                Container(color: Colors.black.withOpacity(0.18)),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.55),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'HOST',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: avatarRadius,
                        backgroundImage: NetworkImage(hostImage),
                      ),
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          hostName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      );
    }

    final invited = invitedUsers[index];
    if (invited != null) {
      final isMuted = mutedIndices.contains(index);
      return _withCellBorder(
        theme,
        AbsorbPointer(
          absorbing: true,
          child: MultiGuestInvitedSeat(
            key: ValueKey('viewer-invited-$index-muted-$isMuted'),
            user: invited,
            index: index,
            canManage: false,
            isMuted: isMuted,
          ),
        ),
      );
    }

    return _withCellBorder(
      theme,
      InkWell(
        onTap: () => showSnackbar(
          message: 'Only the host can invite users',
          isError: true,
        ),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          color: theme.colorScheme.surfaceVariant.withOpacity(0.20),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.add, size: 28),
                const SizedBox(height: 4),
                Text(
                  'Invite',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorSchemeLight.onPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
