import '../../domain/entities/wallpaper.dart';
import '../../domain/repositories/wallpaper_repository.dart';
import '../data_sources/wallpaper_remote_data_source.dart';
import '../models/wallpaper_model.dart';

class WallpaperRepositoryImpl implements WallpaperRepository {
  final WallpaperRemoteDataSource remoteDataSource;

  WallpaperRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Wallpaper>> getWallpapers({int page = 1}) async {
    final List<WallpaperModel> models = await remoteDataSource.getWallpapers(page: page);
    return models;
  }
}

