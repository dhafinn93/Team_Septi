class AddonOption {
  final int id;
  final String name;
  final double price;

  AddonOption({
    required this.id,
    required this.name,
    required this.price,
  });

  factory AddonOption.fromJson(Map<String, dynamic> json) {
    return AddonOption(
      id: int.parse(json['id'].toString()),
      name: json['name']?.toString() ?? '',
      price: double.parse(json['price'].toString()),
    );
  }
}