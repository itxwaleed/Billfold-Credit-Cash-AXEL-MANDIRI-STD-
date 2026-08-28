import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/storage_service.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../main.dart';

class SplashScreen extends StatefulWidget {
  final StorageService storageService;

  const SplashScreen({super.key, required this.storageService});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _unzipProgress;
  late Animation<double> _contentScale;
  late Animation<double> _contentOpacity;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    // Unzipping progress: 0.0 to 1.0
    _unzipProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.1, 0.75, curve: Curves.easeInOutCubic),
    );

    // Content reveal animation
    _contentScale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.4, 0.85, curve: Curves.easeOutBack),
    );

    _contentOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.3, 0.7, curve: Curves.easeIn),
    );

    _controller.addListener(() {
      if (_controller.value > 0.15 && _controller.value < 0.75) {
        HapticFeedback.selectionClick();
      }
    });

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        SoundService.playClickSound();
        _navigateToHome();
      }
    });

    // Start animation
    _controller.forward();
  }

  void _navigateToHome() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 800),
        pageBuilder: (context, animation, secondaryAnimation) => MainNavigationHub(
          storageService: widget.storageService,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.96, end: 1.0).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              ),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final flapColor = isDark ? const Color(0xFF161927) : const Color(0xFFFFFFFF);
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final titleColor = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final subtitleColor = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Scaffold(
      backgroundColor: bgColor,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final progress = _unzipProgress.value;
          final splitOffset = width * 0.55 * progress;

          return Stack(
            children: [
              // 1. REVEALED INSIDE CONTENT (Behind Zipper Flaps)
              Center(
                child: Opacity(
                  opacity: _contentOpacity.value,
                  child: Transform.scale(
                    scale: _contentScale.value,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Brand Logo Image Asset
                        Container(
                          width: 105,
                          height: 105,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(isDark ? 0.4 : 0.25),
                                blurRadius: 28,
                                spreadRadius: 4,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: Image.asset(
                              'assets/roundedicon.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Title
                        Text(
                          'Billfold Credit Cash',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: titleColor,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Subtitle
                        Text(
                          'Smart & Secure Personal Finance',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: subtitleColor,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Offline Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.income.withOpacity(isDark ? 0.18 : 0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.income, width: 1.2),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(Icons.offline_pin, size: 14, color: AppColors.income),
                              SizedBox(width: 6),
                              Text(
                                '100% OFFLINE & PRIVATE',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.income,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // 2. LEFT WALLET FLAP (Slides Left)
              Positioned(
                left: -splitOffset,
                top: 0,
                bottom: 0,
                width: width * 0.5,
                child: CustomPaint(
                  painter: ZipperFlapPainter(isLeft: true),
                  child: Container(
                    decoration: BoxDecoration(
                      color: flapColor,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.35 : 0.08),
                          blurRadius: 12,
                          offset: const Offset(4, 0),
                        ),
                      ],
                      border: Border(
                        right: BorderSide(
                          color: borderColor,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // 3. RIGHT WALLET FLAP (Slides Right)
              Positioned(
                right: -splitOffset,
                top: 0,
                bottom: 0,
                width: width * 0.5,
                child: CustomPaint(
                  painter: ZipperFlapPainter(isLeft: false),
                  child: Container(
                    decoration: BoxDecoration(
                      color: flapColor,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.35 : 0.08),
                          blurRadius: 12,
                          offset: const Offset(-4, 0),
                        ),
                      ],
                      border: Border(
                        left: BorderSide(
                          color: borderColor,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // 4. METALLIC ZIPPER SLIDER HANDLE (Pulls down center line)
              if (progress < 0.95)
                Positioned(
                  top: height * progress,
                  left: (width * 0.5) - 20,
                  child: Container(
                    width: 40,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFD700), Color(0xFFFFA500), Color(0xFFB8860B)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                      border: Border.all(color: Colors.amber.shade200, width: 1.5),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 14,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.black45,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 12,
                          height: 18,
                          decoration: BoxDecoration(
                            color: Colors.amber.shade800,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.amber.shade100, width: 1),
                          ),
                          child: const Icon(Icons.unfold_more, size: 12, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

// Custom Painter for Metallic Zipper Teeth on Flap Edges
class ZipperFlapPainter extends CustomPainter {
  final bool isLeft;

  ZipperFlapPainter({required this.isLeft});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFD700)
      ..style = PaintingStyle.fill;

    const toothHeight = 12.0;
    const toothWidth = 8.0;
    const spacing = 18.0;

    final x = isLeft ? size.width - toothWidth : 0.0;

    for (double y = 0; y < size.height; y += spacing) {
      final rect = RRect.fromLTRBR(
        x,
        y,
        x + toothWidth,
        y + toothHeight,
        const Radius.circular(2),
      );
      canvas.drawRRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
