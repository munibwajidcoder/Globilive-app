import 'package:flutter/material.dart';
import 'package:globilive/features/short_video/widgets/bottom_controls.dart';
import 'package:globilive/features/short_video/widgets/camera__view.dart';
import 'package:globilive/features/short_video/widgets/camera_top_bar.dart';
import 'package:globilive/features/short_video/widgets/right_controls.dart';
import 'package:globilive/firebase_services/providers/camera_state_provider.dart';
import 'package:globilive/firebase_services/providers/recording_provider.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:provider/provider.dart';

class CameraPreviewScreen extends StatefulWidget {
  const CameraPreviewScreen({super.key});

  @override
  State<CameraPreviewScreen> createState() => _CameraPreviewScreenState();
}

class _CameraPreviewScreenState extends State<CameraPreviewScreen>
    with WidgetsBindingObserver {
  late CameraStateProvider _cameraProvider;
  late RecordingProvider _recordingProvider;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _initialized = false;
    _cleanupCamera();
    super.dispose();
  }

  Future<void> _cleanupCamera() async {
    try {
      if (_recordingProvider.isRecording) {
        await _cameraProvider.stopRecording(_recordingProvider, onStop: (_) {});
      }
      await _cameraProvider.closeCameraPreview();
    } catch (e) {
      debugPrint('Error cleaning up camera: $e');
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    _cameraProvider = Provider.of<CameraStateProvider>(context, listen: false);
    _recordingProvider = Provider.of<RecordingProvider>(context, listen: false);
    if (_initialized) return;
    _initialized = true;
    Future.microtask(() async {
      try {
        await _cameraProvider.initializeCamera();
      } catch (e) {
        debugPrint("Camera init error: $e");
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;

    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _cameraProvider.pauseCamera();
    } else if (state == AppLifecycleState.resumed) {
      if (!_cameraProvider.isCameraInitialized) {
        _initializeCamera();
      }
    }
  }

  Future<void> _initializeCamera() async {
    try {
      await _cameraProvider.initializeCamera();
    } catch (e) {
      if (mounted) {
        showSnackbar(message: 'Error initializing camera: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final recordingProvider = Provider.of<RecordingProvider>(context);
    final isRecording = recordingProvider.isRecording;

    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.black,

        body: Stack(
          children: [
            CameraView(),
            if (!isRecording)
              Positioned(top: 0, left: 0, right: 0, child: CameraTopBar()),
            if (!isRecording)
              Positioned(right: 15, top: 30, child: CameraRightControls()),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: CameraBottomControls(),
            ),
          ],
        ),
      ),
    );
  }
}
