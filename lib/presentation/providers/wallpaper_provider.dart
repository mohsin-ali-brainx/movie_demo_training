import 'package:flutter/foundation.dart';
import '../../domain/entities/wallpaper.dart';
import '../../domain/use_cases/get_wallpapers.dart';
import '../../core/services/image_cache_service.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/errors/error_messages.dart';

class WallpaperProvider with ChangeNotifier {
  final GetWallpapers getWallpapers;

  WallpaperProvider(this.getWallpapers);

  List<Wallpaper> _wallpapers = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  AppException? _error;
  int _currentPage = 1;
  bool _hasMore = true;

  List<Wallpaper> get wallpapers => _wallpapers;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  AppException? get error => _error;
  String? get errorMessage => _error != null ? ErrorMessages.getMessage(_error!) : null;
  String? get errorTitle => _error != null ? ErrorMessages.getTitle(_error!) : null;
  bool get hasMore => _hasMore;

  Future<void> fetchWallpapers({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _wallpapers = [];
      _hasMore = true;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newWallpapers = await getWallpapers(page: _currentPage);
      if (refresh) {
        _wallpapers = newWallpapers;
      } else {
        _wallpapers.addAll(newWallpapers);
      }
      
      if (newWallpapers.isEmpty || newWallpapers.length < 15) {
        _hasMore = false;
      } else {
        _currentPage++;
        _preloadNextPageImages(newWallpapers);
      }
      
      _error = null;
    } on AppException catch (e) {
      _error = e;
    } catch (e) {
      _error = ErrorMapper.mapGenericException(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore || _isLoading) {
      return;
    }

    _isLoadingMore = true;
    notifyListeners();

    try {
      final newWallpapers = await getWallpapers(page: _currentPage);
      _wallpapers.addAll(newWallpapers);
      
      if (newWallpapers.isEmpty || newWallpapers.length < 15) {
        _hasMore = false;
      } else {
        _currentPage++;
        _preloadNextPageImages(newWallpapers);
      }
      _error = null;
    } on AppException catch (e) {
      _error = e;
    } catch (e) {
      _error = ErrorMapper.mapGenericException(e);
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Clears the current error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _preloadNextPageImages(List<Wallpaper> wallpapers) {
    final cacheService = ImageCacheService();
    final thumbnailUrls = wallpapers.map((w) => w.thumbnailUrl).toList();
    cacheService.preloadImages(thumbnailUrls);
  }
}

