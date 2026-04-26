import 'dart:ui';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:globilive/core/theme/colorscheme.dart';
import 'package:globilive/features/multi_guest_stream/model/multi_guest_seat_user_model.dart';
import 'package:globilive/features/multi_guest_stream/widgets/multi_guest_invited_seat_widget.dart';
import 'package:globilive/features/multi_guest_stream/widgets/multi_guest_user_selection_bottom_sheet.dart';
import 'package:globilive/widgets/custom_snackbar.dart';

class SeatGrid extends StatefulWidget {
  final int seatCount;
  final double? width;
  final double? height;
  final String hostName;
  final String hostImage;
  final bool isHost;

  const SeatGrid({
    super.key,
    required this.seatCount,
    this.width,
    this.height,
    required this.hostName,
    required this.hostImage,
    this.isHost = false,
  });

  @override
  State<SeatGrid> createState() => SeatGridState();
}

class SeatGridState extends State<SeatGrid> with WidgetsBindingObserver {
  final Map<int, MultiGuestSeatUser> invitedUsers = {};
  final Set<int> muted = <int>{};

  // ── Host state ────────────────────────────────────────────────────────────
  bool hostMuted = false;
  bool hostCameraOn = false; // starts OFF — user must explicitly turn on

  // ── Camera ────────────────────────────────────────────────────────────────
  CameraController? _cameraController;
  bool _isCameraInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      _cameraController?.dispose();
      if (mounted) setState(() => _isCameraInitialized = false);
    } else if (state == AppLifecycleState.resumed && hostCameraOn) {
      _initCamera();
    }
  }

  // ── Camera lifecycle ──────────────────────────────────────────────────────

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        showSnackbar(
            message: 'No camera found on this device', isError: true);
        if (mounted) setState(() => hostCameraOn = false);
        return;
      }
      // Prefer front camera
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) return;
      setState(() {
        _cameraController = controller;
        _isCameraInitialized = true;
      });
    } catch (e) {
      debugPrint('SeatGrid camera init error: $e');
      if (mounted) {
        showSnackbar(message: 'Could not open camera', isError: true);
        setState(() {
          hostCameraOn = false;
          _isCameraInitialized = false;
        });
      }
    }
  }

  Future<void> _disposeCamera() async {
    await _cameraController?.dispose();
    _cameraController = null;
    if (mounted) setState(() => _isCameraInitialized = false);
  }

  // ── Public API (called by header via GlobalKey) ───────────────────────────

  void muteHost() {
    if (hostMuted) {
      showSnackbar(message: 'You are already muted');
      return;
    }
    setState(() => hostMuted = true);
    showSnackbar(message: 'Microphone muted 🔇');
  }

  void unmuteHost() {
    if (!hostMuted) return;
    setState(() => hostMuted = false);
    showSnackbar(message: 'Microphone unmuted 🎙️');
  }

  void turnOnHostCamera() {
    setState(() => hostCameraOn = true);
    _initCamera();
  }

  void turnOffHostCamera() {
    setState(() => hostCameraOn = false);
    _disposeCamera();
    showSnackbar(message: 'Camera turned off');
  }

  // ── Seat management ───────────────────────────────────────────────────────

  /// Public entry point so external widgets (e.g. the screen's Invite button)
  /// can open the invite sheet for a given seat [index].
  void openInviteSheet(int index) => _openBottomSheet(index);

  void _openBottomSheet(int index) {
    if (!widget.isHost) {
      showSnackbar(
          message: 'Only the host can invite users', isError: true);
      return;
    }
    // Exclude already-seated UIDs so same person can't be invited twice
    final excludeUids = invitedUsers.values.map((u) => u.id).toSet();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return MultiGuestUserSelectionBottomSheet(
          excludeUids: excludeUids,
          onUserSelected: (user) {
            setState(() {
              invitedUsers[index] = MultiGuestSeatUser(
                id: user.uid,        // real UID from Firestore
                name: user.name,
                image: user.image,
                caption: user.bio,
              );
            });
          },
        );
      },
    );
  }

  void _kickOut(int index) {
    final removed = invitedUsers.remove(index);
    muted.remove(index);
    setState(() {});
    if (removed != null) {
      showSnackbar(
          message: '${removed.name} has been kicked out of the stream');
    }
  }

  void _reportUser(int index) {
    final removed = invitedUsers.remove(index);
    muted.remove(index);
    setState(() {});
    if (removed != null) {
      showSnackbar(message: '${removed.name} has been reported');
    }
  }

  void _muteUser(int index) {
    final user = invitedUsers[index];
    if (user == null) return;
    if (muted.contains(index)) {
      showSnackbar(message: '${user.name} is already muted');
      return;
    }
    setState(() => muted.add(index));
    showSnackbar(message: '${user.name} has been muted');
  }

  void _unmuteUser(int index) {
    final user = invitedUsers[index];
    if (user == null) return;
    if (muted.remove(index)) {
      setState(() {});
      showSnackbar(message: '${user.name} has been unmuted');
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  Widget _withCellBorder(ThemeData theme, Widget child) {
    return Container(
      decoration: BoxDecoration(
        border:
            Border.all(color: theme.colorScheme.outlineVariant, width: 1),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = widget.width ?? MediaQuery.of(context).size.width;
    final screenHeight = widget.height ?? MediaQuery.of(context).size.height;

    Widget wrapSized(Widget child) =>
        SizedBox(width: screenWidth, height: screenHeight, child: child);

    if (widget.seatCount == 1) {
      return wrapSized(_buildSeatCell(
          index: 0,
          theme: theme,
          screenWidth: screenWidth,
          screenHeight: screenHeight,
          isLarge: true));
    }

    if (widget.seatCount == 2) {
      return wrapSized(Row(children: [
        Expanded(
            child: _buildSeatCell(
                index: 0,
                theme: theme,
                screenWidth: screenWidth / 2,
                screenHeight: screenHeight)),
        Expanded(
            child: _buildSeatCell(
                index: 1,
                theme: theme,
                screenWidth: screenWidth / 2,
                screenHeight: screenHeight)),
      ]));
    }

    if (widget.seatCount == 4 || widget.seatCount == 16) {
      final cross = widget.seatCount == 4 ? 2 : 4;
      return wrapSized(LayoutBuilder(builder: (context, constraints) {
        final rowsCount = (widget.seatCount / cross).ceil();
        final cellW = constraints.maxWidth / cross;
        final cellH = constraints.maxHeight / rowsCount;
        final aspect = cellW / cellH;
        return GridView.builder(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cross,
            crossAxisSpacing: 0,
            mainAxisSpacing: 0,
            childAspectRatio: aspect,
          ),
          itemCount: widget.seatCount,
          itemBuilder: (context, index) => _buildSeatCell(
              index: index,
              theme: theme,
              screenWidth: cellW,
              screenHeight: cellH),
        );
      }));
    }

    if (widget.seatCount == 9) {
      return wrapSized(_buildSplitLayout(
          smallIndices: List<int>.generate(8, (i) => i + 1), theme: theme));
    }

    if (widget.seatCount == 13) {
      return wrapSized(_buildQuadrant13Layout(
          smallIndices: List<int>.generate(12, (i) => i + 1),
          theme: theme));
    }

    return wrapSized(LayoutBuilder(builder: (context, constraints) {
      const cross = 4;
      final rowsCount = (widget.seatCount / cross).ceil();
      final cellW = constraints.maxWidth / cross;
      final cellH = constraints.maxHeight / rowsCount;
      final aspect = cellW / cellH;
      return GridView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cross,
          crossAxisSpacing: 0,
          mainAxisSpacing: 0,
          childAspectRatio: aspect,
        ),
        itemCount: widget.seatCount,
        itemBuilder: (context, index) => _buildSeatCell(
            index: index,
            theme: theme,
            screenWidth: cellW,
            screenHeight: cellH),
      );
    }));
  }

  Widget _buildSplitLayout(
      {required List<int> smallIndices, required ThemeData theme}) {
    return LayoutBuilder(builder: (context, constraints) {
      final halfW = constraints.maxWidth / 2.0;
      final fullH = constraints.maxHeight;
      const cols = 2;
      final rows = (smallIndices.length / cols).ceil();
      final cellAspect = (halfW / cols) / (fullH / rows);

      return Row(children: [
        SizedBox(
            width: halfW,
            height: fullH,
            child: _buildSeatCell(
                index: 0,
                theme: theme,
                screenWidth: halfW,
                screenHeight: fullH,
                isLarge: true)),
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
                  index: idx,
                  theme: theme,
                  screenWidth: halfW / cols,
                  screenHeight: fullH / rows);
            },
          ),
        ),
      ]);
    });
  }

  Widget _buildQuadrant13Layout(
      {required List<int> smallIndices, required ThemeData theme}) {
    final g1 = smallIndices.sublist(0, 4);
    final g2 = smallIndices.sublist(4, 8);
    final g3 = smallIndices.sublist(8, 12);

    Widget buildQuadrantGrid(List<int> group) {
      return LayoutBuilder(builder: (context, constraints) {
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
            return _buildSeatCell(
                index: idx,
                theme: theme,
                screenWidth: constraints.maxWidth / 2,
                screenHeight: constraints.maxHeight / 2);
          },
        );
      });
    }

    return LayoutBuilder(builder: (context, constraints) {
      final halfW = constraints.maxWidth / 2;
      final halfH = constraints.maxHeight / 2;
      return Column(children: [
        SizedBox(
          height: halfH,
          child: Row(children: [
            SizedBox(
                width: halfW,
                height: halfH,
                child: _buildSeatCell(
                    index: 0,
                    theme: theme,
                    screenWidth: halfW,
                    screenHeight: halfH,
                    isLarge: true)),
            SizedBox(
                width: halfW,
                height: halfH,
                child: buildQuadrantGrid(g1)),
          ]),
        ),
        SizedBox(
          height: halfH,
          child: Row(children: [
            SizedBox(
                width: halfW,
                height: halfH,
                child: buildQuadrantGrid(g2)),
            SizedBox(
                width: halfW,
                height: halfH,
                child: buildQuadrantGrid(g3)),
          ]),
        ),
      ]);
    });
  }

  Widget _buildSeatCell({
    required int index,
    required ThemeData theme,
    double? screenWidth,
    double? screenHeight,
    bool isLarge = false,
  }) {
    // ── HOST SEAT (index 0) ────────────────────────────────────────────────
    if (index == 0) {
      final minSide = screenWidth ?? screenHeight ?? 80;
      final avatarRadius =
          (minSide * (isLarge ? 0.28 : 0.23)).clamp(18.0, 64.0);

      return _withCellBorder(
        theme,
        LayoutBuilder(builder: (context, _) {
          return Stack(
            fit: StackFit.expand,
            children: [
              // ── Background (camera / loading / blurred avatar) ──────────
              if (hostCameraOn && _isCameraInitialized &&
                  _cameraController != null)
                // ✅ Live camera preview
                SizedBox.expand(
                  child: FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: _cameraController!.value.previewSize?.height ?? 1,
                      height: _cameraController!.value.previewSize?.width ?? 1,
                      child: CameraPreview(_cameraController!),
                    ),
                  ),
                )
              else if (hostCameraOn && !_isCameraInitialized)
                // ⏳ Camera turning on
                Container(
                  color: Colors.black87,
                  child: const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: Colors.white),
                        SizedBox(height: 8),
                        Text(
                          'Starting camera…',
                          style: TextStyle(
                              color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                )
              else
                // 📷 Camera OFF → blurred profile picture + avatar
                Stack(fit: StackFit.expand, children: [
                  Positioned.fill(
                    child: ImageFiltered(
                      imageFilter:
                          ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                      child: Image.network(
                        widget.hostImage,
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                        errorBuilder: (_, __, ___) => Container(
                          color: theme.colorScheme.surfaceVariant
                              .withOpacity(0.35),
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: CircleAvatar(
                      radius: avatarRadius,
                      backgroundImage: NetworkImage(widget.hostImage),
                    ),
                  ),
                ]),

              // ── HOST badge ───────────────────────────────────────────────
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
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

              // ── Muted indicator ──────────────────────────────────────────
              if (hostMuted)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.55),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.mic_off,
                        size: 18, color: Colors.white),
                  ),
                ),
            ],
          );
        }),
      );
    }

    // ── INVITED GUEST SEAT ─────────────────────────────────────────────────
    if (invitedUsers.containsKey(index)) {
      final isMuted = muted.contains(index);
      return _withCellBorder(
        theme,
        Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              invitedUsers[index]!.image,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              errorBuilder: (_, __, ___) => Container(
                color: theme.colorScheme.surfaceVariant.withOpacity(0.35),
              ),
            ),
            Container(color: Colors.black.withOpacity(0.18)),
            MultiGuestInvitedSeat(
              key: ValueKey('invited-$index-muted-$isMuted'),
              user: invitedUsers[index]!,
              index: index,
              canManage: widget.isHost,
              isMuted: isMuted,
              onKickOut: () => _kickOut(index),
              onMute: () => _muteUser(index),
              onUnmute: () => _unmuteUser(index),
              onReport: () => _reportUser(index),
            ),
          ],
        ),
      );
    }

    // ── EMPTY SEAT ─────────────────────────────────────────────────────────
    return _withCellBorder(
      theme,
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (widget.isHost) {
            _openBottomSheet(index);
          } else {
            showSnackbar(
                message: 'Only the host can invite users', isError: true);
          }
        },
        child: Container(
          width: double.infinity,
          height: double.infinity,
          color: theme.colorScheme.surfaceVariant.withOpacity(0.35),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.add, size: 28),
                const SizedBox(height: 4),
                Text(
                  'Invite',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorSchemeLight.surface,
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
