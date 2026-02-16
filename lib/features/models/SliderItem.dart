class SliderItem {
  final String id;
  final String imageUrl;
  final String title;
  final DateTime createdAt;

  SliderItem({
    required this.id,
    required this.imageUrl,
    required this.title,
    required this.createdAt,
  });

  factory SliderItem.fromJson(Map<String, dynamic> json) {
    return SliderItem(
      id: json['id'],
      imageUrl: json['image_url'],
      title: json['title'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
