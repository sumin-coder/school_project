import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_colors.dart';
import '../models/cloth_item.dart';
import '../models/outfit_recommendation.dart';
import '../services/weather_service.dart';
import '../services/ai_recommendation_service.dart';
import '../widgets/home/weather_banner_card.dart';
import '../widgets/home/home_ai_curation_card.dart';
import '../widgets/home/recent_clothes_section.dart';

class HomeScreen extends StatefulWidget {
  final Function(int index)? onTabChange;
  final List<ClothItem> recentItems;

  const HomeScreen({
    super.key,
    this.onTabChange,
    this.recentItems = const [],
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<WeatherData> _weatherFuture;
  final WeatherService _weatherService = WeatherService();
  final AiRecommendationService _aiService = AiRecommendationService();

  OutfitRecommendation? _topRecommendation;
  bool _isAiLoading = false;
  String? _aiError;

  @override
  void initState() {
    super.initState();
    _weatherFuture = _determinePositionAndFetchWeather();
    _loadAiRecommendation();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.recentItems.length != widget.recentItems.length) {
      _loadAiRecommendation();
    }
  }

  Future<void> _loadAiRecommendation() async {
    if (widget.recentItems.isEmpty) {
      if (mounted) {
        setState(() {
          _topRecommendation = null;
          _aiError = '옷장에 옷이 없습니다.\n새 옷을 등록하면 AI가 맞춤 코디를 추천해 드립니다!';
          _isAiLoading = false;
        });
      }
      return;
    }

    setState(() {
      _isAiLoading = true;
      _aiError = null;
    });

    try {
      final preferences = await SharedPreferences.getInstance();
      final preferredStyle =
          preferences.getString('style_pulse_style_preference') ?? '캐주얼';
      final weather = await _weatherFuture;
      final results = await _aiService.fetchAiRecommendations(
        clothes: widget.recentItems,
        weather: weather,
        selectedTpo: '$preferredStyle 스타일',
      );

      if (!mounted) return;
      setState(() {
        _topRecommendation = results.isNotEmpty ? results.first : null;
        _isAiLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isAiLoading = false;
        _aiError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<WeatherData> _determinePositionAndFetchWeather() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return await _weatherService.fetchWeatherByCoordinates(34.7606, 127.6622);
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return await _weatherService.fetchWeatherByCoordinates(34.7606, 127.6622);
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return await _weatherService.fetchWeatherByCoordinates(34.7606, 127.6622);
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
      ).timeout(const Duration(seconds: 3));

      if (position.latitude > 30.0 && position.latitude < 40.0 && position.longitude < -100.0) {
        return await _weatherService.fetchWeatherByCoordinates(34.7606, 127.6622);
      }

      return await _weatherService.fetchWeatherByCoordinates(
        position.latitude,
        position.longitude,
      );
    } catch (e) {
      return await _weatherService.fetchWeatherByCoordinates(34.7606, 127.6622);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1800),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                  child: const Icon(Icons.checkroom_rounded, color: AppColors.primary, size: 21),
                ),
                const SizedBox(width: 10),
                const Text(
                  'STYLE PULSE',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 1.6),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.2)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.auto_awesome, size: 14, color: AppColors.goldAccent),
                      SizedBox(width: 5),
                      Text('나만의 스타일', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text('오늘 뭐 입지?', style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 7),
            Text(
              '날씨와 내 옷장을 보고 오늘의 룩을 골라드려요.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.mutedInk),
            ),
            const SizedBox(height: 22),
            WeatherBannerCard(weatherFuture: _weatherFuture),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Text(
                      '오늘의 코디',
                      style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, letterSpacing: -0.4),
                    ),
                    SizedBox(width: 6),
                    Icon(Icons.auto_awesome, color: AppColors.goldAccent, size: 20),
                  ],
                ),
                TextButton(
                  onPressed: () => widget.onTabChange?.call(2),
                  child: const Text(
                    '전체보기',
                    style: TextStyle(color: AppColors.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            HomeAiCurationCard(
              recommendation: _topRecommendation,
              recentItems: widget.recentItems,
              isLoading: _isAiLoading,
              errorMessage: _aiError,
              onRefresh: _loadAiRecommendation,
              onTabChange: widget.onTabChange,
            ),
            const SizedBox(height: 28),
            RecentClothesSection(
              items: widget.recentItems,
              onTabChange: widget.onTabChange,
            ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
