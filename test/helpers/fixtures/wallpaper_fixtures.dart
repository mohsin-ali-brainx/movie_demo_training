import 'package:download_manager_demo/domain/entities/wallpaper.dart';
import 'package:download_manager_demo/data/models/wallpaper_model.dart';

/// Test fixtures for Wallpaper entities and models
class WallpaperFixtures {
  /// Creates a test Wallpaper entity with customizable properties
  static Wallpaper createWallpaper({
    String id = '1',
    String title = 'Test Wallpaper',
    String thumbnailUrl = 'https://example.com/thumb.jpg',
    String fullImageUrl = 'https://example.com/full.jpg',
    String hero = 'Test Hero',
  }) {
    return Wallpaper(
      id: id,
      title: title,
      thumbnailUrl: thumbnailUrl,
      fullImageUrl: fullImageUrl,
      hero: hero,
    );
  }

  /// Creates a list of test Wallpapers
  static List<Wallpaper> createWallpaperList({int count = 3}) {
    return List.generate(
      count,
      (index) => createWallpaper(
        id: '${index + 1}',
        title: 'Test Wallpaper ${index + 1}',
        thumbnailUrl: 'https://example.com/thumb_${index + 1}.jpg',
        fullImageUrl: 'https://example.com/full_${index + 1}.jpg',
        hero: 'Test Hero ${index + 1}',
      ),
    );
  }

  /// Creates a test WallpaperModel with customizable properties
  static WallpaperModel createWallpaperModel({
    String id = '1',
    String title = 'Test Wallpaper',
    String thumbnailUrl = 'https://example.com/thumb.jpg',
    String fullImageUrl = 'https://example.com/full.jpg',
    String hero = 'Test Hero',
  }) {
    return WallpaperModel(
      id: id,
      title: title,
      thumbnailUrl: thumbnailUrl,
      fullImageUrl: fullImageUrl,
      hero: hero,
    );
  }

  /// Creates a list of test WallpaperModels
  static List<WallpaperModel> createWallpaperModelList({int count = 3}) {
    return List.generate(
      count,
      (index) => createWallpaperModel(
        id: '${index + 1}',
        title: 'Test Wallpaper ${index + 1}',
        thumbnailUrl: 'https://example.com/thumb_${index + 1}.jpg',
        fullImageUrl: 'https://example.com/full_${index + 1}.jpg',
        hero: 'Test Hero ${index + 1}',
      ),
    );
  }
}

