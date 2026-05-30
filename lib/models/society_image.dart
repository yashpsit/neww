import '../services/api_service.dart';

class SocietyImage {
  final String id;
  final String title;
  final String imageUrl;
  final String category;
  final String uploadDate;

  SocietyImage({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.category,
    required this.uploadDate,
  });

  factory SocietyImage.fromJson(Map<String, dynamic> json) {// Replace with your actual base URL
    String imageUrl = json['image_url'] ?? '';
    
    // Ensure we have a complete URL
    if (!imageUrl.startsWith('http')) {
      imageUrl = '${ApiService.baseUrl}/$imageUrl';
    }

    return SocietyImage(
      id: json['id'].toString(),
      title: json['title'] ?? '',
      imageUrl: imageUrl,
      category: json['category'] ?? '',
      uploadDate: json['upload_date'] ?? '',
    );
  }
}