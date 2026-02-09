# Complete Unit Testing Guide for Flutter

> **A comprehensive guide to learning and implementing unit testing, mocking, and network testing in Flutter applications**

---

## Table of Contents

1. [Introduction to Unit Testing](#introduction-to-unit-testing)
2. [Terminologies and Concepts](#terminologies-and-concepts)
3. [What Makes Code Testable](#what-makes-code-testable)
4. [Testing Tools and Setup](#testing-tools-and-setup)
5. [Mocking Strategies](#mocking-strategies)
6. [Testing Patterns and Methods](#testing-patterns-and-methods)
7. [Practical Examples](#practical-examples)
8. [Network Request Testing](#network-request-testing)
9. [Best Practices](#best-practices)
10. [Implementation Roadmap](#implementation-roadmap)
11. [Common Pitfalls and Solutions](#common-pitfalls-and-solutions)
12. [Testing Checklist](#testing-checklist)

---

## 1. Introduction to Unit Testing

### 1.1 What is Unit Testing?

**Unit Testing** is a software testing method where individual units of code (functions, methods, classes) are tested in isolation to verify they work as expected.

**Key Characteristics:**
- Tests a single unit of code
- Runs in isolation (no external dependencies)
- Fast execution
- Deterministic (same input = same output)
- Repeatable

### 1.2 Why Unit Testing?

**Benefits:**
1. **Early Bug Detection**: Catch bugs before they reach production
2. **Documentation**: Tests serve as living documentation
3. **Refactoring Confidence**: Safely refactor with test coverage
4. **Design Improvement**: Writing tests reveals design flaws
5. **Regression Prevention**: Ensure new changes don't break existing features
6. **Faster Development**: Catch issues immediately during development

### 1.3 Types of Testing

```
┌─────────────────────────────────────────┐
│         Testing Pyramid                 │
├─────────────────────────────────────────┤
│                                         │
│              /\
│             /  \      E2E Tests
│            /    \     (Few, Slow)
│           /──────\
│          /        \   Integration Tests
│         /          \  (Some, Medium)
│        /────────────\
│       /              \  Unit Tests
│      /                \ (Many, Fast)
│     /──────────────────\
│
└─────────────────────────────────────────┘
```

**Unit Tests** (Foundation):
- Test individual components
- Fast execution
- High coverage
- Isolated from dependencies

**Integration Tests**:
- Test multiple components together
- Medium speed
- Verify component interactions

**E2E Tests**:
- Test complete user flows
- Slow execution
- Fewer in number
- Test real user scenarios

---

## 2. Terminologies and Concepts

### 2.1 Core Testing Terms

#### **Test Case**
A single test that verifies a specific behavior or functionality.

```dart
test('should return wallpapers when API call succeeds', () {
  // Test implementation
});
```

#### **Test Suite**
A collection of related test cases grouped together.

```dart
group('GetWallpapers Use Case', () {
  test('should return wallpapers', () {});
  test('should handle errors', () {});
});
```

#### **Assertion**
A statement that verifies expected behavior.

```dart
expect(actualValue, equals(expectedValue));
```

#### **Mock**
A fake object that simulates the behavior of a real object.

```dart
class MockRepository extends Mock implements WallpaperRepository {}
```

#### **Stub**
A mock configured to return specific values.

```dart
when(() => mockRepository.getWallpapers())
    .thenAnswer((_) async => testWallpapers);
```

#### **Spy**
A mock that records interactions for verification.

```dart
verify(() => mockRepository.getWallpapers()).called(1);
```

#### **Fixture**
Reusable test data.

```dart
final testWallpaper = WallpaperFixtures.createWallpaper();
```

### 2.2 Testing Patterns

#### **AAA Pattern (Arrange-Act-Assert)**

```dart
test('description', () {
  // Arrange: Set up test data and mocks
  final mockRepo = MockRepository();
  when(() => mockRepo.getData()).thenAnswer((_) async => testData);
  
  // Act: Execute the code under test
  final result = await useCase.call();
  
  // Assert: Verify the results
  expect(result, equals(expectedResult));
  verify(() => mockRepo.getData()).called(1);
});
```

#### **Given-When-Then Pattern**

```dart
test('should return wallpapers', () {
  // Given: Initial state
  final repository = MockRepository();
  when(() => repository.getWallpapers()).thenAnswer((_) async => []);
  
  // When: Action is performed
  final result = await useCase.call();
  
  // Then: Expected outcome
  expect(result, isEmpty);
});
```

### 2.3 Test Lifecycle

```dart
void main() {
  // Setup runs before each test
  setUp(() {
    // Initialize test dependencies
  });
  
  // Teardown runs after each test
  tearDown(() {
    // Clean up resources
  });
  
  // Setup runs once before all tests
  setUpAll(() {
    // One-time initialization
  });
  
  // Teardown runs once after all tests
  tearDownAll(() {
    // One-time cleanup
  });
  
  test('test case', () {
    // Test implementation
  });
}
```

---

## 3. What Makes Code Testable

### 3.1 Dependency Injection

**✅ Testable Code:**
```dart
class GetWallpapers {
  final WallpaperRepository repository;
  
  GetWallpapers(this.repository); // Dependency injected
  
  Future<List<Wallpaper>> call() async {
    return await repository.getWallpapers();
  }
}
```

**❌ Not Testable:**
```dart
class GetWallpapers {
  final repository = WallpaperRepositoryImpl(); // Hard dependency
  
  Future<List<Wallpaper>> call() async {
    return await repository.getWallpapers();
  }
}
```

### 3.2 Abstraction Over Implementation

**✅ Testable:**
```dart
abstract class WallpaperRepository {
  Future<List<Wallpaper>> getWallpapers();
}

class GetWallpapers {
  final WallpaperRepository repository; // Interface, not implementation
  GetWallpapers(this.repository);
}
```

**❌ Not Testable:**
```dart
class GetWallpapers {
  final WallpaperRepositoryImpl repository; // Concrete class
  GetWallpapers(this.repository);
}
```

### 3.3 Single Responsibility Principle

Each class should have one reason to change.

**✅ Good:**
```dart
// Use case: Business logic only
class GetWallpapers {
  final WallpaperRepository repository;
  GetWallpapers(this.repository);
  Future<List<Wallpaper>> call() async => repository.getWallpapers();
}

// Repository: Data access only
class WallpaperRepositoryImpl implements WallpaperRepository {
  final WallpaperRemoteDataSource dataSource;
  // Only handles data access
}
```

**❌ Bad:**
```dart
// Does too much: business logic + data access + error handling
class GetWallpapers {
  final Dio dio = Dio();
  
  Future<List<Wallpaper>> call() async {
    final response = await dio.get('url'); // Network call
    return parseResponse(response); // Parsing
    // Error handling, caching, etc.
  }
}
```

### 3.4 Pure Functions (When Possible)

Functions that return the same output for the same input.

**✅ Pure Function:**
```dart
int add(int a, int b) => a + b; // Always returns same result for same inputs
```

**❌ Impure Function:**
```dart
int getRandomNumber() => Random().nextInt(100); // Different result each time
```

### 3.5 Testability Checklist

- [ ] Dependencies are injected via constructor
- [ ] No static dependencies (except utilities)
- [ ] Depend on interfaces, not implementations
- [ ] Each class has single responsibility
- [ ] Functions are pure when possible
- [ ] Error handling is explicit
- [ ] No hidden side effects
- [ ] Easy to create test doubles (mocks/fakes)

---

## 4. Testing Tools and Setup

### 4.1 Required Dependencies

Add to `pubspec.yaml`:

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  
  # Mocking
  mockito: ^5.4.4              # Code generation based mocking
  mocktail: ^0.3.0              # No code generation needed (Recommended)
  
  # Network testing
  http_mock_adapter: ^0.6.1    # Mock Dio HTTP requests
  
  # Utilities
  fake_async: ^1.3.1            # Test time-dependent code
  
  # Code generation (if using mockito)
  build_runner: ^2.4.7
```

### 4.2 Project Structure

```
test/
├── unit/
│   ├── domain/
│   │   ├── use_cases/
│   │   ├── entities/
│   │   └── repositories/
│   ├── data/
│   │   ├── data_sources/
│   │   ├── models/
│   │   └── repositories/
│   ├── core/
│   │   ├── services/
│   │   ├── utils/
│   │   └── errors/
│   └── presentation/
│       └── providers/
├── integration/
│   └── (integration tests)
├── mocks/
│   └── mocks.dart (if using Mockito)
└── helpers/
    ├── test_helpers.dart
    └── fixtures/
        └── wallpaper_fixtures.dart
```

### 4.3 Installation

```bash
# Install dependencies
flutter pub get

# If using Mockito, generate mocks
flutter pub run build_runner build --delete-conflicting-outputs
```

---

## 5. Mocking Strategies

### 5.1 Mock vs Fake vs Stub

#### **Mock**
A fake object that records interactions and can be configured to return values.

```dart
class MockRepository extends Mock implements WallpaperRepository {}

void main() {
  final mockRepo = MockRepository();
  
  // Configure behavior
  when(() => mockRepo.getWallpapers())
      .thenAnswer((_) async => [testWallpaper]);
  
  // Verify interactions
  verify(() => mockRepo.getWallpapers()).called(1);
}
```

#### **Fake**
A real implementation with simplified behavior, useful for testing.

```dart
class FakeWallpaperRepository implements WallpaperRepository {
  final List<Wallpaper> _wallpapers = [];
  
  @override
  Future<List<Wallpaper>> getWallpapers() async {
    return _wallpapers;
  }
  
  void addWallpaper(Wallpaper wallpaper) {
    _wallpapers.add(wallpaper);
  }
}
```

#### **Stub**
A mock configured with specific return values.

```dart
// Stub: Returns predefined data
when(() => mockRepo.getWallpapers(page: 1))
    .thenAnswer((_) async => [wallpaper1, wallpaper2]);
```

### 5.2 Mockito vs Mocktail

#### **Mockito** (Code Generation Required)

```dart
// 1. Create annotation
@GenerateMocks([WallpaperRepository])
import 'mocks.mocks.dart';

// 2. Generate mocks
// Run: flutter pub run build_runner build

// 3. Use in tests
void main() {
  late MockWallpaperRepository mockRepository;
  
  setUp(() {
    mockRepository = MockWallpaperRepository();
  });
  
  test('test', () {
    when(mockRepository.getWallpapers())
        .thenAnswer((_) async => []);
  });
}
```

**Pros:**
- Type-safe
- Compile-time checking
- Good IDE support

**Cons:**
- Requires code generation
- Slower development cycle
- More setup

#### **Mocktail** (No Code Generation)

```dart
import 'package:mocktail/mocktail.dart';

class MockWallpaperRepository extends Mock 
    implements WallpaperRepository {}

void main() {
  late MockWallpaperRepository mockRepository;
  
  setUp(() {
    mockRepository = MockWallpaperRepository();
    // Register fallback values
    registerFallbackValue(Uri());
  });
  
  test('test', () {
    when(() => mockRepository.getWallpapers())
        .thenAnswer((_) async => []);
  });
}
```

**Pros:**
- No code generation
- Faster development
- Simpler setup
- Same functionality

**Cons:**
- Runtime checking (less type-safe)
- Need to register fallback values

**Recommendation: Use Mocktail** for simplicity and speed.

### 5.3 Mocking Methods

#### **Basic Mocking**

```dart
// Return a value
when(() => mockRepo.getWallpapers())
    .thenAnswer((_) async => [testWallpaper]);

// Throw an error
when(() => mockRepo.getWallpapers())
    .thenThrow(Exception('Error'));

// Return different values on subsequent calls
when(() => mockRepo.getWallpapers())
    .thenAnswer((_) async => [wallpaper1])
    .thenAnswer((_) async => [wallpaper2]);
```

#### **Argument Matching**

```dart
// Match any argument
when(() => mockRepo.getWallpapers(page: any()))
    .thenAnswer((_) async => []);

// Match specific argument
when(() => mockRepo.getWallpapers(page: 1))
    .thenAnswer((_) async => []);

// Match with custom matcher
when(() => mockRepo.getWallpapers(page: argThat((p) => p > 0)))
    .thenAnswer((_) async => []);
```

#### **Verification**

```dart
// Verify method was called
verify(() => mockRepo.getWallpapers()).called(1);

// Verify method was never called
verifyNever(() => mockRepo.getWallpapers());

// Verify method was called with specific arguments
verify(() => mockRepo.getWallpapers(page: 1)).called(1);

// Verify in order
verifyInOrder([
  () => mockRepo.getWallpapers(page: 1),
  () => mockRepo.getWallpapers(page: 2),
]);
```

---

## 6. Testing Patterns and Methods

### 6.1 Test Structure

#### **Basic Test**

```dart
test('should return wallpapers', () {
  // Arrange
  final repository = MockRepository();
  when(() => repository.getWallpapers())
      .thenAnswer((_) async => [testWallpaper]);
  
  // Act
  final result = await useCase.call();
  
  // Assert
  expect(result, isNotEmpty);
});
```

#### **Grouped Tests**

```dart
group('GetWallpapers', () {
  group('success cases', () {
    test('should return wallpapers', () {});
    test('should handle pagination', () {});
  });
  
  group('error cases', () {
    test('should throw on network error', () {});
    test('should throw on server error', () {});
  });
});
```

### 6.2 Flutter Test Methods

#### **test()**
Basic test case.

```dart
test('description', () {
  expect(1 + 1, equals(2));
});
```

#### **testWidgets()**
Test Flutter widgets.

```dart
testWidgets('should display wallpapers', (tester) async {
  await tester.pumpWidget(MyApp());
  expect(find.text('Wallpapers'), findsOneWidget);
});
```

#### **group()**
Group related tests.

```dart
group('Repository Tests', () {
  test('test 1', () {});
  test('test 2', () {});
});
```

#### **setUp() / tearDown()**
Run before/after each test.

```dart
setUp(() {
  // Initialize before each test
});

tearDown(() {
  // Cleanup after each test
});
```

#### **setUpAll() / tearDownAll()**
Run once before/after all tests.

```dart
setUpAll(() {
  // One-time initialization
});
```

### 6.3 Matchers

#### **Equality Matchers**

```dart
expect(value, equals(5));
expect(value, isNot(equals(5)));
expect(value, same(instance)); // Same instance
```

#### **Type Matchers**

```dart
expect(value, isA<Wallpaper>());
expect(value, isNull);
expect(value, isNotNull);
expect(value, isTrue);
expect(value, isFalse);
```

#### **Collection Matchers**

```dart
expect(list, isEmpty);
expect(list, isNotEmpty);
expect(list, hasLength(5));
expect(list, contains(wallpaper));
expect(list, containsAll([wallpaper1, wallpaper2]));
```

#### **String Matchers**

```dart
expect(string, startsWith('Hello'));
expect(string, endsWith('World'));
expect(string, contains('test'));
expect(string, matches(RegExp(r'\d+')));
```

#### **Exception Matchers**

```dart
expect(() => function(), throwsException);
expect(() => function(), throwsA(isA<NetworkException>()));
expect(() => function(), throwsA(predicate((e) => e.message == 'Error')));
```

### 6.4 Async Testing

#### **Future Testing**

```dart
test('async test', () async {
  final result = await asyncFunction();
  expect(result, equals(expected));
});
```

#### **Stream Testing**

```dart
test('stream test', () async {
  final stream = Stream.fromIterable([1, 2, 3]);
  expect(stream, emitsInOrder([1, 2, 3]));
  expect(stream, emitsDone);
});
```

---

## 7. Practical Examples

### 7.1 Testing Use Cases (Domain Layer)

**File: `test/unit/domain/use_cases/get_wallpapers_test.dart`**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:download_manager_demo/domain/entities/wallpaper.dart';
import 'package:download_manager_demo/domain/repositories/wallpaper_repository.dart';
import 'package:download_manager_demo/domain/use_cases/get_wallpapers.dart';

class MockWallpaperRepository extends Mock implements WallpaperRepository {}

void main() {
  late GetWallpapers useCase;
  late MockWallpaperRepository mockRepository;

  setUp(() {
    mockRepository = MockWallpaperRepository();
    useCase = GetWallpapers(mockRepository);
  });

  group('GetWallpapers', () {
    final testWallpapers = [
      Wallpaper(
        id: '1',
        title: 'Test Wallpaper 1',
        thumbnailUrl: 'https://example.com/thumb1.jpg',
        fullImageUrl: 'https://example.com/full1.jpg',
        hero: 'Test Hero',
      ),
      Wallpaper(
        id: '2',
        title: 'Test Wallpaper 2',
        thumbnailUrl: 'https://example.com/thumb2.jpg',
        fullImageUrl: 'https://example.com/full2.jpg',
        hero: 'Test Hero 2',
      ),
    ];

    test('should get wallpapers from repository', () async {
      // Arrange
      when(() => mockRepository.getWallpapers(page: 1))
          .thenAnswer((_) async => testWallpapers);

      // Act
      final result = await useCase(page: 1);

      // Assert
      expect(result, equals(testWallpapers));
      expect(result.length, equals(2));
      verify(() => mockRepository.getWallpapers(page: 1)).called(1);
    });

    test('should get wallpapers with custom page number', () async {
      // Arrange
      when(() => mockRepository.getWallpapers(page: 2))
          .thenAnswer((_) async => testWallpapers);

      // Act
      final result = await useCase(page: 2);

      // Assert
      expect(result, equals(testWallpapers));
      verify(() => mockRepository.getWallpapers(page: 2)).called(1);
      verifyNever(() => mockRepository.getWallpapers(page: 1));
    });

    test('should propagate errors from repository', () async {
      // Arrange
      when(() => mockRepository.getWallpapers(page: 1))
          .thenThrow(Exception('Network error'));

      // Act & Assert
      expect(() => useCase(page: 1), throwsException);
      verify(() => mockRepository.getWallpapers(page: 1)).called(1);
    });

    test('should return empty list when repository returns empty', () async {
      // Arrange
      when(() => mockRepository.getWallpapers(page: 1))
          .thenAnswer((_) async => []);

      // Act
      final result = await useCase(page: 1);

      // Assert
      expect(result, isEmpty);
      verify(() => mockRepository.getWallpapers(page: 1)).called(1);
    });
  });
}
```

### 7.2 Testing Repositories (Data Layer)

**File: `test/unit/data/repositories/wallpaper_repository_impl_test.dart`**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:download_manager_demo/data/models/wallpaper_model.dart';
import 'package:download_manager_demo/data/data_sources/wallpaper_remote_data_source.dart';
import 'package:download_manager_demo/data/repositories/wallpaper_repository_impl.dart';

class MockWallpaperRemoteDataSource extends Mock 
    implements WallpaperRemoteDataSource {}

void main() {
  late WallpaperRepositoryImpl repository;
  late MockWallpaperRemoteDataSource mockDataSource;

  setUp(() {
    mockDataSource = MockWallpaperRemoteDataSource();
    repository = WallpaperRepositoryImpl(mockDataSource);
  });

  group('WallpaperRepositoryImpl', () {
    final testModels = [
      WallpaperModel(
        id: '1',
        title: 'Test 1',
        thumbnailUrl: 'thumb1.jpg',
        fullImageUrl: 'full1.jpg',
        hero: 'Hero 1',
      ),
      WallpaperModel(
        id: '2',
        title: 'Test 2',
        thumbnailUrl: 'thumb2.jpg',
        fullImageUrl: 'full2.jpg',
        hero: 'Hero 2',
      ),
    ];

    test('should return wallpapers from remote data source', () async {
      // Arrange
      when(() => mockDataSource.getWallpapers(page: 1))
          .thenAnswer((_) async => testModels);

      // Act
      final result = await repository.getWallpapers(page: 1);

      // Assert
      expect(result, equals(testModels));
      expect(result.length, equals(2));
      verify(() => mockDataSource.getWallpapers(page: 1)).called(1);
    });

    test('should propagate errors from data source', () async {
      // Arrange
      when(() => mockDataSource.getWallpapers(page: 1))
          .thenThrow(Exception('Data source error'));

      // Act & Assert
      expect(() => repository.getWallpapers(page: 1), throwsException);
      verify(() => mockDataSource.getWallpapers(page: 1)).called(1);
    });
  });
}
```

### 7.3 Testing Providers (Presentation Layer)

**File: `test/unit/presentation/providers/wallpaper_provider_test.dart`**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:download_manager_demo/domain/entities/wallpaper.dart';
import 'package:download_manager_demo/domain/use_cases/get_wallpapers.dart';
import 'package:download_manager_demo/presentation/providers/wallpaper_provider.dart';
import 'package:download_manager_demo/core/errors/exceptions.dart';

class MockGetWallpapers extends Mock implements GetWallpapers {}

void main() {
  late WallpaperProvider provider;
  late MockGetWallpapers mockGetWallpapers;

  setUp(() {
    mockGetWallpapers = MockGetWallpapers();
    provider = WallpaperProvider(mockGetWallpapers);
  });

  group('WallpaperProvider', () {
    final testWallpapers = [
      Wallpaper(
        id: '1',
        title: 'Test 1',
        thumbnailUrl: 'thumb1.jpg',
        fullImageUrl: 'full1.jpg',
        hero: 'Hero 1',
      ),
    ];

    test('initial state should be empty', () {
      expect(provider.wallpapers, isEmpty);
      expect(provider.isLoading, isFalse);
      expect(provider.error, isNull);
      expect(provider.hasMore, isTrue);
    });

    test('should set loading to true when fetching', () async {
      // Arrange
      when(() => mockGetWallpapers(page: 1))
          .thenAnswer((_) async => testWallpapers);

      // Act
      final future = provider.fetchWallpapers();
      
      // Assert - Check loading state immediately
      expect(provider.isLoading, isTrue);
      
      // Wait for completion
      await future;
      expect(provider.isLoading, isFalse);
    });

    test('should update wallpapers on successful fetch', () async {
      // Arrange
      when(() => mockGetWallpapers(page: 1))
          .thenAnswer((_) async => testWallpapers);

      // Act
      await provider.fetchWallpapers();

      // Assert
      expect(provider.wallpapers, equals(testWallpapers));
      expect(provider.error, isNull);
      expect(provider.isLoading, isFalse);
    });

    test('should set error on failure', () async {
      // Arrange
      when(() => mockGetWallpapers(page: 1))
          .thenThrow(NetworkException('No internet', code: 'NO_INTERNET'));

      // Act
      await provider.fetchWallpapers();

      // Assert
      expect(provider.error, isA<NetworkException>());
      expect(provider.wallpapers, isEmpty);
      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNotNull);
    });

    test('should load more wallpapers', () async {
      // Arrange
      final page1Wallpapers = [testWallpapers[0]];
      final page2Wallpapers = [
        Wallpaper(
          id: '2',
          title: 'Test 2',
          thumbnailUrl: 'thumb2.jpg',
          fullImageUrl: 'full2.jpg',
          hero: 'Hero 2',
        ),
      ];
      
      when(() => mockGetWallpapers(page: 1))
          .thenAnswer((_) async => page1Wallpapers);
      when(() => mockGetWallpapers(page: 2))
          .thenAnswer((_) async => page2Wallpapers);

      // Act
      await provider.fetchWallpapers();
      await provider.loadMore();

      // Assert
      expect(provider.wallpapers.length, equals(2));
      expect(provider.wallpapers.first.id, equals('1'));
      expect(provider.wallpapers.last.id, equals('2'));
      verify(() => mockGetWallpapers(page: 1)).called(1);
      verify(() => mockGetWallpapers(page: 2)).called(1);
    });

    test('should not load more when already loading', () async {
      // Arrange
      when(() => mockGetWallpapers(page: 1))
          .thenAnswer((_) async => testWallpapers);

      // Act
      provider.fetchWallpapers(); // Don't await
      await provider.loadMore(); // Try to load more immediately

      // Assert - loadMore should return early
      verify(() => mockGetWallpapers(page: 1)).called(1);
      verifyNever(() => mockGetWallpapers(page: 2));
    });

    test('should clear error when clearError is called', () async {
      // Arrange
      when(() => mockGetWallpapers(page: 1))
          .thenThrow(NetworkException('Error', code: 'ERROR'));
      await provider.fetchWallpapers();
      expect(provider.error, isNotNull);

      // Act
      provider.clearError();

      // Assert
      expect(provider.error, isNull);
    });
  });
}
```

---

## 8. Network Request Testing

### 8.1 Testing with http_mock_adapter

**File: `test/unit/data/data_sources/wallpaper_remote_data_source_test.dart`**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:download_manager_demo/data/data_sources/pexels_api_client.dart';
import 'package:download_manager_demo/data/data_sources/wallpaper_remote_data_source.dart';
import 'package:download_manager_demo/core/errors/exceptions.dart';

void main() {
  late WallpaperRemoteDataSourceImpl dataSource;
  late Dio dio;
  late DioAdapter dioAdapter;

  setUp(() {
    dio = Dio();
    dioAdapter = DioAdapter(dio: dio);
    final apiClient = PexelsApiClient(dio);
    dataSource = WallpaperRemoteDataSourceImpl(apiClient);
  });

  group('WallpaperRemoteDataSourceImpl', () {
    test('should return wallpapers when API call succeeds', () async {
      // Arrange - Mock successful response
      final mockResponse = {
        'photos': [
          {
            'id': 123,
            'alt': 'Test Photo',
            'photographer': 'Test Photographer',
            'src': {
              'medium': 'https://example.com/medium.jpg',
              'original': 'https://example.com/original.jpg',
              'small': 'https://example.com/small.jpg',
              'large': 'https://example.com/large.jpg',
              'large2x': 'https://example.com/large2x.jpg',
            }
          }
        ],
        'page': 1,
        'per_page': 15,
        'total_results': 1,
      };

      dioAdapter.onGet(
        '/v1/search',
        (server) => server.reply(200, mockResponse),
        queryParameters: {
          'query': 'wallpaper',
          'per_page': 15,
          'page': 1,
        },
      );

      // Act
      final result = await dataSource.getWallpapers(page: 1);

      // Assert
      expect(result, isNotEmpty);
      expect(result.first.id, equals('123'));
      expect(result.first.title, equals('Test Photo'));
    });

    test('should return fallback wallpapers on network error', () async {
      // Arrange - Mock network error
      dioAdapter.onGet(
        '/v1/search',
        (server) => server.reply(500, {'error': 'Server error'}),
      );

      // Act
      final result = await dataSource.getWallpapers(page: 1);

      // Assert
      expect(result, isNotEmpty);
      expect(result.first.id, startsWith('fallback_'));
    });

    test('should return fallback wallpapers on timeout', () async {
      // Arrange - Mock timeout
      dioAdapter.onGet(
        '/v1/search',
        (server) => server.timeout(),
      );

      // Act
      final result = await dataSource.getWallpapers(page: 1);

      // Assert
      expect(result, isNotEmpty);
      expect(result.first.id, startsWith('fallback_'));
    });

    test('should handle empty response', () async {
      // Arrange - Mock empty response
      final mockResponse = {
        'photos': [],
        'page': 1,
        'per_page': 15,
        'total_results': 0,
      };

      dioAdapter.onGet(
        '/v1/search',
        (server) => server.reply(200, mockResponse),
      );

      // Act
      final result = await dataSource.getWallpapers(page: 1);

      // Assert
      expect(result, isNotEmpty); // Should return fallback
      expect(result.first.id, startsWith('fallback_'));
    });
  });
}
```

### 8.2 Testing Dio Interceptors

```dart
test('should add auth header via interceptor', () async {
  // Arrange
  final dio = Dio();
  dio.interceptors.add(AuthInterceptor('test-api-key'));
  final adapter = DioAdapter(dio: dio);
  
  adapter.onGet(
    '/v1/search',
    (server) => server.reply(200, {}),
  );

  // Act
  await dio.get('/v1/search');

  // Assert - Verify request had auth header
  // (This depends on your interceptor implementation)
});
```

---

## 9. Best Practices

### 9.1 Test Naming Conventions

**✅ Good Names:**
```dart
test('should return wallpapers when API call succeeds', () {});
test('should throw NetworkException when connection fails', () {});
test('should set isLoading to true when fetching starts', () {});
test('should update wallpapers list on successful fetch', () {});
```

**❌ Bad Names:**
```dart
test('test1', () {});
test('getWallpapers', () {});
test('works', () {});
```

**Pattern:** `should [expected behavior] when [condition]`

### 9.2 Test Organization

```dart
group('ClassName', () {
  group('methodName', () {
    group('success cases', () {
      test('should return value when condition', () {});
    });
    
    group('error cases', () {
      test('should throw exception when error occurs', () {});
    });
    
    group('edge cases', () {
      test('should handle empty input', () {});
    });
  });
});
```

### 9.3 One Assertion Per Test (When Possible)

**✅ Good:**
```dart
test('should return wallpapers', () {
  expect(result, isNotEmpty);
});

test('should return correct count', () {
  expect(result.length, equals(5));
});
```

**⚠️ Acceptable (Related Assertions):**
```dart
test('should return correct wallpaper data', () {
  expect(result.first.id, equals('1'));
  expect(result.first.title, equals('Test'));
  expect(result.first.thumbnailUrl, isNotEmpty);
});
```

### 9.4 Test Independence

Each test should be independent and not rely on other tests.

**❌ Bad:**
```dart
List<Wallpaper> wallpapers = [];

test('test 1', () {
  wallpapers.add(wallpaper); // Modifies shared state
});

test('test 2', () {
  expect(wallpapers.length, equals(1)); // Depends on test 1
});
```

**✅ Good:**
```dart
test('test 1', () {
  final wallpapers = [wallpaper]; // Local state
  expect(wallpapers.length, equals(1));
});

test('test 2', () {
  final wallpapers = [wallpaper]; // Independent
  expect(wallpapers.length, equals(1));
});
```

### 9.5 Use Test Fixtures

**Create: `test/helpers/fixtures/wallpaper_fixtures.dart`**

```dart
import 'package:download_manager_demo/domain/entities/wallpaper.dart';
import 'package:download_manager_demo/data/models/wallpaper_model.dart';

class WallpaperFixtures {
  static Wallpaper createWallpaper({
    String id = '1',
    String title = 'Test Wallpaper',
    String thumbnailUrl = 'https://example.com/thumb.jpg',
    String fullImageUrl = 'https://example.com/full.jpg',
    String hero = 'Test Hero',
  }) {
    return Wallpaper(
      id: id,
      title: title,
      thumbnailUrl: thumbnailUrl,
      fullImageUrl: fullImageUrl,
      hero: hero,
    );
  }

  static List<Wallpaper> createWallpaperList({int count = 3}) {
    return List.generate(
      count,
      (index) => createWallpaper(
        id: '${index + 1}',
        title: 'Test Wallpaper ${index + 1}',
      ),
    );
  }

  static WallpaperModel createWallpaperModel({
    String id = '1',
    String title = 'Test Wallpaper',
    String thumbnailUrl = 'https://example.com/thumb.jpg',
    String fullImageUrl = 'https://example.com/full.jpg',
    String hero = 'Test Hero',
  }) {
    return WallpaperModel(
      id: id,
      title: title,
      thumbnailUrl: thumbnailUrl,
      fullImageUrl: fullImageUrl,
      hero: hero,
    );
  }
}
```

**Usage:**
```dart
test('should return wallpapers', () {
  final wallpaper = WallpaperFixtures.createWallpaper();
  final wallpapers = WallpaperFixtures.createWallpaperList(count: 5);
  // Use in tests
});
```

### 9.6 Test Helpers

**Create: `test/helpers/test_helpers.dart`**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// Registers fallback values for common types
void registerFallbackValues() {
  registerFallbackValue(Uri());
  registerFallbackValue(Duration());
  registerFallbackValue(DateTime.now());
}

/// Helper to create a test Dio instance
Dio createTestDio() {
  return Dio(BaseOptions(baseUrl: 'https://api.test.com'));
}

/// Helper to wait for async operations
Future<void> waitForAsync() async {
  await Future.delayed(Duration(milliseconds: 100));
}
```

### 9.7 Coverage Goals

- **Domain Layer**: 90%+ (Business logic is critical)
- **Data Layer**: 85%+ (Data access and transformation)
- **Core Services**: 80%+ (Utilities and services)
- **Presentation**: 75%+ (UI logic)

### 9.8 Test Performance

- Keep tests fast (< 100ms per test)
- Avoid real network calls
- Avoid real file I/O
- Use mocks for external dependencies
- Run tests in parallel when possible

---

## 10. Implementation Roadmap

### Week 1: Foundation

**Day 1-2: Setup**
- [ ] Add testing dependencies to `pubspec.yaml`
- [ ] Create test directory structure
- [ ] Set up test fixtures and helpers
- [ ] Run first test to verify setup

**Day 3-4: Learn Basics**
- [ ] Write first use case test
- [ ] Learn mocking with Mocktail
- [ ] Understand AAA pattern
- [ ] Practice with simple tests

**Day 5-7: Domain Layer**
- [ ] Test all use cases
- [ ] Test entities
- [ ] Achieve 90%+ coverage in domain

### Week 2: Data Layer

**Day 1-3: Repositories**
- [ ] Test repository implementations
- [ ] Mock data sources
- [ ] Test error propagation

**Day 4-5: Data Sources**
- [ ] Set up network mocking
- [ ] Test API clients
- [ ] Test error handling
- [ ] Test retry logic

**Day 6-7: Models**
- [ ] Test model serialization
- [ ] Test model mapping
- [ ] Test edge cases

### Week 3: Core Services

**Day 1-2: Download Service**
- [ ] Test download functionality
- [ ] Mock Dio and file operations
- [ ] Test error handling
- [ ] Test permission handling

**Day 3-4: Cache Service**
- [ ] Test caching logic
- [ ] Test cache invalidation
- [ ] Test preloading

**Day 5-6: Utilities**
- [ ] Test NetworkCallHandler
- [ ] Test error mappers
- [ ] Test result pattern

**Day 7: Review**
- [ ] Run full test suite
- [ ] Check coverage
- [ ] Fix any issues

### Week 4: Presentation Layer

**Day 1-3: Providers**
- [ ] Test WallpaperProvider
- [ ] Test DownloadProvider
- [ ] Test CacheProvider
- [ ] Test state transitions
- [ ] Test error handling

**Day 4-5: Edge Cases**
- [ ] Test empty states
- [ ] Test loading states
- [ ] Test error states
- [ ] Test pagination

**Day 6-7: Integration**
- [ ] Run all tests together
- [ ] Achieve target coverage
- [ ] Document test patterns
- [ ] Create test guidelines

### Week 5: Polish and Documentation

**Day 1-2: Coverage**
- [ ] Review coverage report
- [ ] Add missing tests
- [ ] Aim for 80%+ overall coverage

**Day 3-4: Refactoring**
- [ ] Refactor tests for clarity
- [ ] Remove duplicate code
- [ ] Improve test helpers

**Day 5-7: Documentation**
- [ ] Document test patterns
- [ ] Create test examples
- [ ] Write testing guidelines
- [ ] Share with team

---

## 11. Common Pitfalls and Solutions

### 11.1 Testing Implementation Instead of Behavior

**❌ Bad:**
```dart
test('should call repository.getWallpapers', () {
  verify(() => repository.getWallpapers()).called(1);
  // Testing HOW it works, not WHAT it does
});
```

**✅ Good:**
```dart
test('should return wallpapers', () {
  final result = await useCase.call();
  expect(result, isNotEmpty);
  // Testing WHAT it does
});
```

### 11.2 Over-Mocking

**❌ Bad:**
```dart
// Mocking everything, even simple value objects
final mockWallpaper = MockWallpaper();
when(() => mockWallpaper.id).thenReturn('1');
```

**✅ Good:**
```dart
// Use real objects when possible
final wallpaper = WallpaperFixtures.createWallpaper(id: '1');
```

### 11.3 Testing Framework Code

**❌ Bad:**
```dart
test('should call notifyListeners', () {
  // Testing framework behavior, not your code
});
```

**✅ Good:**
```dart
test('should update state and notify listeners', () {
  // Test the observable behavior
  expect(provider.wallpapers, isNotEmpty);
});
```

### 11.4 Ignoring Edge Cases

**❌ Bad:**
```dart
test('should return wallpapers', () {
  // Only tests happy path
});
```

**✅ Good:**
```dart
test('should return wallpapers', () {});
test('should handle empty response', () {});
test('should handle network error', () {});
test('should handle null values', () {});
```

### 11.5 Not Cleaning Up

**❌ Bad:**
```dart
test('test 1', () {
  // Creates global state
  GlobalService.instance.setValue('test');
});

test('test 2', () {
  // May be affected by test 1
});
```

**✅ Good:**
```dart
tearDown(() {
  // Clean up after each test
  GlobalService.instance.reset();
});
```

### 11.6 Flaky Tests

**Causes:**
- Time-dependent code
- Random values
- Shared state
- Async timing issues

**Solutions:**
- Use `fake_async` for time-dependent code
- Mock random number generators
- Ensure test independence
- Use proper async/await

---

## 12. Testing Checklist

### Code Readiness Checklist

Before writing tests, ensure your code is testable:

- [ ] Dependencies are injected via constructor
- [ ] No static dependencies (except utilities)
- [ ] Depend on interfaces, not implementations
- [ ] Each class has single responsibility
- [ ] Functions are pure when possible
- [ ] Error handling is explicit
- [ ] No hidden side effects
- [ ] Easy to create test doubles

### Test Quality Checklist

For each test:

- [ ] Test has descriptive name
- [ ] Test follows AAA pattern
- [ ] Test is independent
- [ ] Test is fast (< 100ms)
- [ ] Test is deterministic
- [ ] Test covers one behavior
- [ ] Test uses appropriate matchers
- [ ] Test verifies both success and failure
- [ ] Test includes edge cases
- [ ] Test is readable and maintainable

### Coverage Checklist

- [ ] Domain layer: 90%+
- [ ] Data layer: 85%+
- [ ] Core services: 80%+
- [ ] Presentation: 75%+
- [ ] Overall: 80%+
- [ ] Critical paths: 100%

### Maintenance Checklist

- [ ] Tests run in CI/CD
- [ ] Tests are updated with code changes
- [ ] Test documentation is current
- [ ] Test helpers are reusable
- [ ] Test fixtures are maintained
- [ ] Coverage reports are reviewed regularly

---

## 13. Running Tests

### Basic Commands

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/unit/domain/use_cases/get_wallpapers_test.dart

# Run tests matching a pattern
flutter test --name "GetWallpapers"

# Run tests in a specific directory
flutter test test/unit/domain/

# Run with coverage
flutter test --coverage

# Watch mode (auto-rerun on changes)
flutter test --watch

# Run tests in verbose mode
flutter test --verbose
```

### Coverage Commands

```bash
# Generate coverage
flutter test --coverage

# View coverage (requires lcov)
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html

# Check coverage percentage
lcov --summary coverage/lcov.info
```

### CI/CD Integration

```yaml
# Example GitHub Actions
- name: Run tests
  run: flutter test --coverage

- name: Upload coverage
  uses: codecov/codecov-action@v3
  with:
    files: ./coverage/lcov.info
```

---

## 14. Advanced Topics

### 14.1 Testing Streams

```dart
test('should emit values in order', () async {
  final stream = Stream.fromIterable([1, 2, 3]);
  
  expect(stream, emitsInOrder([1, 2, 3]));
  expect(stream, emitsDone);
});

test('should emit error', () async {
  final stream = Stream.error(Exception('Error'));
  
  expect(stream, emitsError(isA<Exception>()));
});
```

### 14.2 Testing Time-Dependent Code

```dart
import 'package:fake_async/fake_async.dart';

test('should timeout after 5 seconds', () {
  fakeAsync((async) {
    var completed = false;
    
    Future.delayed(Duration(seconds: 5), () {
      completed = true;
    });
    
    expect(completed, isFalse);
    async.elapse(Duration(seconds: 5));
    expect(completed, isTrue);
  });
});
```

### 14.3 Testing Error Scenarios

```dart
test('should handle all error types', () {
  final errors = [
    NetworkException('Network error', code: 'NETWORK'),
    ServerException('Server error', code: 'SERVER', statusCode: 500),
    TimeoutException('Timeout', code: 'TIMEOUT'),
  ];
  
  for (final error in errors) {
    expect(() => throw error, throwsA(isA<AppException>()));
  }
});
```

### 14.4 Parameterized Tests

```dart
group('parameterized tests', () {
  final testCases = [
    [1, 2, 3],
    [2, 3, 5],
    [5, 5, 10],
  ];
  
  for (final testCase in testCases) {
    test('${testCase[0]} + ${testCase[1]} = ${testCase[2]}', () {
      expect(testCase[0] + testCase[1], equals(testCase[2]));
    });
  }
});
```