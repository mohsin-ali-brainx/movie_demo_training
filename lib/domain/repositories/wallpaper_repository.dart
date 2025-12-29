import '../entities/wallpaper.dart';

abstract class WallpaperRepository {
  Future<List<Wallpaper>> getWallpapers({int page = 1});
}

