import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_colors.dart';

class StylePulseSplashScreen extends StatefulWidget {
  const StylePulseSplashScreen({super.key});

  @override
  State<StylePulseSplashScreen> createState() => _StylePulseSplashScreenState();
}

class _StylePulseSplashScreenState extends State<StylePulseSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  )..forward();
  late final Animation<double> _scale = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutBack,
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) => Opacity(
            opacity: _fade.value,
            child: Transform.scale(scale: _scale.value, child: child),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryOrange],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(27),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: .22),
                      blurRadius: 28,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.checkroom_rounded,
                  color: Colors.white,
                  size: 42,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'STYLE PULSE',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.2,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                '나만의 스타일을 발견하는 시간',
                style: TextStyle(color: AppColors.mutedInk, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const OnboardingScreen({super.key, required this.onComplete});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _styles = ['캐주얼', '미니멀', '스트릿', '비즈니스'];
  final PageController _pages = PageController();
  int _page = 0;
  String _style = _styles.first;
  bool _saving = false;

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('style_pulse_style_preference', _style);
    await preferences.setBool('style_pulse_onboarding_complete', true);
    if (mounted) widget.onComplete();
  }

  void _next() {
    if (_page == 2) {
      _finish();
    } else {
      _pages.nextPage(
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _page == 2;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 18),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.blush,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.checkroom_rounded,
                          color: AppColors.primary,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'STYLE PULSE',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: _saving ? null : _finish,
                        child: const Text('건너뛰기'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: PageView(
                      controller: _pages,
                      onPageChanged: (page) => setState(() => _page = page),
                      children: [
                        _OnboardingPage(
                          eyebrow: 'YOUR DIGITAL CLOSET',
                          title: '내 옷을 한눈에,\n오늘의 스타일을 가볍게',
                          description: '가지고 있는 옷을 담아 나만의 스마트 옷장을 만들어 보세요.',
                          illustration: const _WardrobeIllustration(),
                        ),
                        _OnboardingPage(
                          eyebrow: 'WEATHER × AI STYLING',
                          title: '날씨와 일정에 맞는\n오늘의 코디를 발견해요',
                          description: '내 옷장 속 아이템으로 상황에 어울리는 조합을 추천해요.',
                          illustration: const _StylingIllustration(),
                        ),
                        _OnboardingPage(
                          eyebrow: 'VIRTUAL FITTING ROOM',
                          title: '입기 전에 먼저\n아바타로 확인해요',
                          description: '옷을 조합해 보고, 나에게 어울리는 스타일을 찾아보세요.',
                          illustration: const _FittingIllustration(),
                          footer: _StylePicker(
                            selected: _style,
                            onSelected: (value) =>
                                setState(() => _style = value),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: List.generate(
                      3,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.only(right: 6),
                        width: _page == index ? 22 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: _page == index
                              ? AppColors.primary
                              : AppColors.lightBorder,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _saving ? null : _next,
                      icon: Icon(
                        isLastPage
                            ? Icons.arrow_forward_rounded
                            : Icons.chevron_right_rounded,
                      ),
                      label: Text(
                        _saving
                            ? '준비 중…'
                            : isLastPage
                            ? '내 스타일로 시작하기'
                            : '계속하기',
                      ),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(54),
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String description;
  final Widget illustration;
  final Widget? footer;

  const _OnboardingPage({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.illustration,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final artHeight = (constraints.maxHeight * .48).clamp(190.0, 330.0);
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 8),
              SizedBox(height: artHeight, child: illustration),
              const SizedBox(height: 22),
              Text(
                eyebrow,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 11),
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontSize: 27,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                description,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: AppColors.mutedInk),
              ),
              if (footer != null) ...[const SizedBox(height: 17), footer!],
            ],
          ),
        );
      },
    );
  }
}

class _StylePicker extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelected;

  const _StylePicker({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _OnboardingScreenState._styles.map((style) {
        final isSelected = style == selected;
        return ChoiceChip(
          label: Text(style),
          selected: isSelected,
          onSelected: (_) => onSelected(style),
          selectedColor: AppColors.blush,
          side: BorderSide(
            color: isSelected ? AppColors.primary : AppColors.lightBorder,
          ),
          labelStyle: TextStyle(
            color: isSelected ? AppColors.primary : AppColors.ink,
            fontWeight: FontWeight.w700,
          ),
        );
      }).toList(),
    );
  }
}

class _WardrobeIllustration extends StatelessWidget {
  const _WardrobeIllustration();

  @override
  Widget build(BuildContext context) => _IllustrationFrame(
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          right: 34,
          top: 28,
          child: _Sparkle(color: AppColors.goldAccent, size: 30),
        ),
        Container(
          width: 190,
          height: 184,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.ink.withValues(alpha: .08),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const Text(
                    '내 옷장',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  Container(
                    width: 25,
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.blush,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Row(
                  children: const [
                    _GarmentTile(
                      color: Color(0xFF29282B),
                      icon: Icons.checkroom_rounded,
                    ),
                    SizedBox(width: 7),
                    _GarmentTile(
                      color: Color(0xFFD9DCE3),
                      icon: Icons.checkroom_rounded,
                    ),
                    SizedBox(width: 7),
                    _GarmentTile(
                      color: Color(0xFF718093),
                      icon: Icons.dry_cleaning_rounded,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 35,
          bottom: 27,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      ],
    ),
  );
}

class _StylingIllustration extends StatelessWidget {
  const _StylingIllustration();

  @override
  Widget build(BuildContext context) => _IllustrationFrame(
    child: Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 250,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.ink.withValues(alpha: .08),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  Icon(
                    Icons.cloud_outlined,
                    color: AppColors.primary,
                    size: 21,
                  ),
                  SizedBox(width: 7),
                  Text('오늘의 날씨', style: TextStyle(fontWeight: FontWeight.w700)),
                  Spacer(),
                  Text(
                    '18°',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(height: 1, color: AppColors.lightBorder),
              const SizedBox(height: 13),
              Row(
                children: const [
                  Icon(Icons.auto_awesome, color: AppColors.goldAccent),
                  SizedBox(width: 7),
                  Text(
                    '오늘의 AI 코디',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: const [
                  _MiniOutfit(color: Color(0xFFD9DCE3)),
                  SizedBox(width: 8),
                  _MiniOutfit(color: Color(0xFF34404C)),
                  SizedBox(width: 8),
                  _MiniOutfit(color: Color(0xFFFFE9E5)),
                ],
              ),
            ],
          ),
        ),
        const Positioned(
          right: 26,
          top: 28,
          child: _Sparkle(color: AppColors.primaryOrange, size: 27),
        ),
      ],
    ),
  );
}

class _FittingIllustration extends StatelessWidget {
  const _FittingIllustration();

  @override
  Widget build(BuildContext context) => _IllustrationFrame(
    child: Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 190,
          height: 205,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: AppColors.ink.withValues(alpha: .08),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: 30,
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF0D7C7),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                top: 67,
                child: Container(
                  width: 78,
                  height: 68,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
              ),
              Positioned(
                top: 128,
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 49,
                      decoration: BoxDecoration(
                        color: const Color(0xFF465262),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Container(
                      width: 24,
                      height: 49,
                      decoration: BoxDecoration(
                        color: const Color(0xFF465262),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 71,
                left: 33,
                child: Container(
                  width: 14,
                  height: 58,
                  decoration: BoxDecoration(
                    color: AppColors.blush,
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
              ),
              Positioned(
                top: 71,
                right: 33,
                child: Container(
                  width: 14,
                  height: 58,
                  decoration: BoxDecoration(
                    color: AppColors.blush,
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          right: 25,
          bottom: 29,
          child: Container(
            padding: const EdgeInsets.all(11),
            decoration: const BoxDecoration(
              color: AppColors.blush,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.touch_app_rounded,
              color: AppColors.primary,
              size: 21,
            ),
          ),
        ),
      ],
    ),
  );
}

class _IllustrationFrame extends StatelessWidget {
  final Widget child;

  const _IllustrationFrame({required this.child});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFFFFE8E2), Color(0xFFFFF7F1), Color(0xFFF4ECE5)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(28),
    ),
    child: child,
  );
}

class _GarmentTile extends StatelessWidget {
  final Color color;
  final IconData icon;

  const _GarmentTile({required this.color, required this.icon});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      decoration: BoxDecoration(
        color: AppColors.lightImageBackground,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Icon(icon, color: color, size: 49),
    ),
  );
}

class _MiniOutfit extends StatelessWidget {
  final Color color;

  const _MiniOutfit({required this.color});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      height: 57,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(13),
      ),
      child: const Icon(Icons.checkroom_rounded, color: Colors.white, size: 26),
    ),
  );
}

class _Sparkle extends StatelessWidget {
  final Color color;
  final double size;

  const _Sparkle({required this.color, required this.size});

  @override
  Widget build(BuildContext context) =>
      Icon(Icons.auto_awesome_rounded, color: color, size: size);
}
