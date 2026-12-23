class SpeedOption {
  final int id;
  final String name;
  final double extraPrice;

  SpeedOption({
    required this.id,
    required this.name,
    required this.extraPrice,
  });

  factory SpeedOption.fromJson(Map<String, dynamic> json) {
    return SpeedOption(
      id: int.parse(json['id'].toString()),
      name: json['name']?.toString() ?? '',
      extraPrice: double.parse(
        json['extra_price'].toString(),
      ),
    );
  }
}
