import 'package:download_manager_demo/data/models/pexels_response_model.dart';

/// Test fixtures for Pexels API models
class ModelFixtures {
  /// Creates a test PexelsPhotoSrc with customizable properties
  static PexelsPhotoSrc createPexelsPhotoSrc({
    String original = 'https://example.com/original.jpg',
    String large2x = 'https://example.com/large2x.jpg',
    String large = 'https://example.com/large.jpg',
    String medium = 'https://example.com/medium.jpg',
    String small = 'https://example.com/small.jpg',
    String portrait = 'https://example.com/portrait.jpg',
    String landscape = 'https://example.com/landscape.jpg',
    String tiny = 'https://example.com/tiny.jpg',
  }) {
    return PexelsPhotoSrc(
      original: original,
      large2x: large2x,
      large: large,
      medium: medium,
      small: small,
      portrait: portrait,
      landscape: landscape,
      tiny: tiny,
    );
  }

  /// Creates a test PexelsPhoto with customizable properties
  static PexelsPhoto createPexelsPhoto({
    int id = 123,
    int width = 1920,
    int height = 2560,
    String url = 'https://example.com/photo',
    String photographer = 'Test Photographer',
    String? photographerUrl,
    int? photographerId,
    String? alt,
    PexelsPhotoSrc? src,
  }) {
    return PexelsPhoto(
      id: id,
      width: width,
      height: height,
      url: url,
      photographer: photographer,
      photographerUrl: photographerUrl,
      photographerId: photographerId,
      alt: alt ?? 'Test Photo',
      src: src ?? createPexelsPhotoSrc(),
    );
  }

  /// Creates a list of test PexelsPhotos
  static List<PexelsPhoto> createPexelsPhotoList({int count = 3}) {
    return List.generate(
      count,
      (index) => createPexelsPhoto(
        id: 123 + index,
        alt: 'Test Photo ${index + 1}',
        photographer: 'Test Photographer ${index + 1}',
      ),
    );
  }

  /// Creates a test PexelsResponse with customizable properties
  static PexelsResponse createPexelsResponse({
    int page = 1,
    int perPage = 15,
    int totalResults = 100,
    String? nextPage,
    List<PexelsPhoto>? photos,
  }) {
    return PexelsResponse(
      page: page,
      perPage: perPage,
      totalResults: totalResults,
      nextPage: nextPage,
      photos: photos ?? createPexelsPhotoList(),
    );
  }

  /// Creates a JSON map representing a PexelsPhotoSrc
  static Map<String, dynamic> createPexelsPhotoSrcJson({
    String original = 'https://example.com/original.jpg',
    String large2x = 'https://example.com/large2x.jpg',
    String large = 'https://example.com/large.jpg',
    String medium = 'https://example.com/medium.jpg',
    String small = 'https://example.com/small.jpg',
    String portrait = 'https://example.com/portrait.jpg',
    String landscape = 'https://example.com/landscape.jpg',
    String tiny = 'https://example.com/tiny.jpg',
  }) {
    return {
      'original': original,
      'large2x': large2x,
      'large': large,
      'medium': medium,
      'small': small,
      'portrait': portrait,
      'landscape': landscape,
      'tiny': tiny,
    };
  }

  /// Creates a JSON map representing a PexelsPhoto
  static Map<String, dynamic> createPexelsPhotoJson({
    int id = 123,
    int width = 1920,
    int height = 2560,
    String url = 'https://example.com/photo',
    String photographer = 'Test Photographer',
    String? photographerUrl,
    int? photographerId,
    String? alt,
    Map<String, dynamic>? src,
  }) {
    return {
      'id': id,
      'width': width,
      'height': height,
      'url': url,
      'photographer': photographer,
      if (photographerUrl != null) 'photographer_url': photographerUrl,
      if (photographerId != null) 'photographer_id': photographerId,
      'alt': alt ?? 'Test Photo',
      'src': src ?? createPexelsPhotoSrcJson(),
    };
  }

  /// Creates a JSON map representing a PexelsResponse
  static Map<String, dynamic> createPexelsResponseJson({
    int page = 1,
    int perPage = 15,
    int totalResults = 100,
    String? nextPage,
    List<Map<String, dynamic>>? photos,
  }) {
    return {
      'page': page,
      'per_page': perPage,
      'total_results': totalResults,
      if (nextPage != null) 'next_page': nextPage,
      'photos': photos ?? [
        createPexelsPhotoJson(id: 123),
        createPexelsPhotoJson(id: 124),
        createPexelsPhotoJson(id: 125),
      ],
    };
  }
}

