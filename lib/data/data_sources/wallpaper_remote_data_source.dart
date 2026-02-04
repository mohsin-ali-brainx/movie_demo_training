import 'package:flutter/material.dart';
import '../../core/errors/exceptions.dart';
import '../../core/utils/network_call_handler.dart';
import '../models/wallpaper_model.dart';
import '../models/pexels_response_model.dart';
import 'pexels_api_client.dart';

abstract class WallpaperRemoteDataSource {
  Future<List<WallpaperModel>> getWallpapers({int page = 1});
}

class WallpaperRemoteDataSourceImpl implements WallpaperRemoteDataSource {
  final PexelsApiClient apiClient;
  final int maxRetries;

  WallpaperRemoteDataSourceImpl(this.apiClient, {this.maxRetries = 2});

  @override
  Future<List<WallpaperModel>> getWallpapers({int page = 1}) async {
    try {
      debugPrint('Fetching photos from Pexels (page $page)...');

      // Use NetworkCallHandler for automatic error handling and retry logic
      // Retrofit already parses the response, so we don't need fromJson
      final response = await NetworkCallHandler.execute<PexelsResponse>(
        call: () => apiClient.searchPhotos(
          query: 'wallpaper',
          perPage: 15,
          page: page,
        ),
        retryConfig: RetryConfig(maxRetries: maxRetries),
        onRetry: (attempt, error) {
          debugPrint('Retrying... (attempt $attempt)');
        },
      );

      debugPrint('Found ${response.photos.length} photos');

      final wallpapers = _mapResponseToWallpapers(response);
      
      if (wallpapers.isEmpty) {
        return _getFallbackWallpapers();
      }

      return wallpapers;
    } on AppException catch (e) {
      debugPrint('Failed to fetch wallpapers: ${e.message}');
      // Return fallback on error instead of throwing
      return _getFallbackWallpapers();
    } catch (e) {
      debugPrint('Unexpected error: $e');
      return _getFallbackWallpapers();
    }
  }

  List<WallpaperModel> _mapResponseToWallpapers(PexelsResponse response) {
    final List<WallpaperModel> wallpapers = [];
    
    for (final photo in response.photos) {
      final thumbnailUrl = photo.src.medium.isNotEmpty
          ? photo.src.medium
          : photo.src.small.isNotEmpty
              ? photo.src.small
              : photo.src.large;

      final fullImageUrl = photo.src.original.isNotEmpty
          ? photo.src.original
          : photo.src.large2x.isNotEmpty
              ? photo.src.large2x
              : photo.src.large;

      if (thumbnailUrl.isNotEmpty && fullImageUrl.isNotEmpty) {
        wallpapers.add(WallpaperModel(
          id: photo.id.toString(),
          title: photo.alt ?? 'Wallpaper ${photo.id}',
          thumbnailUrl: thumbnailUrl,
          fullImageUrl: fullImageUrl,
          hero: photo.photographer,
        ));
        debugPrint('✓ Added photo: ${photo.alt ?? photo.id}');
      }
    }
    
    debugPrint('Total wallpapers added: ${wallpapers.length}');
    return wallpapers;
  }

  List<WallpaperModel> _getFallbackWallpapers() {
    debugPrint('No wallpapers fetched, using fallback images');
    final List<WallpaperModel> fallback = [];
    for (int i = 0; i < 10; i++) {
      fallback.add(WallpaperModel(
        id: 'fallback_$i',
        title: 'Wallpaper ${i + 1}',
        thumbnailUrl: 'https://picsum.photos/seed/wallpaper_$i/300/400',
        fullImageUrl: 'https://picsum.photos/seed/wallpaper_$i/1080/1920',
        hero: 'Pexels',
      ));
    }
    return fallback;
  }
}

