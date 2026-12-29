// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/constant/image_constant.dart';
import 'package:konstruct/src/login/controller/login_controller.dart';
import '../../../widget/custom_text_t.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late final LoginController _loginController;
  late final AnimationController _entranceController;
  late final Animation<double> _headerFade;
  late final Animation<Offset> _headerSlide;
  late final Animation<double> _formFade;
  late final Animation<Offset> _formSlide;

  final FocusNode _usernameFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();
  bool _isUsernameFocused = false;
  bool _isPasswordFocused = false;
  bool _isButtonPressed = false;

  // Classic Industrial Palette (cohesive with SplashScreen)
  static const Color _canvasTop = Color(0xFFF6F7F9);
  static const Color _canvasMid = Color(0xFFF0F2F5);
  static const Color _canvasBottom = Color(0xFFE8ECF1);
  static const Color _surfaceCard = Color(0xFFFFFFFF);
  static const Color _gunmetalDark = Color(0xFF151E2B);
  static const Color _steelLabel = Color(0xFF334155);
  static const Color _steelMuted = Color(0xFF64748B);
  static const Color _steelSubtle = Color(0xFF818C99);
  static const Color _borderIdle = Color(0xFFD6DDE6);
  static const Color _cobaltDeep = Color(0xFF2548D8);
  static const Color _cyanAccent = Color(0xFF1BB7D4);

  @override
  void initState() {
    super.initState();

    // Preserve existing GetX LoginController untouched
    _loginController = Get.put(LoginController());

    _usernameFocusNode.addListener(() {
      if (mounted) {
        setState(() => _isUsernameFocused = _usernameFocusNode.hasFocus);
      }
    });

    _passwordFocusNode.addListener(() {
      if (mounted) {
        setState(() => _isPasswordFocused = _passwordFocusNode.hasFocus);
      }
    });

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _headerFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
      ),
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0.0, 0.14),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOutCubic),
      ),
    );

    _formFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.18, 0.85, curve: Curves.easeOut),
      ),
    );
    _formSlide = Tween<Offset>(
      begin: const Offset(0.0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.18, 0.90, curve: Curves.easeOutCubic),
      ),
    );

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _usernameFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _handleLoginTap() {
    HapticFeedback.lightImpact();
    FocusScope.of(context).unfocus();
    _loginController.postLogin();
  }

  @override
  Widget build(BuildContext context) {
    final isKeyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: _canvasBottom,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: _canvasTop,
        resizeToAvoidBottomInset: true,
        body: GestureDetector(
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // ─── 1. Industrial Architectural Canvas & Drafting Grid ─────────
              RepaintBoundary(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            _canvasTop,
                            _canvasMid,
                            _canvasBottom,
                          ],
                          stops: [0.0, 0.55, 1.0],
                        ),
                      ),
                    ),
                    IgnorePointer(
                      child: CustomPaint(
                        painter: _LoginDraftingGridPainter(),
                      ),
                    ),
                  ],
                ),
              ),

              // ─── 2. Top Structural Brand Accent Bar ─────────────────────────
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
                          _cobaltDeep,
                          _cyanAccent,
                          _cobaltDeep,
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // ─── 3. Interactive Foreground Login Content ────────────────────
              SafeArea(
                child: CustomScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  physics: const ClampingScrollPhysics(),
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 20,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Stable top flexible spacer (never removed from tree!)
                            Spacer(flex: isKeyboardOpen ? 1 : 2),

                            // Brand Logo & Heading
                            FadeTransition(
                              opacity: _headerFade,
                              child: SlideTransition(
                                position: _headerSlide,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Flush-left cropped Konstruct logo
                                    ClipRect(
                                      child: Align(
                                        alignment: const Alignment(0.04, 0.0),
                                        widthFactor: 0.44,
                                        heightFactor: 0.16,
                                        child: Image.asset(
                                          ImageConstant.appLogo,
                                          width: isKeyboardOpen ? 250 : 320,
                                          height: isKeyboardOpen ? 250 : 320,
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                    ),

                                    SizedBox(height: isKeyboardOpen ? 18 : 32),

                                    // Headline
                                    TText(
                                      "Let's get Started",
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontWeight: FontWeight.w800,
                                        fontSize: isKeyboardOpen ? 24 : 28,
                                        letterSpacing: -0.6,
                                        color: _gunmetalDark,
                                        height: 1.15,
                                      ),
                                    ),

                                    const SizedBox(height: 6),

                                    // Subtitle
                                    const TText(
                                      "Sign in to continue",
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w500,
                                        color: _steelMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            SizedBox(height: isKeyboardOpen ? 18 : 28),

                            // ─── Tactile Elevated Industrial Login Form ───────
                            FadeTransition(
                              key: const ValueKey('login_form_card'),
                              opacity: _formFade,
                              child: SlideTransition(
                                position: _formSlide,
                                child: Container(
                                  padding:
                                      const EdgeInsets.fromLTRB(18, 22, 18, 20),
                                  decoration: BoxDecoration(
                                    color: _surfaceCard,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color:
                                          _borderIdle.withValues(alpha: 0.55),
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: _gunmetalDark.withValues(
                                            alpha: 0.065),
                                        blurRadius: 28,
                                        offset: const Offset(0, 12),
                                      ),
                                      BoxShadow(
                                        color: _gunmetalDark.withValues(
                                            alpha: 0.025),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Username Field
                                      _buildIndustrialField(
                                        fieldKey:
                                            const ValueKey('username_field'),
                                        label: 'Username',
                                        hint: 'Enter your username',
                                        controller:
                                            _loginController.userNameController,
                                        focusNode: _usernameFocusNode,
                                        isFocused: _isUsernameFocused,
                                        prefixIcon:
                                            Icons.person_outline_rounded,
                                        textInputAction: TextInputAction.next,
                                        onSubmitted: (_) =>
                                            _passwordFocusNode.requestFocus(),
                                      ),

                                      const SizedBox(height: 16),

                                      // Password Field
                                      Obx(
                                        () => _buildIndustrialField(
                                          fieldKey:
                                              const ValueKey('password_field'),
                                          label: 'Password',
                                          hint: 'Enter your password',
                                          controller: _loginController
                                              .passwordController,
                                          focusNode: _passwordFocusNode,
                                          isFocused: _isPasswordFocused,
                                          isObscured: !_loginController
                                              .isPasswordVisible.value,
                                          prefixIcon:
                                              Icons.lock_outline_rounded,
                                          textInputAction: TextInputAction.done,
                                          onSubmitted: (_) => _handleLoginTap(),
                                          suffixIcon: IconButton(
                                            splashRadius: 20,
                                            icon: AnimatedSwitcher(
                                              duration: const Duration(
                                                  milliseconds: 180),
                                              transitionBuilder:
                                                  (child, anim) =>
                                                      FadeTransition(
                                                opacity: anim,
                                                child: ScaleTransition(
                                                  scale: anim,
                                                  child: child,
                                                ),
                                              ),
                                              child: Icon(
                                                _loginController
                                                        .isPasswordVisible.value
                                                    ? Icons.visibility_rounded
                                                    : Icons
                                                        .visibility_off_rounded,
                                                key: ValueKey(_loginController
                                                    .isPasswordVisible.value),
                                                size: 20,
                                                color: _isPasswordFocused
                                                    ? ColorConstant.primary
                                                    : _steelMuted,
                                              ),
                                            ),
                                            onPressed: () {
                                              HapticFeedback.selectionClick();
                                              _loginController
                                                  .togglePasswordVisibility();
                                            },
                                          ),
                                        ),
                                      ),

                                      const SizedBox(height: 24),

                                      // Tactile Industrial Primary Login Button
                                      _buildPrimaryLoginButton(),

                                      const SizedBox(height: 14),

                                      // Subtle Enterprise Field Security Caption
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.verified_user_outlined,
                                            size: 13,
                                            color: _steelMuted.withValues(
                                                alpha: 0.75),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Secure Field Operations Access',
                                            style: TextStyle(
                                              fontFamily: 'Inter',
                                              fontSize: 11,
                                              fontWeight: FontWeight.w500,
                                              color: _steelMuted.withValues(
                                                  alpha: 0.8),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            const Spacer(flex: 3),

                            Padding(
                              padding:
                                  const EdgeInsets.only(top: 16, bottom: 8),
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
                                    'KONSTRUCT WORLD  ·  SITE OPERATIONS',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 2.0,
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
      ),
    );
  }

  /// Bespoke tactile input field with animated focus border, halo, and icon tint
  Widget _buildIndustrialField({
    required Key fieldKey,
    required String label,
    required String hint,
    required TextEditingController controller,
    required FocusNode focusNode,
    required bool isFocused,
    required IconData prefixIcon,
    required TextInputAction textInputAction,
    bool isObscured = false,
    Widget? suffixIcon,
    ValueChanged<String>? onSubmitted,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 7),
          child: TText(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
              color: isFocused ? ColorConstant.primary : _steelLabel,
            ),
          ),
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: isFocused ? Colors.white : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: isFocused ? ColorConstant.primary : _borderIdle,
              width: isFocused ? 1.6 : 1.1,
            ),
            boxShadow: isFocused
                ? [
                    BoxShadow(
                      color: ColorConstant.primary.withValues(alpha: 0.14),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: _gunmetalDark.withValues(alpha: 0.025),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
          ),
          child: TextFormField(
            key: fieldKey,
            controller: controller,
            focusNode: focusNode,
            obscureText: isObscured,
            textInputAction: textInputAction,
            onFieldSubmitted: onSubmitted,
            cursorColor: ColorConstant.primary,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
              color: _gunmetalDark,
            ),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 15,
              ),
              hintText: hint,
              hintStyle: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13.5,
                fontWeight: FontWeight.w400,
                color: _steelMuted.withValues(alpha: 0.65),
              ),
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 12, right: 10),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isFocused
                        ? ColorConstant.primary.withValues(alpha: 0.10)
                        : _gunmetalDark.withValues(alpha: 0.045),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    prefixIcon,
                    size: 18,
                    color: isFocused ? ColorConstant.primary : _steelMuted,
                  ),
                ),
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 50,
                minHeight: 44,
              ),
              suffixIcon: suffixIcon,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  /// Interactive, tactile industrial CTA button with physical press micro-scale
  Widget _buildPrimaryLoginButton() {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isButtonPressed = true),
      onTapUp: (_) {
        setState(() => _isButtonPressed = false);
        _handleLoginTap();
      },
      onTapCancel: () => setState(() => _isButtonPressed = false),
      child: AnimatedScale(
        scale: _isButtonPressed ? 0.975 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: double.infinity,
          height: 54,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                _cobaltDeep,
                ColorConstant.primary,
                Color(0xFF2F6BFF),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: ColorConstant.primary
                    .withValues(alpha: _isButtonPressed ? 0.18 : 0.34),
                blurRadius: _isButtonPressed ? 8 : 18,
                offset: Offset(0, _isButtonPressed ? 3 : 8),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Subtle top specular highlight edge for tactile depth
              Positioned(
                top: 0,
                left: 14,
                right: 14,
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.0),
                        Colors.white.withValues(alpha: 0.32),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const TText(
                    'Login',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      size: 15,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Subtle architectural drafting grid texture across the canvas
class _LoginDraftingGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const double step = 36.0;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75
      ..color = const Color(0xFF151E2B).withValues(alpha: 0.028);

    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
