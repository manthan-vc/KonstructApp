// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/image_constant.dart';
import 'package:konstruct/src/splashScreen/controller/splash_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final Animation<double> _brandFadeAnimation;
  late final Animation<Offset> _brandSlideAnimation;
  late final Animation<double> _ruleScaleAnimation;
  late final Animation<double> _footerFadeAnimation;

  static const AssetImage _splashGifAsset =
      AssetImage('assets/image/splash_logo.gif');

  // Classic Industrial Studio Palette (harmonized with splash_logo.gif backdrop)
  static const Color _studioCenter = Color(0xFFF5F6F7);
  static const Color _studioMid = Color(0xFFECEDEF);
  static const Color _studioEdge = Color(0xFFE4E6E8);
  static const Color _gunmetalText = Color(0xFF1B2430);
  static const Color _steelMuted = Color(0xFF64707D);
  static const Color _steelSubtle = Color(0xFF818C99);
  static const Color _cobaltAccent = Color(0xFF2858D6);
  static const Color _cyanAccent = Color(0xFF1BB7D4);

  @override
  void initState() {
    super.initState();

    // Preserve existing splash controller & navigation logic untouched
    Get.put(SplashController());

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );

    _ruleScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.12, 0.65, curve: Curves.easeOutCubic),
      ),
    );

    _brandFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.20, 0.80, curve: Curves.easeOut),
      ),
    );

    _brandSlideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.18),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.20, 0.80, curve: Curves.easeOutCubic),
      ),
    );

    _footerFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.40, 1.0, curve: Curves.easeOut),
      ),
    );

    _entranceController.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Pre-warm GIF asset into image cache for instant, stutter-free playback
    precacheImage(_splashGifAsset, context);
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final double stageWidth = size.width.clamp(280.0, 460.0);
    final double stageHeight =
        (stageWidth * 0.54).clamp(160.0, size.height * 0.34);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: _studioEdge,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: _studioEdge,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // ─── 1. Static Cached Industrial Studio Canvas & Drafting Grid ───
            RepaintBoundary(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment(0.0, -0.08),
                        radius: 0.95,
                        colors: [
                          _studioCenter,
                          _studioMid,
                          _studioEdge,
                        ],
                        stops: [0.0, 0.55, 1.0],
                      ),
                    ),
                  ),
                  IgnorePointer(
                    child: CustomPaint(
                      painter: _IndustrialDraftingGridPainter(),
                    ),
                  ),
                ],
              ),
            ),

            // ─── 2. Top Structural Brand Accent Strip ─────────────────────────
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SizedBox(
                height: 3.0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        _cobaltAccent,
                        _cyanAccent,
                        _cobaltAccent,
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ─── 3. Main Optical-Centered Brand Composition ───────────────────
            SafeArea(
              child: Column(
                children: [
                  const Spacer(flex: 5),

                  // Enlarged Animated GIF Logo (isolated GPU layer, zero saveLayer jank)
                  RepaintBoundary(
                    child: SizedBox(
                      width: stageWidth,
                      height: stageHeight,
                      child: _buildSeamlessLogoGif(stageWidth),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Precision Industrial Accent Rule
                  ScaleTransition(
                    scale: _ruleScaleAnimation,
                    child: Container(
                      width: 34,
                      height: 2.2,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        gradient: const LinearGradient(
                          colors: [_cyanAccent, _cobaltAccent],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Classic Industrial Typography Lockup
                  FadeTransition(
                    opacity: _brandFadeAnimation,
                    child: SlideTransition(
                      position: _brandSlideAnimation,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'KONSTRUCT WORLD',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 4.2,
                                color: _gunmetalText,
                              ),
                            ),
                            SizedBox(height: 7),
                            Text(
                              'CONSTRUCTION  ·  SITE OPERATIONS',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 2.5,
                                color: _steelMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const Spacer(flex: 6),

                  // Quiet Minimalist Architectural Footer
                  FadeTransition(
                    opacity: _footerFadeAnimation,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 18,
                            height: 1,
                            color: _steelSubtle.withValues(alpha: 0.35),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'PRECISION  ·  SAFETY  ·  QUALITY',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 8.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 2.2,
                              color: _steelSubtle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            width: 18,
                            height: 1,
                            color: _steelSubtle.withValues(alpha: 0.35),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Renders the enlarged animated Konstruct GIF with lightweight GPU
  /// edge-blending overlays (avoiding nested ShaderMask saveLayers)
  /// so playback remains silky-smooth across all Android/iOS devices.
  Widget _buildSeamlessLogoGif(double stageWidth) {
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        alignment: Alignment.center,
        children: [
          Transform.scale(
            scale: 1.24,
            alignment: Alignment.center,
            child: Image(
              image: _splashGifAsset,
              width: stageWidth,
              fit: BoxFit.contain,
              gaplessPlayback: true,
              filterQuality: FilterQuality.medium,
              errorBuilder: (_, __, ___) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Image.asset(
                  ImageConstant.appLogo,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),

          // Top & bottom seamless studio edge feather (zero saveLayer overhead)
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    _studioMid,
                    Color(0x00ECEDEF),
                    Color(0x00ECEDEF),
                    _studioMid,
                  ],
                  stops: [0.0, 0.14, 0.86, 1.0],
                ),
              ),
            ),
          ),

          // Left & right seamless studio edge feather (zero saveLayer overhead)
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    _studioMid,
                    Color(0x00ECEDEF),
                    Color(0x00ECEDEF),
                    _studioMid,
                  ],
                  stops: [0.0, 0.08, 0.92, 1.0],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Paints a whisper-subtle architectural drafting grid on the periphery,
/// fading cleanly to transparent in the center so the logo remains pure.
class _IndustrialDraftingGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const double step = 36.0;
    final center = Offset(size.width / 2, size.height * 0.45);
    final maxDist = size.height * 0.65;

    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75;

    // Subtle drafting grid masked via radial shader so center stays clean
    linePaint.shader = RadialGradient(
      center: Alignment.center,
      radius: 0.85,
      colors: [
        Colors.transparent,
        const Color(0xFF1B2430).withValues(alpha: 0.012),
        const Color(0xFF1B2430).withValues(alpha: 0.038),
      ],
      stops: const [0.0, 0.42, 1.0],
    ).createShader(Rect.fromCircle(center: center, radius: maxDist));

    // Vertical drafting hairlines
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }

    // Horizontal drafting hairlines
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    // Subtle classic architectural corner registration L-brackets
    final bracketPaint = Paint()
      ..color = const Color(0xFF1B2430).withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    const double pad = 22.0;
    const double topPad = 54.0;
    const double bottomPad = 40.0;
    const double len = 10.0;

    // Top-left bracket
    canvas.drawLine(
        Offset(pad, topPad), Offset(pad + len, topPad), bracketPaint);
    canvas.drawLine(
        Offset(pad, topPad), Offset(pad, topPad + len), bracketPaint);

    // Top-right bracket
    canvas.drawLine(
      Offset(size.width - pad, topPad),
      Offset(size.width - pad - len, topPad),
      bracketPaint,
    );
    canvas.drawLine(
      Offset(size.width - pad, topPad),
      Offset(size.width - pad, topPad + len),
      bracketPaint,
    );

    // Bottom-left bracket
    canvas.drawLine(
      Offset(pad, size.height - bottomPad),
      Offset(pad + len, size.height - bottomPad),
      bracketPaint,
    );
    canvas.drawLine(
      Offset(pad, size.height - bottomPad),
      Offset(pad, size.height - bottomPad - len),
      bracketPaint,
    );

    // Bottom-right bracket
    canvas.drawLine(
      Offset(size.width - pad, size.height - bottomPad),
      Offset(size.width - pad - len, size.height - bottomPad),
      bracketPaint,
    );
    canvas.drawLine(
      Offset(size.width - pad, size.height - bottomPad),
      Offset(size.width - pad, size.height - bottomPad - len),
      bracketPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
