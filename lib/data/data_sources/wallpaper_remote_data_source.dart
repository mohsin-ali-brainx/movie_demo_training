import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../models/wallpaper_model.dart';
import 'pexels_api_client.dart';

abstract class WallpaperRemoteDataSource {
  Future<List<WallpaperModel>> getWallpapers({int page = 1});
}

class WallpaperRemoteDataSourceImpl implements WallpaperRemoteDataSource {
  final PexelsApiClient apiClient;

  WallpaperRemoteDataSourceImpl(this.apiClient);

  @override
  Future<List<WallpaperModel>> getWallpapers({int page = 1}) async {
    final List<WallpaperModel> wallpapers = [];

    int retryCount = 0;
    const maxRetries = 2;

    while (retryCount <= maxRetries) {
      try {
        if (retryCount > 0) {
          debugPrint('Retrying... (attempt ${retryCount + 1})');
          await Future.delayed(Duration(seconds: retryCount * 2));
        } else {
          debugPrint('Fetching photos from Pexels (page $page)...');
        }

        final response = await apiClient.searchPhotos(
          query: 'wallpaper',
          perPage: 15,
          page: page,
        );

        debugPrint('Found ${response.photos.length} photos');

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
        break;
      } catch (e) {
        debugPrint('✗ Exception fetching photos: $e');
        if (e is DioException) {
          debugPrint('Dio Error Type: ${e.type}');
          debugPrint('Dio Error Message: ${e.message}');
          debugPrint('Dio Response Status: ${e.response?.statusCode}');
          debugPrint('Dio Response Data: ${e.response?.data}');
          debugPrint('Request URL: ${e.requestOptions.uri}');

          if (e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.receiveTimeout ||
              e.type == DioExceptionType.sendTimeout) {
            if (retryCount < maxRetries) {
              retryCount++;
              continue;
            }
          }
        }
        break;
      }
    }

    if (wallpapers.isEmpty) {
      return _getFallbackWallpapers();
    }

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

