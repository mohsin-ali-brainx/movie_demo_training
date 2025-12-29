import '../entities/wallpaper.dart';
import '../repositories/wallpaper_repository.dart';

class GetWallpapers {
  final WallpaperRepository repository;

  GetWallpapers(this.repository);

  Future<List<Wallpaper>> call({int page = 1}) async {
    return await repository.getWallpapers(page: page);
  }
}

