import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:kakao_flutter_sdk/kakao_flutter_sdk.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'constants/app_colors.dart';
import 'constants/app_theme.dart';
import 'firebase_options.dart';
import 'models/cloth_item.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/closet_screen.dart';
import 'screens/recommend_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/onboarding_screen.dart';
import 'services/closet_service.dart';
import 'services/auth_service.dart';

final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _StartupGate());
}

Future<void> _initializeServices() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  KakaoSdk.init(
    nativeAppKey: 'b881d4cf44b318b10abb56ab639f234c',
    javaScriptAppKey: 'b27cbbdaa02e789fe460b63bfd7796ec',
  );
}

class _StartupGate extends StatefulWidget {
  const _StartupGate();

  @override
  State<_StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends State<_StartupGate> {
  late final Future<void> _startup = _initializeServices();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _startup,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return MaterialApp(
            home: Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    '앱을 시작하지 못했어요. 인터넷 연결을 확인하고 다시 시도해 주세요.\n${snapshot.error}',
                  ),
                ),
              ),
            ),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const MaterialApp(home: StylePulseSplashScreen());
        }
        return const MyApp();
      },
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, child) {
        return MaterialApp(
          title: 'Style Pulse',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: currentMode,
          // 🔒 웹 새로고침 시에도 로그인 세션 100% 영구 보존
          home: const _EntryGate(),
        );
      },
    );
  }
}

class _EntryDecision {
  final String? email;
  final bool onboardingComplete;

  const _EntryDecision(this.email, this.onboardingComplete);
}

class _EntryGate extends StatefulWidget {
  const _EntryGate();

  @override
  State<_EntryGate> createState() => _EntryGateState();
}

class _EntryGateState extends State<_EntryGate> {
  late Future<_EntryDecision> _decision;

  @override
  void initState() {
    super.initState();
    _decision = _loadEntryDecision();
  }

  Future<_EntryDecision> _loadEntryDecision() async {
    final email = await AuthService.getSavedLoggedInUserEmail();
    final preferences = await SharedPreferences.getInstance();
    return _EntryDecision(
      email,
      preferences.getBool('style_pulse_onboarding_complete_v2') ?? false,
    );
  }

  void _finishOnboarding() {
    setState(() => _decision = _loadEntryDecision());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_EntryDecision>(
      future: _decision,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const StylePulseSplashScreen();
        }
        if (snapshot.hasError) return const LoginScreen();

        final decision = snapshot.data!;
        if (!decision.onboardingComplete) {
          return OnboardingScreen(onComplete: _finishOnboarding);
        }
        final email = decision.email;
        if (email != null && email.isNotEmpty) {
          return MainNavigationScreen(userEmail: email);
        }
        return const LoginScreen();
      },
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  final String userEmail;

  const MainNavigationScreen({super.key, required this.userEmail});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  final ClosetService _closetService = ClosetService();
  late Stream<List<ClothItem>> _clothesStream;

  @override
  void initState() {
    super.initState();
    _clothesStream = _closetService.getClothesStream(widget.userEmail);
  }

  @override
  void didUpdateWidget(covariant MainNavigationScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userEmail != widget.userEmail) {
      _clothesStream = _closetService.getClothesStream(widget.userEmail);
    }
  }

  void _onTabChange(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ClothItem>>(
      stream: _clothesStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        final List<ClothItem> currentClothes = snapshot.data ?? [];

        final List<Widget> screens = [
          HomeScreen(onTabChange: _onTabChange, recentItems: currentClothes),
          ClosetScreen(userEmail: widget.userEmail),
          RecommendScreen(clothes: currentClothes),
          ProfileScreen(userEmail: widget.userEmail, clothes: currentClothes),
        ];

        return Scaffold(
          body: IndexedStack(index: _currentIndex, children: screens),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: _onTabChange,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home, color: AppColors.primary),
                label: '홈',
              ),
              NavigationDestination(
                icon: Icon(Icons.checkroom_outlined),
                selectedIcon: Icon(Icons.checkroom, color: AppColors.primary),
                label: '옷장',
              ),
              NavigationDestination(
                icon: Icon(Icons.auto_awesome_outlined),
                selectedIcon: Icon(
                  Icons.auto_awesome,
                  color: AppColors.primary,
                ),
                label: '추천',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person, color: AppColors.primary),

                label: '프로필',
              ),
            ],
          ),
        );
      },
    );
  }
}
