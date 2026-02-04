import 'package:flutter/foundation.dart';
import '../../core/services/image_cache_service.dart';

class CacheProvider with ChangeNotifier {
  final ImageCacheServiceInterface cacheService;

  CacheProvider(this.cacheService);

  Map<String, dynamic> _cacheStats = {
    'totalSize': 0,
    'fileCount': 0,
    'totalSizeMB': '0.0',
  };
  bool _isLoading = false;

  Map<String, dynamic> get cacheStats => _cacheStats;
  bool get isLoading => _isLoading;

  Future<void> refreshCacheStats() async {
    _isLoading = true;
    notifyListeners();

    try {
      _cacheStats = await cacheService.getCacheStats();
    } catch (e) {
      debugPrint('Error refreshing cache stats: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> clearCache() async {
    _isLoading = true;
    notifyListeners();

    try {
      await cacheService.clearCache();
      await refreshCacheStats();
    } catch (e) {
      debugPrint('Error clearing cache: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> clearOldCache({Duration? olderThan}) async {
    _isLoading = true;
    notifyListeners();

    try {
      await cacheService.clearOldCache(olderThan: olderThan);
      await refreshCacheStats();
    } catch (e) {
      debugPrint('Error clearing old cache: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> preloadImages(List<String> urls) async {
    try {
      await cacheService.preloadImages(urls);
    } catch (e) {
      debugPrint('Error preloading images: $e');
    }
  }
}





