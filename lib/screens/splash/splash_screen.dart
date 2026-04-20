import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../constants/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {

  // Logo scale animation — pops out of screen
  late final AnimationController _scaleController;
  late final Animation<double> _scaleAnim;

  // Logo fade animation
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnim;

  // Text slide up animation
  late final AnimationController _textController;
  late final Animation<Offset> _textSlideAnim;
  late final Animation<double> _textFadeAnim;

  // Tagline fade
  late final AnimationController _taglineController;
  late final Animation<double> _taglineFadeAnim;

  @override
  void initState() {
    super.initState();

    // ── Scale: logo bounces out from center ──────────────────────────────────
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _scaleAnim = CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    );

    // ── Fade in logo ─────────────────────────────────────────────────────────
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );

    // ── Text slides up ───────────────────────────────────────────────────────
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _textSlideAnim = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _textController,
      curve: Curves.easeOutCubic,
    ));
    _textFadeAnim = CurvedAnimation(
      parent: _textController,
      curve: Curves.easeIn,
    );

    // ── Tagline fades in last ────────────────────────────────────────────────
    _taglineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _taglineFadeAnim = CurvedAnimation(
      parent: _taglineController,
      curve: Curves.easeIn,
    );

    // ── Start sequence ───────────────────────────────────────────────────────
    _startAnimationSequence();
  }

  Future<void> _startAnimationSequence() async {
    // 1. Fade + scale logo in
    _fadeController.forward();
    await Future.delayed(const Duration(milliseconds: 100));
    _scaleController.forward();

    // 2. Text slides up
    await Future.delayed(const Duration(milliseconds: 500));
    _textController.forward();

    // 3. Tagline appears
    await Future.delayed(const Duration(milliseconds: 400));
    _taglineController.forward();

    // 4. Navigate to home after 5 seconds total
    await Future.delayed(const Duration(milliseconds: 3000));
    if (mounted) {
      context.go('/home');
    }
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _fadeController.dispose();
    _textController.dispose();
    _taglineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        // Golden yellow gradient background
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFD54F), // Light gold
              Color(0xFFFFB300), // Deep gold
              Color(0xFFFF8F00), // Amber
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 2),

              // ── Logo ─────────────────────────────────────────────────────
              FadeTransition(
                opacity: _fadeAnim,
                child: ScaleTransition(
                  scale: _scaleAnim,
                  child: Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.ashokaMaroon.withOpacity(0.4),
                          blurRadius: 30,
                          spreadRadius: 5,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(32),
                      child: Image.asset(
                        'assets/images/ashoka_logo.png',
                        fit: BoxFit.contain,
                        // Fallback if image not found
                        errorBuilder: (_, __, ___) => const _AshokaLogoFallback(),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 36),

              // ── College Name ─────────────────────────────────────────────
              SlideTransition(
                position: _textSlideAnim,
                child: FadeTransition(
                  opacity: _textFadeAnim,
                  child: Column(
                    children: [
                      Text(
                        'ASHOKA',
                        style: TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ashokaMaroon,
                          letterSpacing: 6,
                          fontFamily: 'Nunito',
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "WOMEN'S ENGINEERING COLLEGE",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ashokaMaroon.withOpacity(0.85),
                          letterSpacing: 2.5,
                          fontFamily: 'Nunito',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            height: 1.5,
                            width: 40,
                            color: AppColors.ashokaMaroon.withOpacity(0.5),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              'AUTONOMOUS',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ashokaMaroon.withOpacity(0.75),
                                letterSpacing: 3,
                                fontFamily: 'Nunito',
                              ),
                            ),
                          ),
                          Container(
                            height: 1.5,
                            width: 40,
                            color: AppColors.ashokaMaroon.withOpacity(0.5),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // ── App tagline ──────────────────────────────────────────────
              FadeTransition(
                opacity: _taglineFadeAnim,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.ashokaMaroon.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppColors.ashokaMaroon.withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    '📰  Ashoka News — Stay Updated',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ashokaMaroon,
                      fontFamily: 'Nunito',
                    ),
                  ),
                ),
              ),

              const Spacer(flex: 2),

              // ── Loading dots ─────────────────────────────────────────────
              FadeTransition(
                opacity: _taglineFadeAnim,
                child: const _LoadingDots(),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Fallback logo when image asset not found ────────────────────────────────
class _AshokaLogoFallback extends StatelessWidget {
  const _AshokaLogoFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Outer star
            Icon(Icons.star_rounded, size: 100, color: AppColors.ashokaRed.withOpacity(0.3)),
            // Inner star rotated
            Transform.rotate(
              angle: 0.4,
              child: Icon(Icons.star_rounded, size: 80, color: AppColors.ashokaMaroon),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Animated loading dots ───────────────────────────────────────────────────
class _LoadingDots extends StatefulWidget {
  const _LoadingDots();

  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with TickerProviderStateMixin {
  late final List<AnimationController> _controllers;
  late final List<Animation<double>> _anims;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(3, (i) => AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    ));
    _anims = _controllers.map((c) =>
      CurvedAnimation(parent: c, curve: Curves.easeInOut)
    ).toList();

    // Stagger the dots
    for (var i = 0; i < 3; i++) {
      Future.delayed(Duration(milliseconds: i * 180), () {
        if (mounted) _controllers[i].repeat(reverse: true);
      });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: FadeTransition(
          opacity: _anims[i],
          child: ScaleTransition(
            scale: Tween(begin: 0.5, end: 1.0).animate(_anims[i]),
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: AppColors.ashokaMaroon,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      )),
    );
  }
}
