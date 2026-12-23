class ClothingModel {
  final int id;
  final String name;
  final String category;
  final double price;
  final String? description;
  final bool isPopular;
  final String imageLabel;
  final String? imageUrl;

  const ClothingModel({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    this.description,
    required this.isPopular,
    this.imageLabel = '',
    this.imageUrl,
  });

  factory ClothingModel.fromJson(Map<String, dynamic> json) {
    final imagePath = json['image_url']?.toString();

    return ClothingModel(
      id: int.parse(json['id'].toString()),
      name: json['name']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      price: double.parse(json['price'].toString()),
      description: json['description']?.toString(),
      isPopular: json['is_popular'] == true ||
          json['is_popular'] == 1 ||
          json['is_popular'] == '1',
      imageLabel: json['name']?.toString() ?? '',
      imageUrl: imagePath != null && imagePath.isNotEmpty
          ? 'http://localhost:8000/image/$imagePath'
          : null,
    );
  }
}