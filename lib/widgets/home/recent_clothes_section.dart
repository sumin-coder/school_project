import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/cloth_item.dart';
import '../cloth_thumbnail.dart';

class RecentClothesSection extends StatelessWidget {
  final List<ClothItem> items;
  final ValueChanged<int>? onTabChange;

  const RecentClothesSection({
    super.key,
    required this.items,
    this.onTabChange,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '최근 등록한 옷',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextButton.icon(
              onPressed: () => onTabChange?.call(1),
              icon: const Icon(Icons.arrow_forward_rounded, size: 15),
              style: TextButton.styleFrom(
                backgroundColor: AppColors.blush,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
              ),
              label: const Text(
                '전체보기',
                style: TextStyle(color: AppColors.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        items.isEmpty
            ? Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24),
                decoration: BoxDecoration(
                  color: isDarkMode ? AppColors.darkContainerBackground : Colors.grey[100],
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    '아직 등록된 옷이 없습니다.\n옷장 탭에서 새 옷을 등록해 보세요!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                      fontSize: 13,
                    ),
                  ),
                ),
              )
            : SizedBox(
                height: 120,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: items.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Container(
                      width: 116,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isDarkMode ? AppColors.darkContainerBackground : AppColors.lightSurface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isDarkMode ? Colors.white12 : AppColors.lightBorder,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              color: isDarkMode ? AppColors.darkCardBackground : AppColors.blush,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Center(child: ClothThumbnail(item: item, size: 44)),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.isDress
                                ? '원피스'
                                : item.isSkirt
                                    ? '치마'
                                    : item.category,
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
      ],
    );
  }
}
