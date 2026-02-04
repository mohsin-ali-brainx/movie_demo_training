import 'dart:io';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';

/// Interface for image cache service to enable dependency injection and testing
abstract class ImageCacheServiceInterface {
  Future<void> initialize();
  Future<File?> getCachedFile(String url);
  Future<void> preloadImage(String url);
  Future<void> preloadImages(List<String> urls);
  Future<Map<String, dynamic>> getCacheStats();
  Future<void> clearCache();
  Future<void> clearOldCache({Duration? olderThan});
  Future<void> removeCachedFile(String url);
  Future<bool> isImageCached(String url);
  CacheManager get cacheManager;
}

class ImageCacheService implements ImageCacheServiceInterface {
  static const String _cacheKey = 'wallpaperCache';
  static const int _maxCacheObjects = 200;
  static const Duration _cacheDuration = Duration(days: 30);

  late CacheManager _cacheManager;

  ImageCacheService();

  @override
  Future<void> initialize() async {
    _cacheManager = CacheManager(
      Config(
        _cacheKey,
        stalePeriod: _cacheDuration,
        maxNrOfCacheObjects: _maxCacheObjects,
      ),
    );
    debugPrint('Image cache service initialized');
  }

  @override
  CacheManager get cacheManager => _cacheManager;


  @override
  Future<File?> getCachedFile(String url) async {
    try {
      final file = await _cacheManager.getSingleFile(url);
      if (await file.exists()) {
        return file;
      }
      return null;
    } catch (e) {
      debugPrint('Error getting cached file: $e');
      return null;
    }
  }

  @override
  Future<void> preloadImage(String url) async {
    try {
      await _cacheManager.getSingleFile(url);
      debugPrint('Preloaded image: $url');
    } catch (e) {
      debugPrint('Error preloading image: $e');
    }
  }

  @override
  Future<void> preloadImages(List<String> urls) async {
    for (final url in urls) {
      await preloadImage(url);
    }
  }

  @override
  Future<Map<String, dynamic>> getCacheStats() async {
    try {
      final cacheDir = await _getCacheDirectory();
      if (cacheDir == null) {
        return {
          'totalSize': 0,
          'fileCount': 0,
          'totalSizeMB': '0.0',
        };
      }

      int totalSize = 0;
      int fileCount = 0;

      if (await cacheDir.exists()) {
        await for (final entity in cacheDir.list(recursive: true)) {
          if (entity is File) {
            try {
              final stat = await entity.stat();
              totalSize += stat.size;
              fileCount++;
            } catch (e) {
            }
          }
        }
      }

      return {
        'totalSize': totalSize,
        'fileCount': fileCount,
        'totalSizeMB': (totalSize / (1024 * 1024)).toStringAsFixed(2),
      };
    } catch (e) {
      debugPrint('Error getting cache stats: $e');
      return {
        'totalSize': 0,
        'fileCount': 0,
        'totalSizeMB': '0.0',
      };
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      await _cacheManager.emptyCache();
      debugPrint('Cache cleared successfully');
    } catch (e) {
      debugPrint('Error clearing cache: $e');
    }
  }

  @override
  Future<void> clearOldCache({Duration? olderThan}) async {
    try {
      final cacheDir = await _getCacheDirectory();
      if (cacheDir == null) return;

      if (await cacheDir.exists()) {
        final cutoffTime = DateTime.now().subtract(olderThan ?? const Duration(days: 7));
        
        await for (final entity in cacheDir.list(recursive: true)) {
          if (entity is File) {
            try {
              final stat = await entity.stat();
              if (stat.modified.isBefore(cutoffTime)) {
                await entity.delete();
                debugPrint('Deleted old cache file: ${entity.path}');
              }
            } catch (e) {
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error clearing old cache: $e');
    }
  }

  @override
  Future<void> removeCachedFile(String url) async {
    try {
      await _cacheManager.removeFile(url);
      debugPrint('Removed cached file: $url');
    } catch (e) {
      debugPrint('Error removing cached file: $e');
    }
  }

  Future<Directory?> _getCacheDirectory() async {
    try {
      final cacheDir = await getTemporaryDirectory();
      return Directory('${cacheDir.path}/$_cacheKey');
    } catch (e) {
      debugPrint('Error getting cache directory: $e');
      return null;
    }
  }

  @override
  Future<bool> isImageCached(String url) async {
    try {
      final file = await getCachedFile(url);
      return file != null && await file.exists();
    } catch (e) {
      return false;
    }
  }
}

