import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../models/wallpaper_model.dart';

abstract class WallpaperRemoteDataSource {
  Future<List<WallpaperModel>> getWallpapers({int page = 1});
}

class WallpaperRemoteDataSourceImpl implements WallpaperRemoteDataSource {
  final Dio dio;

  WallpaperRemoteDataSourceImpl(this.dio);

  @override
  Future<List<WallpaperModel>> getWallpapers({int page = 1}) async {
    final List<WallpaperModel> wallpapers = [];

    const pexelsApiKey = String.fromEnvironment(
      'PEXELS_API_KEY',
      defaultValue: 'JxZosWM27SCWsznjz5N5Ony6fN8GIAviyBF0SSY9OQN7hKxuTiPMhCtV',
    );

    if (pexelsApiKey.isNotEmpty) {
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
          
          final response = await dio.get(
            'https://api.pexels.com/v1/search',
            queryParameters: {
              'query': 'wallpaper',
              'per_page': 15,
              'page': page,
            },
            options: Options(
              headers: {
                'Authorization': pexelsApiKey,
              },
              validateStatus: (status) => status! < 500,
            ),
          );

        debugPrint('Response status: ${response.statusCode}');

        if (response.statusCode == 200) {
          final data = response.data;
          
          if (data == null) {
            debugPrint('Response data is null');
          } else if (data is Map && data['photos'] != null) {
            final photos = data['photos'] as List;
            debugPrint('Found ${photos.length} photos');
            
            for (int i = 0; i < photos.length; i++) {
              final item = photos[i] as Map<String, dynamic>;
              
              if (item.containsKey('src')) {
                final src = item['src'] as Map<String, dynamic>;
                
                final thumbnailUrl = src['medium'] as String? ?? 
                                    src['small'] as String? ?? 
                                    src['large'] as String? ?? '';
                final fullImageUrl = src['original'] as String? ?? 
                                    src['large2x'] as String? ??
                                    src['large'] as String? ?? 
                                    src['medium'] as String? ?? '';
                
                if (thumbnailUrl.isNotEmpty && fullImageUrl.isNotEmpty) {
                  final photographer = item['photographer'] as String? ?? 'Unknown';
                  final title = item['alt'] as String? ?? 'Wallpaper ${i + 1}';
                  
                  wallpapers.add(WallpaperModel(
                    id: item['id']?.toString() ?? 'photo_$i',
                    title: title,
                    thumbnailUrl: thumbnailUrl,
                    fullImageUrl: fullImageUrl,
                    hero: photographer,
                  ));
                  debugPrint('✓ Added photo ${i + 1}: $title');
                }
              }
            }
            
            debugPrint('Total wallpapers added: ${wallpapers.length}');
            break;
          } else {
            debugPrint('✗ Invalid response structure: $data');
            if (retryCount < maxRetries) {
              retryCount++;
              continue;
            }
            break;
          }
        } else {
          debugPrint('✗ Pexels API Error: Status ${response.statusCode}');
          debugPrint('Response body: ${response.data}');
          if (retryCount < maxRetries) {
            retryCount++;
            continue;
          }
          break;
        }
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
    } else {
      debugPrint('Pexels API key is empty!');
    }

    if (wallpapers.isEmpty) {
      debugPrint('No wallpapers fetched, using fallback images');
      for (int i = 0; i < 10; i++) {
        wallpapers.add(WallpaperModel(
          id: 'fallback_$i',
          title: 'Wallpaper ${i + 1}',
          thumbnailUrl: 'https://picsum.photos/seed/wallpaper_$i/300/400',
          fullImageUrl: 'https://picsum.photos/seed/wallpaper_$i/1080/1920',
          hero: 'Pexels',
        ));
      }
    }

    return wallpapers;
  }
}

