import '../../domain/entities/wallpaper.dart';

class WallpaperModel extends Wallpaper {
  WallpaperModel({
    required super.id,
    required super.title,
    required super.thumbnailUrl,
    required super.fullImageUrl,
    required super.hero,
  });

  factory WallpaperModel.fromJson(Map<String, dynamic> json) {
    return WallpaperModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      thumbnailUrl: json['thumbnailUrl'] ?? json['urls']?['small'] ?? '',
      fullImageUrl: json['fullImageUrl'] ?? json['urls']?['full'] ?? json['urls']?['regular'] ?? '',
      hero: json['hero'] ?? json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'thumbnailUrl': thumbnailUrl,
      'fullImageUrl': fullImageUrl,
      'hero': hero,
    };
  }
}






