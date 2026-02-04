import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:download_manager_demo/domain/use_cases/get_wallpapers.dart';
import 'package:download_manager_demo/domain/repositories/wallpaper_repository.dart';
import 'package:download_manager_demo/domain/entities/wallpaper.dart';

// Create a mock repository using mocktail (no code generation needed)
class MockWallpaperRepository extends Mock implements WallpaperRepository {}

void main() {
  late GetWallpapers useCase;
  late MockWallpaperRepository mockRepository;

  // setUp runs before each test
  setUp(() {
    mockRepository = MockWallpaperRepository();
    useCase = GetWallpapers(mockRepository);
  });

  // Group related tests together
  group('GetWallpapers', () {
    // Test data
    final tWallpapers = [
      Wallpaper(
        id: '1',
        title: 'Test Wallpaper 1',
        thumbnailUrl: 'https://example.com/thumb1.jpg',
        fullImageUrl: 'https://example.com/image1.jpg',
        hero: 'hero1',
      ),
      Wallpaper(
        id: '2',
        title: 'Test Wallpaper 2',
        thumbnailUrl: 'https://example.com/thumb2.jpg',
        fullImageUrl: 'https://example.com/image2.jpg',
        hero: 'hero2',
      ),
    ];

    test(
      'should get wallpapers from repository when call is successful',
      () async {
        // Arrange: Set up the mock behavior
        when(() => mockRepository.getWallpapers(page: 1))
            .thenAnswer((_) async => tWallpapers);

        // Act: Execute the code under test
        final result = await useCase.call(page: 1);

        // Assert: Verify the results
        expect(result, equals(tWallpapers));
        expect(result.length, equals(2));
        expect(result[0].id, equals('1'));
        expect(result[1].id, equals('2'));

        // Verify that the repository method was called exactly once
        verify(() => mockRepository.getWallpapers(page: 1)).called(1);
      },
    );

    test(
      'should get wallpapers with custom page number',
      () async {
        // Arrange
        when(() => mockRepository.getWallpapers(page: 2))
            .thenAnswer((_) async => tWallpapers);

        // Act
        final result = await useCase.call(page: 2);

        // Assert
        expect(result, equals(tWallpapers));
        verify(() => mockRepository.getWallpapers(page: 2)).called(1);
      },
    );

    test(
      'should return empty list when repository returns empty list',
      () async {
        // Arrange
        when(() => mockRepository.getWallpapers(page: 1))
            .thenAnswer((_) async => <Wallpaper>[]);

        // Act
        final result = await useCase.call(page: 1);

        // Assert
        expect(result, isEmpty);
        expect(result, isA<List<Wallpaper>>());
        verify(() => mockRepository.getWallpapers(page: 1)).called(1);
      },
    );

    test(
      'should propagate error when repository throws exception',
      () async {
        // Arrange
        when(() => mockRepository.getWallpapers(page: 1))
            .thenThrow(Exception('Network error'));

        // Act & Assert
        expect(
          () => useCase.call(page: 1),
          throwsA(isA<Exception>()),
        );
        verify(() => mockRepository.getWallpapers(page: 1)).called(1);
      },
    );

    test(
      'should use default page 1 when page is not specified',
      () async {
        // Arrange
        when(() => mockRepository.getWallpapers(page: 1))
            .thenAnswer((_) async => tWallpapers);

        // Act: Call without page parameter (should default to 1)
        final result = await useCase.call();

        // Assert
        expect(result, equals(tWallpapers));
        verify(() => mockRepository.getWallpapers(page: 1)).called(1);
      },
    );
  });
}

