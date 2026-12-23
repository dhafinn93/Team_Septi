class OrderModel {
  final int id;
  final String orderCode;
  final String modelName;
  final String category;
  final String size;
  final int step;
  final double basePrice;
  final double totalPrice;

  OrderModel({
    required this.id,
    required this.orderCode,
    required this.modelName,
    required this.category,
    required this.size,
    required this.step,
    this.basePrice = 0,
    this.totalPrice = 0,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      orderCode: json['order_code']?.toString() ?? '',
      modelName: json['model_name']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      size: json['size']?.toString() ?? '',
      step: int.tryParse(json['step']?.toString() ?? '') ?? 0,
      basePrice: double.tryParse(
            json['base_price']?.toString() ?? '',
          ) ??
          0,
      totalPrice: double.tryParse(
            json['total_price']?.toString() ?? '',
          ) ??
          0,
    );
  }
}