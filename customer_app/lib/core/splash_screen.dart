import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import '../providers/auth_provider.dart';
import '../features/auth/register_screen.dart';
import '../features/auth/personal_details_screen.dart';
import '../features/auth/business_details_screen.dart';
import '../features/auth/approval_pending_screen.dart';
import '../features/home/home_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  late VideoPlayerController _controller;
  bool _isVideoFinished = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _checkInitialState();
  }

  void _checkInitialState() async {
    // Wait until cache is checked
    while (!ref.read(authProvider).isCacheLoaded) {
      await Future.delayed(const Duration(milliseconds: 50));
    }
    
    if (!mounted) return;

    final authState = ref.read(authProvider);
    
    // If we have a cached customer, skip the video splash
    if (authState.customer != null) {
      _navigateToNext();
    } else {
      _initializeVideo();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage('assets/images/splash.png'), context);
  }

  void _initializeVideo() {
    _controller = VideoPlayerController.asset(
      'assets/videos/vegetables_appearing.mp4',
    )..initialize().then((_) {
        if (!mounted) return;
        setState(() {
          _isInitialized = true;
        });
        _controller.play();
        _controller.addListener(_videoListener);
      });
  }

  void _videoListener() {
    if (_controller.value.position >= _controller.value.duration) {
      _controller.removeListener(_videoListener);
      if (!mounted) return;
      setState(() {
        _isVideoFinished = true;
      });
      _navigateToNext();
    }
  }

  _navigateToNext() async {
    // Show splash.png for a short duration
    await Future.delayed(const Duration(milliseconds: 150));
    if (!mounted) return;

    // Check auth status
    final authState = ref.read(authProvider);
    
    // Wait for auth initialization if not yet finished
    if (!authState.isInitialized) {
      await Future.delayed(const Duration(milliseconds: 500));
      return _navigateToNext();
    }

    Widget nextWidget;
    final customer = authState.customer;

    if (customer == null) {
      nextWidget = const RegisterScreen();
    } else {
      // Determine progress
      if (customer.name == null || customer.name!.isEmpty) {
        nextWidget = PersonalDetailsScreen(mobileNumber: customer.mobileNumber);
      } else if (customer.businessName == null || customer.businessName!.isEmpty) {
        nextWidget = const BusinessDetailsScreen();
      } else if (!customer.isApproved) {
        nextWidget = const ApprovalPendingScreen();
      } else {
        nextWidget = const HomeScreen();
      }
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => nextWidget),
    );
  }

  @override
  void dispose() {
    if (_isInitialized) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Static Splash as base
          Image.asset(
            'assets/images/splash.png',
            fit: BoxFit.cover,
          ),
          // Video overlay
          if (!_isVideoFinished && _isInitialized)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _controller.value.size.width,
                height: _controller.value.size.height,
                child: VideoPlayer(_controller),
              ),
            ),
          // Loading indicator if video not ready and not skipping yet
          if (!_isInitialized && !_isVideoFinished && ref.read(authProvider).customer == null)
            const Center(child: CircularProgressIndicator(color: Color(0xFF158026))),
        ],
      ),
    );
  }
}
