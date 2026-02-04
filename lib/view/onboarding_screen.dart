import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:playlist_maker/view/login_screen.dart';
import 'package:playlist_maker/view_model/onboarding_provider.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const List<_OnboardPageData> _pages = [
    _OnboardPageData(
      title: "Discover Global Charts",
      subtitle: "See Billboard highlights across every region with rich visuals.",
      detail: "Follow trending artists, save favorites, and never miss new hits.",
      icon: Icons.public,
      badge: "Worldwide",
      imageUrl:
      "https://images.unsplash.com/photo-1470229538611-16ba8c7ffbd7?auto=format&fit=crop&w=1400&q=80",
      gradient: [
        Color(0xFF0B1C27),
        Color(0xFF0C2E1F),
        Color(0xFF0A0D0E),
      ],
    ),
    _OnboardPageData(
      title: "Curate Smart Playlists",
      subtitle: "Pick a date and region to auto-build playlists that feel yours.",
      detail: "Blend mood, era, and locality to craft perfectly balanced sets.",
      icon: Icons.auto_awesome_motion,
      badge: "Smart Mix",
      imageUrl:
      "https://images.unsplash.com/photo-1511379938547-c1f69419868d?auto=format&fit=crop&w=1400&q=80",
      gradient: [
        Color(0xFF111026),
        Color(0xFF10243A),
        Color(0xFF0A0D0E),
      ],
    ),
    _OnboardPageData(
      title: "One-Tap to Spotify",
      subtitle: "Instantly ship your playlist to Spotify and start listening.",
      detail: "Sync securely, keep artwork pristine, and enjoy seamless updates.",
      icon: Icons.trending_up,
      badge: "Instant",
      imageUrl:
      "https://images.unsplash.com/photo-1464375117522-1311d6a5b81f?auto=format&fit=crop&w=1400&q=80",
      gradient: [
        Color(0xFF0F1A2C),
        Color(0xFF0F2335),
        Color(0xFF0A0D0E),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    context.read<OnboardingProvider>().loadPrefs();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OnboardingProvider>();
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;
    final isLastPage = provider.currentPage == _pages.length - 1;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF050A0E), Color(0xFF0B1621)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            // Soft floating shapes
            Positioned(
              top: -w * 0.3,
              right: -w * 0.1,
              child: ClipOval(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                  child: Container(
                    height: w * 0.8,
                    width: w * 0.8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.greenAccent.withOpacity(0.12),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -w * 0.25,
              left: -w * 0.05,
              child: ClipOval(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                  child: Container(
                    height: w * 0.9,
                    width: w * 0.9,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.blueAccent.withOpacity(0.10),
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: w * 0.06),
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    Expanded(
                      child: PageView.builder(
                        controller: provider.pageController,
                        onPageChanged: provider.onPageChanged,
                        physics: const BouncingScrollPhysics(),
                        itemCount: _pages.length,
                        itemBuilder: (context, index) {
                          final page = _pages[index];
                          return LayoutBuilder(
                            builder: (context, constraints) {
                              const double spacing = 12;
                              final minImageHeight = 220.0;
                              final imageHeight =
                              (constraints.maxHeight * 0.48).clamp(minImageHeight, constraints.maxHeight * 0.55);
                              final bool compact = constraints.maxHeight < 560;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    height: imageHeight,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(26),
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          Image.network(
                                            page.imageUrl,
                                            fit: BoxFit.cover,
                                            filterQuality: FilterQuality.medium,
                                            loadingBuilder: (context, child, progress) {
                                              if (progress == null) return child;
                                              return Container(
                                                color: Colors.white.withOpacity(0.04),
                                                alignment: Alignment.center,
                                                child: CircularProgressIndicator(
                                                  value: progress.expectedTotalBytes != null
                                                      ? progress.cumulativeBytesLoaded /
                                                      (progress.expectedTotalBytes ?? 1)
                                                      : null,
                                                  color: Colors.white70,
                                                  strokeWidth: 3,
                                                ),
                                              );
                                            },
                                            errorBuilder: (_, __, ___) => Container(
                                              color: const Color(0xFF0F1A2C),
                                              alignment: Alignment.center,
                                              child: Icon(
                                                Icons.image_not_supported_outlined,
                                                color: Colors.white30,
                                                size: w * 0.15,
                                              ),
                                            ),
                                          ),
                                          // Gradient overlay
                                          Container(
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  page.gradient.first.withOpacity(0.82),
                                                  page.gradient.last.withOpacity(0.72),
                                                ],
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                              ),
                                            ),
                                          ),
                                          Align(
                                            alignment: Alignment.topLeft,
                                            child: Padding(
                                              padding: EdgeInsets.all(w * 0.05),
                                              child: ClipRRect(
                                                borderRadius: BorderRadius.circular(20),
                                                child: BackdropFilter(
                                                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                                  child: Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                                    decoration: BoxDecoration(
                                                      color: Colors.white.withOpacity(0.12),
                                                      border: Border.all(color: Colors.white.withOpacity(0.16)),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        Icon(page.icon, size: 18, color: Colors.white),
                                                        const SizedBox(width: 6),
                                                        Text(
                                                          page.badge,
                                                          style: const TextStyle(
                                                            color: Colors.white,
                                                            fontWeight: FontWeight.w700,
                                                            letterSpacing: 0.2,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          Align(
                                            alignment: Alignment.bottomLeft,
                                            child: Padding(
                                              padding: EdgeInsets.all(w * 0.06),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    page.title,
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: (w * 0.074).clamp(20, 32),
                                                      fontWeight: FontWeight.w800,
                                                      letterSpacing: -0.5,
                                                    ),
                                                  ),
                                                  SizedBox(height: h * 0.009),
                                                  Text(
                                                    page.subtitle,
                                                    style: TextStyle(
                                                      color: Colors.white.withOpacity(0.86),
                                                      fontSize: (w * 0.046).clamp(14, 22),
                                                      height: 1.35,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: spacing),
                                  Expanded(
                                    child: SingleChildScrollView(
                                      physics: const BouncingScrollPhysics(),
                                      child: Container(
                                        padding: EdgeInsets.all(w * (compact ? 0.05 : 0.06)),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(24),
                                          gradient: LinearGradient(
                                            colors: [
                                              Colors.white.withOpacity(0.12),
                                              Colors.white.withOpacity(0.04),
                                            ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          border: Border.all(color: Colors.white.withOpacity(0.08)),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.35),
                                              blurRadius: 18,
                                              offset: const Offset(0, 10),
                                            ),
                                          ],
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Container(
                                                  height: w * (compact ? 0.105 : 0.12),
                                                  width: w * (compact ? 0.105 : 0.12),
                                                  decoration: BoxDecoration(
                                                    gradient: const LinearGradient(
                                                      colors: [Color(0xFF1DB954), Color(0xFF0E8F3F)],
                                                    ),
                                                    shape: BoxShape.circle,
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: Colors.greenAccent.withOpacity(0.35),
                                                        blurRadius: 16,
                                                        offset: const Offset(0, 8),
                                                      ),
                                                    ],
                                                  ),
                                                  child: Icon(
                                                    page.icon,
                                                    color: Colors.white,
                                                    size: w * (compact ? 0.058 : 0.065),
                                                  ),
                                                ),
                                                SizedBox(width: w * 0.04),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        page.badge,
                                                        style: TextStyle(
                                                          color: Colors.white,
                                                          fontSize: w * (compact ? 0.042 : 0.045),
                                                          fontWeight: FontWeight.w700,
                                                        ),
                                                        maxLines: 1,
                                                        overflow: TextOverflow.ellipsis,
                                                      ),
                                                      Text(
                                                        "Premium curation with smooth visuals",
                                                        style: TextStyle(
                                                          color: Colors.white.withOpacity(0.68),
                                                          fontSize: w * (compact ? 0.032 : 0.035),
                                                        ),
                                                        maxLines: 2,
                                                        overflow: TextOverflow.ellipsis,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                            SizedBox(height: h * 0.012),
                                            Text(
                                              page.detail,
                                              style: TextStyle(
                                                color: Colors.white.withOpacity(0.82),
                                                fontSize: w * (compact ? 0.042 : 0.045),
                                                height: 1.4,
                                              ),
                                              maxLines: compact ? 3 : 4,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            SizedBox(height: h * (compact ? 0.012 : 0.016)),
                                            Wrap(
                                              spacing: 10,
                                              runSpacing: 10,
                                              children: [
                                                "Billboard regions",
                                                "One-tap export",
                                                "Adaptive artwork",
                                              ].map((text) {
                                                return ClipRRect(
                                                  borderRadius: BorderRadius.circular(20),
                                                  child: BackdropFilter(
                                                    filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                                                    child: Container(
                                                      padding: EdgeInsets.symmetric(
                                                        horizontal: compact ? 12 : 14,
                                                        vertical: compact ? 8 : 10,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: Colors.white.withOpacity(0.07),
                                                        border: Border.all(color: Colors.white.withOpacity(0.16)),
                                                      ),
                                                      child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        children: [
                                                          const Icon(Icons.check_circle_outline, size: 18, color: Colors.white),
                                                          const SizedBox(width: 6),
                                                          ConstrainedBox(
                                                            constraints: BoxConstraints(
                                                              maxWidth: (constraints.maxWidth - 60) / 2,
                                                            ),
                                                            child: Text(
                                                              text,
                                                              style: TextStyle(
                                                                color: Colors.white,
                                                                fontWeight: FontWeight.w700,
                                                                letterSpacing: 0.2,
                                                                fontSize: w * (compact ? 0.035 : 0.038),
                                                              ),
                                                              maxLines: 1,
                                                              overflow: TextOverflow.ellipsis,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                      ),
                    ),
                    SizedBox(height: h * 0.02),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_pages.length, (index) {
                        final isActive = index == provider.currentPage;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 260),
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          height: 10,
                          width: isActive ? 28 : 10,
                          decoration: BoxDecoration(
                            color: isActive
                                ? const Color(0xFF1DB954)
                                : Colors.white.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: isActive
                                ? [
                              BoxShadow(
                                color: const Color(0xFF1DB954).withOpacity(0.35),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ]
                                : null,
                          ),
                        );
                      }),
                    ),
                    SizedBox(height: h * 0.02),
                    SizedBox(
                      width: double.infinity,
                      height: (h * 0.062).clamp(48.0, 56.0),
                      child: ElevatedButton(
                        onPressed: () => _handleCta(provider),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1DB954),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 6,
                          shadowColor: Colors.greenAccent.withOpacity(0.35),
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          transitionBuilder: (child, animation) =>
                              FadeTransition(opacity: animation, child: child),
                          child: Text(
                            isLastPage ? "Get Started" : "Next",
                            key: ValueKey<bool>(isLastPage),
                            style: TextStyle(
                              fontSize: w * 0.05,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleCta(OnboardingProvider provider) async {
    final isLastPage = provider.currentPage == _pages.length - 1;
    if (isLastPage) {
      await provider.finishOnboarding();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => LoginScreen()),
              (route) => false,
        );
      }
      return;
    }

    await provider.pageController.nextPage(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }
}

class _OnboardPageData {
  const _OnboardPageData({
    required this.title,
    required this.subtitle,
    required this.detail,
    required this.icon,
    required this.badge,
    required this.imageUrl,
    required this.gradient,
  });

  final String title;
  final String subtitle;
  final String detail;
  final IconData icon;
  final String badge;
  final String imageUrl;
  final List<Color> gradient;
}
