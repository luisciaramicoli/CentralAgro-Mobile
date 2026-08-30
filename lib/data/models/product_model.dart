class ProductModel {
  final int id;
  final String name;
  final String? description;
  final double price;
  final String? categoryName;
  final String? imageUrl;
  final String? companyName;
  final int? companyId;
  final String? companyLogo;
  final bool isPromoted;
  final String? itemType;

  ProductModel({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    this.categoryName,
    this.imageUrl,
    this.companyName,
    this.companyId,
    this.companyLogo,
    this.isPromoted = false,
    this.itemType,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name'] ?? 'Produto sem nome',
      description: json['description'],
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
      categoryName: json['category_name'],
      imageUrl: json['image_url'],
      companyName: json['company_name'],
      companyId: int.tryParse(json['company_id']?.toString() ?? '0'),
      companyLogo: json['company_logo'],
      isPromoted: json['is_promoted'].toString() == '1',
      itemType: json['item_type'],
    );
  }
}
