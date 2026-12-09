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

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motion = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: Center(
        child: FadeTransition(
          opacity: CurvedAnimation(parent: _controller, curve: Curves.easeOut),
          child: ScaleTransition(
            scale: motion,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 116,
                  height: 94,
                  decoration: BoxDecoration(
                    color: AppColors.lightSurface,
                    border: Border.all(color: AppColors.lightBorder),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: .22),
                        blurRadius: 28,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'assets/logo/app_logo.png',
                    width: 110,
                    height: 88,
                    fit: BoxFit.contain,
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
  static const _titles = [
    '내 옷을 한눈에,\n오늘의 스타일을 가볍게',
    '날씨와 일정에 맞는\n오늘의 코디를 발견해요',
    '입기 전에 먼저\n아바타로 확인해요',
  ];
  static const _descriptions = [
    '가지고 있는 옷을 담아 나만의 스마트 옷장을 만들어 보세요.',
    '내 옷장 속 아이템으로 상황에 어울리는 조합을 추천해요.',
    '옷을 조합해 보고, 나에게 어울리는 스타일을 찾아보세요.',
  ];
  static const _eyebrows = [
    'YOUR DIGITAL CLOSET',
    'WEATHER × AI STYLING',
    'VIRTUAL FITTING ROOM',
  ];

  final PageController _pages = PageController();
  int _page = 0;
  String _style = _styles.first;
  bool _saving = false;

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString('style_pulse_style_preference', _style);
      await preferences.setBool('style_pulse_onboarding_complete_v2', true);
      if (mounted) widget.onComplete();
    } catch (_) {
      if (mounted) setState(() => _saving = false);
    }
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

  Widget _pageContent(int index, double availableHeight) {
    final artHeight = (availableHeight * .45).clamp(180.0, 300.0).toDouble();
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 8),
          SizedBox(height: artHeight, child: _illustration(index)),
          const SizedBox(height: 22),
          Text(
            _eyebrows[index],
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 11),
          Text(
            _titles[index],
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontSize: 27,
              height: 1.2,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _descriptions[index],
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.mutedInk),
          ),
          if (index == 2) ...[
            const SizedBox(height: 17),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _styles.map((style) {
                final selected = style == _style;
                return ChoiceChip(
                  label: Text(style),
                  selected: selected,
                  onSelected: (_) => setState(() => _style = style),
                  selectedColor: AppColors.blush,
                  side: BorderSide(
                    color: selected ? AppColors.primary : AppColors.lightBorder,
                  ),
                  labelStyle: TextStyle(
                    color: selected ? AppColors.primary : AppColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _illustration(int index) {
    Widget artwork;
    if (index == 0) {
      artwork = Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            right: 35,
            top: 24,
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: AppColors.goldAccent,
              size: 29,
            ),
          ),
          Container(
            width: 190,
            height: 180,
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
                const Row(
                  children: [
                    Text('내 옷장', style: TextStyle(fontWeight: FontWeight.w800)),
                    Spacer(),
                    Icon(Icons.favorite, color: AppColors.primary, size: 17),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Row(
                    children: [
                      for (final (color, label) in const [
                        (Color(0xFF29282B), '상의'),
                        (Color(0xFFD9DCE3), '하의'),
                        (Color(0xFF718093), '아우터'),
                      ]) ...[
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.lightImageBackground,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.checkroom_rounded,
                                  color: color,
                                  size: 31,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  label,
                                  style: const TextStyle(
                                    color: AppColors.mutedInk,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (label != '아우터') const SizedBox(width: 7),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    } else if (index == 1) {
      artwork = Stack(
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
                const Row(
                  children: [
                    Icon(
                      Icons.cloud_outlined,
                      color: AppColors.primary,
                      size: 21,
                    ),
                    SizedBox(width: 7),
                    Text(
                      '오늘의 날씨',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Spacer(),
                    Text(
                      '18°',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(height: 1, color: AppColors.lightBorder),
                const SizedBox(height: 13),
                const Row(
                  children: [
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
                  children: [
                    for (final (color, icon, label) in const [
                      (Color(0xFFD9DCE3), Icons.checkroom_rounded, '상의'),
                      (Color(0xFF34404C), Icons.straighten_rounded, '하의'),
                      (AppColors.blush, Icons.directions_walk_rounded, '신발'),
                    ]) ...[
                      Expanded(
                        child: Container(
                          height: 66,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(icon, color: AppColors.mutedInk, size: 25),
                              const SizedBox(height: 3),
                              Text(
                                label,
                                style: const TextStyle(
                                  color: AppColors.mutedInk,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (label != '신발') const SizedBox(width: 8),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    } else {
      artwork = Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 190,
            height: 225,
            decoration: BoxDecoration(
              color: const Color(0xFFFFFCFA),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: AppColors.lightBorder.withValues(alpha: .65),
              ),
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
                  top: 207,
                  child: Container(
                    width: 70,
                    height: 9,
                    decoration: BoxDecoration(
                      color: AppColors.ink.withValues(alpha: .07),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                Positioned(
                  top: 52,
                  left: 60,
                  child: Transform.rotate(
                    angle: -.025,
                    child: Container(
                      width: 14,
                      height: 72,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6C3AD),
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 52,
                  right: 60,
                  child: Transform.rotate(
                    angle: .025,
                    child: Container(
                      width: 14,
                      height: 72,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6C3AD),
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 37,
                  child: Container(
                    width: 13,
                    height: 18,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6C3AD),
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                ),
                Positioned(top: 117, left: 60, child: _mannequinHand()),
                Positioned(top: 117, right: 60, child: _mannequinHand()),
                Positioned(
                  top: 113,
                  left: 70,
                  child: Container(
                    width: 22,
                    height: 86,
                    decoration: BoxDecoration(
                      color: const Color(0xFF465262),
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(10),
                      ),
                      border: Border(
                        right: BorderSide(
                          color: Colors.white.withValues(alpha: .35),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 113,
                  right: 70,
                  child: Container(
                    width: 22,
                    height: 86,
                    decoration: BoxDecoration(
                      color: const Color(0xFF465262),
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(10),
                      ),
                      border: Border(
                        left: BorderSide(
                          color: Colors.white.withValues(alpha: .35),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 103,
                  child: Container(
                    width: 48,
                    height: 14,
                    decoration: BoxDecoration(
                      color: const Color(0xFF394555),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                Positioned(
                  top: 50,
                  left: 60,
                  child: Transform.rotate(
                    angle: -.04,
                    child: _mannequinSleeve(),
                  ),
                ),
                Positioned(
                  top: 50,
                  right: 60,
                  child: Transform.rotate(
                    angle: .04,
                    child: _mannequinSleeve(),
                  ),
                ),
                Positioned(
                  top: 49,
                  child: Container(
                    width: 52,
                    height: 58,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCF746B),
                      borderRadius: BorderRadius.circular(20).copyWith(
                        bottomLeft: const Radius.circular(9),
                        bottomRight: const Radius.circular(9),
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1F292321),
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 50,
                  child: Container(
                    width: 20,
                    height: 11,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFFCFA),
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(13),
                      ),
                    ),
                  ),
                ),
                for (var i = 0; i < 3; i++)
                  Positioned(
                    top: 68 + i * 10,
                    child: Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFE9E5),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                Positioned(top: 197, left: 64, child: _mannequinShoe()),
                Positioned(top: 197, right: 64, child: _mannequinShoe()),
                Positioned(
                  top: 11,
                  child: Container(
                    width: 27,
                    height: 29,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE6C3AD),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFE8E2), Color(0xFFFFF7F1), Color(0xFFF4ECE5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: FittedBox(fit: BoxFit.scaleDown, child: artwork),
    );
  }

  Widget _mannequinHand() => Container(
    width: 13,
    height: 15,
    decoration: BoxDecoration(
      color: const Color(0xFFE6C3AD),
      borderRadius: BorderRadius.circular(5),
    ),
  );

  Widget _mannequinSleeve() => Container(
    width: 22,
    height: 56,
    decoration: BoxDecoration(
      color: const Color(0xFFCF746B),
      borderRadius: BorderRadius.circular(13),
    ),
  );

  Widget _mannequinShoe() => Container(
    width: 27,
    height: 11,
    decoration: BoxDecoration(
      color: const Color(0xFFE9E4DF),
      borderRadius: const BorderRadius.horizontal(
        left: Radius.circular(10),
        right: Radius.circular(7),
      ),
      border: Border.all(color: AppColors.lightBorder),
    ),
  );

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                        child: Image.asset(
                          'assets/logo/app_logo.png',
                          fit: BoxFit.contain,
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
                    child: LayoutBuilder(
                      builder: (context, constraints) => PageView.builder(
                        controller: _pages,
                        itemCount: 3,
                        onPageChanged: (page) => setState(() => _page = page),
                        itemBuilder: (context, index) =>
                            _pageContent(index, constraints.maxHeight),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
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
                        _page == 2
                            ? Icons.arrow_forward_rounded
                            : Icons.chevron_right_rounded,
                      ),
                      label: Text(
                        _saving
                            ? '준비 중…'
                            : _page == 2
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
