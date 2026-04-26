// Model สำหรับ Wishlist Item ใน DreamCart
class ItemModel {
  String? id;
  String name;
  String storeName;
  double price;
  bool isCompleted;
  DateTime targetDate;
  String? imagePath; // URL จาก Supabase Storage

  ItemModel({
    this.id,
    required this.name,
    required this.storeName,
    required this.price,
    required this.isCompleted,
    required this.targetDate,
    this.imagePath,
  });

  factory ItemModel.fromJson(Map<String, dynamic> json) => ItemModel(
        id: json['id']?.toString(),
        name: json['name'] ?? '',
        storeName: json['store_name'] ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0.0,
        isCompleted: json['is_completed'] ?? false,
        targetDate: json['target_date'] != null
            ? DateTime.tryParse(json['target_date'].toString()) ?? DateTime.now()
            : DateTime.now(),
        imagePath: json['image_path'],
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'store_name': storeName,
        'price': price,
        'is_completed': isCompleted,
        'target_date': targetDate.toIso8601String().split('T').first,
        'image_path': imagePath,
      };
}
