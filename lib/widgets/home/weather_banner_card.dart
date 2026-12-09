import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/weather_service.dart';

class WeatherBannerCard extends StatelessWidget {
  final Future<WeatherData> weatherFuture;

  const WeatherBannerCard({
    super.key,
    required this.weatherFuture,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<WeatherData>(
      future: weatherFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(22)),
            child: const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        } else if (snapshot.hasError) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(22)),
            child: Text(
              '날씨 정보를 불러오지 못했습니다.',
              style: TextStyle(color: Colors.grey[600]),
            ),
          );
        }

        final weather = snapshot.data!;

        final condition = weather.condition.toLowerCase();
        final weatherIcon = condition.contains('rain') || condition.contains('drizzle')
            ? Icons.umbrella_rounded
            : condition.contains('snow')
                ? Icons.ac_unit_rounded
                : condition.contains('cloud') || condition.contains('fog')
                    ? Icons.cloud_rounded
                    : Icons.wb_sunny_rounded;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.lightBorder, width: 1.2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TODAY  ·  ${weather.cityName}',
                    style: const TextStyle(color: AppColors.mutedInk, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.0),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${weather.temperature.round()}°',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 34, height: 1),
                      ),
                      const SizedBox(width: 9),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.blush,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            weather.translatedCondition,
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '오늘의 코디 추천에 반영됩니다',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.mutedInk),
                  ),
                ],
              ),
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryOrange],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(19),
                ),
                child: Icon(weatherIcon, size: 29, color: Colors.white),
              ),
            ],
          ),
        );
      },
    );
  }
}
