class MachineryModel {
  final int id;
  final String title;
  final String? description;
  final String? imageUrl;
  final String? youtubeUrl;
  final String? pdfUrl;

  MachineryModel({
    required this.id,
    required this.title,
    this.description,
    this.imageUrl,
    this.youtubeUrl,
    this.pdfUrl,
  });

  factory MachineryModel.fromJson(Map<String, dynamic> json) {
    return MachineryModel(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      title: json['title'] ?? 'Maquinário sem título',
      description: json['description'],
      imageUrl: json['image_url'],
      youtubeUrl: json['youtube_url'],
      pdfUrl: json['pdf_url'],
    );
  }
}
