import 'package:json_annotation/json_annotation.dart';

part 'pexels_response_model.g.dart';

@JsonSerializable()
class PexelsResponse {
  final int page;
  @JsonKey(name: 'per_page')
  final int perPage;
  @JsonKey(name: 'total_results')
  final int totalResults;
  @JsonKey(name: 'next_page')
  final String? nextPage;
  final List<PexelsPhoto> photos;

  PexelsResponse({
    required this.page,
    required this.perPage,
    required this.totalResults,
    this.nextPage,
    required this.photos,
  });

  factory PexelsResponse.fromJson(Map<String, dynamic> json) =>
      _$PexelsResponseFromJson(json);

  Map<String, dynamic> toJson() => _$PexelsResponseToJson(this);
}

@JsonSerializable()
class PexelsPhoto {
  final int id;
  final int width;
  final int height;
  final String url;
  final String photographer;
  @JsonKey(name: 'photographer_url')
  final String? photographerUrl;
  @JsonKey(name: 'photographer_id')
  final int? photographerId;
  final String? alt;
  final PexelsPhotoSrc src;

  PexelsPhoto({
    required this.id,
    required this.width,
    required this.height,
    required this.url,
    required this.photographer,
    this.photographerUrl,
    this.photographerId,
    this.alt,
    required this.src,
  });

  factory PexelsPhoto.fromJson(Map<String, dynamic> json) =>
      _$PexelsPhotoFromJson(json);

  Map<String, dynamic> toJson() => _$PexelsPhotoToJson(this);
}

@JsonSerializable()
class PexelsPhotoSrc {
  final String original;
  @JsonKey(name: 'large2x')
  final String large2x;
  final String large;
  final String medium;
  final String small;
  final String portrait;
  final String landscape;
  final String tiny;

  PexelsPhotoSrc({
    required this.original,
    required this.large2x,
    required this.large,
    required this.medium,
    required this.small,
    required this.portrait,
    required this.landscape,
    required this.tiny,
  });

  factory PexelsPhotoSrc.fromJson(Map<String, dynamic> json) =>
      _$PexelsPhotoSrcFromJson(json);

  Map<String, dynamic> toJson() => _$PexelsPhotoSrcToJson(this);
}

