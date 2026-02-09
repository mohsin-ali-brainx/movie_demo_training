import 'package:flutter_test/flutter_test.dart';
import '../../../helpers/fixtures/wallpaper_fixtures.dart';

void main() {
  group('Wallpaper Entity', () {
    test('should create a wallpaper with all properties', () {
      // Arrange & Act
      final wallpaper = WallpaperFixtures.createWallpaper(
        id: '1',
        title: 'Test Wallpaper',
        thumbnailUrl: 'https://example.com/thumb.jpg',
        fullImageUrl: 'https://example.com/full.jpg',
        hero: 'Test Hero',
      );

      // Assert
      expect(wallpaper.id, equals('1'));
      expect(wallpaper.title, equals('Test Wallpaper'));
      expect(wallpaper.thumbnailUrl, equals('https://example.com/thumb.jpg'));
      expect(wallpaper.fullImageUrl, equals('https://example.com/full.jpg'));
      expect(wallpaper.hero, equals('Test Hero'));
    });

    test('should create a list of wallpapers', () {
      // Arrange & Act
      final wallpapers = WallpaperFixtures.createWallpaperList(count: 3);

      // Assert
      expect(wallpapers.length, equals(3));
      expect(wallpapers[0].id, equals('1'));
      expect(wallpapers[1].id, equals('2'));
      expect(wallpapers[2].id, equals('3'));
    });
  });
}

