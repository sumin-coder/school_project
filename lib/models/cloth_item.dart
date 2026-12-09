import 'dart:typed_data';

class ClothItem {
  final String id;
  final String title;
  final String category;
  final String garmentType;
  final String color;
  final String? imageUrl;       // Base64 data or remote image URL
  final Uint8List? imageBytes;  // Temporary local preview
  bool isFavorite;              // Favorite state

  ClothItem({
    required this.id,
    required this.title,
    required this.category,
    required this.color,
    this.garmentType = '',
    this.imageUrl,
    this.imageBytes,
    this.isFavorite = false,
  });

  bool get isDress => garmentType == '원피스' ||
      category == '원피스' ||
      RegExp(r'원피스|드레스|점프수트|롬퍼|dress|jumpsuit|romper', caseSensitive: false)
          .hasMatch(title);

  bool get isSkirt => garmentType == '치마' ||
      category == '치마' ||
      RegExp(r'치마|스커트|skirt', caseSensitive: false).hasMatch(title);

  // Convert this item to a Firestore map.
  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'category': category,
        'garmentType': garmentType,
        'color': color,
        'imageUrl': imageUrl ?? '',
        'isFavorite': isFavorite,
      };

  // Build an item from Firestore data, including older category-only records.
  factory ClothItem.fromMap(Map<String, dynamic> map) => ClothItem(
        id: map['id'] ?? '',
        title: map['title'] ?? '',
        category: map['category'] ?? '상의',
        garmentType: map['garmentType'] ??
            (map['category'] == '원피스'
                ? '원피스'
                : map['category'] == '치마'
                    ? '치마'
                    : ''),
        color: map['color'] ?? '기타',
        imageUrl: map['imageUrl'],
        isFavorite: map['isFavorite'] ?? false,
      );
}
