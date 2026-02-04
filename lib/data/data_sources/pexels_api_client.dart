import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/pexels_response_model.dart';

part 'pexels_api_client.g.dart';

/*
* flutter pub run build_runner build --delete-conflicting-outputs
* */

@RestApi(baseUrl: 'https://api.pexels.com/v1/')
abstract class PexelsApiClient {
  factory PexelsApiClient(Dio dio, {String? baseUrl}) = _PexelsApiClient;

  @GET('/search')
  Future<PexelsResponse> searchPhotos({
    @Query('query') required String query,
    @Query('per_page') int perPage = 15,
    @Query('page') int page = 1,
  });
}

