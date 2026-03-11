class Product {
  int? id;
  String name;
  double costPrice;
  double sellingPrice;

  Product({
    this.id,
    required this.name,
    required this.costPrice,
    required this.sellingPrice,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'cost_price': costPrice,
      'selling_price': sellingPrice,
    };
  }
}
