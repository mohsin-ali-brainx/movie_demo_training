// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pexels_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PexelsResponse _$PexelsResponseFromJson(Map<String, dynamic> json) =>
    PexelsResponse(
      page: (json['page'] as num).toInt(),
      perPage: (json['per_page'] as num).toInt(),
      totalResults: (json['total_results'] as num).toInt(),
      nextPage: json['next_page'] as String?,
      photos: (json['photos'] as List<dynamic>)
          .map((e) => PexelsPhoto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$PexelsResponseToJson(PexelsResponse instance) =>
    <String, dynamic>{
      'page': instance.page,
      'per_page': instance.perPage,
      'total_results': instance.totalResults,
      'next_page': instance.nextPage,
      'photos': instance.photos,
    };

PexelsPhoto _$PexelsPhotoFromJson(Map<String, dynamic> json) => PexelsPhoto(
  id: (json['id'] as num).toInt(),
  width: (json['width'] as num).toInt(),
  height: (json['height'] as num).toInt(),
  url: json['url'] as String,
  photographer: json['photographer'] as String,
  photographerUrl: json['photographer_url'] as String?,
  photographerId: (json['photographer_id'] as num?)?.toInt(),
  alt: json['alt'] as String?,
  src: PexelsPhotoSrc.fromJson(json['src'] as Map<String, dynamic>),
);

Map<String, dynamic> _$PexelsPhotoToJson(PexelsPhoto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'width': instance.width,
      'height': instance.height,
      'url': instance.url,
      'photographer': instance.photographer,
      'photographer_url': instance.photographerUrl,
      'photographer_id': instance.photographerId,
      'alt': instance.alt,
      'src': instance.src,
    };

PexelsPhotoSrc _$PexelsPhotoSrcFromJson(Map<String, dynamic> json) =>
    PexelsPhotoSrc(
      original: json['original'] as String,
      large2x: json['large2x'] as String,
      large: json['large'] as String,
      medium: json['medium'] as String,
      small: json['small'] as String,
      portrait: json['portrait'] as String,
      landscape: json['landscape'] as String,
      tiny: json['tiny'] as String,
    );

Map<String, dynamic> _$PexelsPhotoSrcToJson(PexelsPhotoSrc instance) =>
    <String, dynamic>{
      'original': instance.original,
      'large2x': instance.large2x,
      'large': instance.large,
      'medium': instance.medium,
      'small': instance.small,
      'portrait': instance.portrait,
      'landscape': instance.landscape,
      'tiny': instance.tiny,
    };
