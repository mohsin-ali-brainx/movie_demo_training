# Flutter Unit Testing - Complete Roadmap & Guide

## 📚 Table of Contents
1. [Introduction to Unit Testing](#introduction)
2. [Testing Options in Flutter](#testing-options)
3. [Learning Roadmap](#learning-roadmap)
4. [Testing Frameworks & Tools](#testing-frameworks)
5. [Practical Examples](#practical-examples)
6. [Best Practices](#best-practices)
7. [Testing Patterns](#testing-patterns)
8. [Resources](#resources)

---

## 🎯 Introduction to Unit Testing {#introduction}

### What is Unit Testing?
Unit testing is the practice of testing individual units of code (functions, methods, classes) in isolation to ensure they work correctly. A unit is the smallest testable part of an application.

### Why Unit Testing?
- ✅ **Early Bug Detection**: Catch bugs before they reach production
- ✅ **Documentation**: Tests serve as living documentation
- ✅ **Refactoring Confidence**: Safely refactor code knowing tests will catch regressions
- ✅ **Design Improvement**: Writing tests often reveals design flaws
- ✅ **Regression Prevention**: Prevent old bugs from reappearing

### What to Test in Flutter?
- **Business Logic**: Use cases, services, utilities
- **Data Layer**: Repositories, data sources, models
- **Domain Layer**: Entities, value objects
- **State Management**: Providers, blocs, view models
- **Pure Functions**: Functions with no side effects

### What NOT to Test?
- ❌ UI Widgets (use Widget Tests instead)
- ❌ Platform-specific code (use Integration Tests)
- ❌ Third-party packages
- ❌ Framework code

---

## 🛠️ Testing Options in Flutter {#testing-options}

Flutter provides three main types of testing:

### 1. **Unit Tests** (This Guide Focus)
- Test individual functions, methods, or classes
- Fast execution
- No Flutter framework required
- Use: `flutter_test` package (built-in)

### 2. **Widget Tests**
- Test individual widgets in isolation
- Render widgets and test interactions
- Use: `flutter_test` package with `WidgetTester`

### 3. **Integration Tests**
- Test complete user flows
- Test on real devices/emulators
- Use: `integration_test` package

### Additional Testing Tools:
- **Golden Tests**: Visual regression testing
- **Performance Tests**: Benchmark widget performance
- **Test Coverage**: Measure code coverage

---

## 📖 Learning Roadmap {#learning-roadmap}

### **Phase 1: Foundations (Week 1-2)**

#### Day 1-2: Understanding the Basics
- [ ] Learn Dart testing fundamentals
- [ ] Understand `test()` vs `group()`
- [ ] Learn about `expect()` and matchers
- [ ] Practice with simple functions

**Topics:**
- Test structure: `test()`, `group()`, `setUp()`, `tearDown()`
- Assertions: `expect()`, matchers (`equals`, `isTrue`, `isNull`, etc.)
- Test organization

#### Day 3-4: Testing Pure Functions
- [ ] Test mathematical functions
- [ ] Test string manipulation
- [ ] Test data transformations
- [ ] Test validation logic

**Example:**
```dart
// Function to test
int add(int a, int b) => a + b;

// Test
test('add should return sum of two numbers', () {
  expect(add(2, 3), equals(5));
  expect(add(-1, 1), equals(0));
});
```

#### Day 5-7: Testing Classes & Methods
- [ ] Test class instantiation
- [ ] Test method return values
- [ ] Test state changes
- [ ] Test error handling

### **Phase 2: Mocking & Dependencies (Week 3-4)**

#### Week 3: Understanding Dependencies
- [ ] Learn about dependency injection
- [ ] Understand why we mock dependencies
- [ ] Learn about `mockito` package
- [ ] Practice creating mocks

**Key Concepts:**
- **Dependency Injection**: Passing dependencies as parameters
- **Mocks**: Fake objects that simulate real dependencies
- **Stubs**: Predefined responses from mocks

#### Week 4: Advanced Mocking
- [ ] Mock HTTP requests
- [ ] Mock database operations
- [ ] Mock file system operations
- [ ] Test async operations

### **Phase 3: Testing Your Architecture (Week 5-6)**

#### Week 5: Testing Domain Layer
- [ ] Test Use Cases
- [ ] Test Entities
- [ ] Test Repository Interfaces

#### Week 6: Testing Data Layer
- [ ] Test Repository Implementations
- [ ] Test Data Sources
- [ ] Test Model Conversions

### **Phase 4: Advanced Topics (Week 7-8)**

#### Week 7: Testing Services
- [ ] Test business logic services
- [ ] Test async services
- [ ] Test error handling

#### Week 8: Testing State Management
- [ ] Test Providers (Provider package)
- [ ] Test State changes
- [ ] Test side effects

---

## 🔧 Testing Frameworks & Tools {#testing-frameworks}

### 1. **flutter_test** (Built-in)
```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
```
- Default testing framework
- Includes matchers, test utilities
- No additional setup needed

### 2. **mockito** (Most Popular)
```yaml
dev_dependencies:
  mockito: ^5.4.4
  build_runner: ^2.4.7
```
- Generate mocks automatically
- Easy to use
- Requires code generation

**Setup:**
```bash
flutter pub add --dev mockito build_runner
```

### 3. **mocktail** (Alternative to mockito)
```yaml
dev_dependencies:
  mocktail: ^1.0.1
```
- No code generation needed
- Null-safe by default
- Simpler API

### 4. **fake_async** (For Time-based Tests)
```yaml
dev_dependencies:
  fake_async: ^1.3.1
```
- Test time-dependent code
- Control time in tests

### 5. **test_coverage** (Coverage Reports)
```yaml
dev_dependencies:
  test_coverage: ^0.5.0
```
- Generate coverage reports
- Visualize test coverage

### 6. **golden_toolkit** (Golden Tests)
```yaml
dev_dependencies:
  golden_toolkit: ^0.15.0
```
- Visual regression testing
- Compare widget snapshots

---

## 💡 Practical Examples {#practical-examples}

### Example 1: Testing a Use Case

**File: `lib/domain/use_cases/get_wallpapers.dart`**

```dart
// Test file: test/domain/use_cases/get_wallpapers_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:download_manager_demo/domain/use_cases/get_wallpapers.dart';
import 'package:download_manager_demo/domain/repositories/wallpaper_repository.dart';
import 'package:download_manager_demo/domain/entities/wallpaper.dart';

// Generate mocks
@GenerateMocks([WallpaperRepository])
import 'get_wallpapers_test.mocks.dart';

void main() {
  late GetWallpapers useCase;
  late MockWallpaperRepository mockRepository;

  setUp(() {
    mockRepository = MockWallpaperRepository();
    useCase = GetWallpapers(mockRepository);
  });

  group('GetWallpapers', () {
    final tWallpapers = [
      Wallpaper(
        id: '1',
        url: 'https://example.com/image1.jpg',
        thumbnailUrl: 'https://example.com/thumb1.jpg',
      ),
      Wallpaper(
        id: '2',
        url: 'https://example.com/image2.jpg',
        thumbnailUrl: 'https://example.com/thumb2.jpg',
      ),
    ];

    test('should get wallpapers from repository', () async {
      // Arrange
      when(mockRepository.getWallpapers(page: 1))
          .thenAnswer((_) async => tWallpapers);

      // Act
      final result = await useCase.call(page: 1);

      // Assert
      expect(result, equals(tWallpapers));
      verify(mockRepository.getWallpapers(page: 1)).called(1);
    });

    test('should handle errors from repository', () async {
      // Arrange
      when(mockRepository.getWallpapers(page: 1))
          .thenThrow(Exception('Network error'));

      // Act & Assert
      expect(() => useCase.call(page: 1), throwsException);
    });
  });
}
```

### Example 2: Testing a Repository

**File: `lib/data/repositories/wallpaper_repository_impl.dart`**

```dart
// Test file: test/data/repositories/wallpaper_repository_impl_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:download_manager_demo/data/repositories/wallpaper_repository_impl.dart';
import 'package:download_manager_demo/data/data_sources/wallpaper_remote_data_source.dart';
import 'package:download_manager_demo/data/models/wallpaper_model.dart';
import 'package:download_manager_demo/domain/entities/wallpaper.dart';

@GenerateMocks([WallpaperRemoteDataSource])
import 'wallpaper_repository_impl_test.mocks.dart';

void main() {
  late WallpaperRepositoryImpl repository;
  late MockWallpaperRemoteDataSource mockDataSource;

  setUp(() {
    mockDataSource = MockWallpaperRemoteDataSource();
    repository = WallpaperRepositoryImpl(mockDataSource);
  });

  group('getWallpapers', () {
    final tModels = [
      WallpaperModel(
        id: '1',
        url: 'https://example.com/image1.jpg',
        thumbnailUrl: 'https://example.com/thumb1.jpg',
      ),
    ];

    test('should return wallpapers from data source', () async {
      // Arrange
      when(mockDataSource.getWallpapers(page: 1))
          .thenAnswer((_) async => tModels);

      // Act
      final result = await repository.getWallpapers(page: 1);

      // Assert
      expect(result, isA<List<Wallpaper>>());
      expect(result.length, equals(1));
      expect(result[0].id, equals('1'));
      verify(mockDataSource.getWallpapers(page: 1)).called(1);
    });
  });
}
```

### Example 3: Testing a Service (with Mocking)

**File: `lib/core/services/download_service.dart`**

```dart
// Test file: test/core/services/download_service_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:dio/dio.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:download_manager_demo/core/services/download_service.dart';

@GenerateMocks([Dio, FlutterLocalNotificationsPlugin])
import 'download_service_test.mocks.dart';

void main() {
  late DownloadService service;
  late MockDio mockDio;
  late MockFlutterLocalNotificationsPlugin mockNotifications;

  setUp(() {
    mockDio = MockDio();
    mockNotifications = MockFlutterLocalNotificationsPlugin();
    service = DownloadService(mockDio, mockNotifications);
  });

  group('requestStoragePermission', () {
    test('should return true on non-Android platforms', () async {
      // Note: This test would need platform mocking
      // For now, we'll test the logic we can control
    });
  });

  group('showDownloadNotification', () {
    test('should show progress notification', () async {
      // Arrange
      when(mockNotifications.show(
        any,
        any,
        any,
        any,
      )).thenAnswer((_) async => {});

      // Act
      await service.showDownloadNotification(
        notificationId: 1,
        title: 'Test Image',
        progress: 50,
        maxProgress: 100,
        isComplete: false,
      );

      // Assert
      verify(mockNotifications.show(
        any,
        any,
        any,
        any,
      )).called(1);
    });

    test('should show completion notification', () async {
      // Arrange
      when(mockNotifications.show(
        any,
        any,
        any,
        any,
      )).thenAnswer((_) async => {});

      // Act
      await service.showDownloadNotification(
        notificationId: 1,
        title: 'Test Image',
        progress: 100,
        maxProgress: 100,
        isComplete: true,
        filePath: '/path/to/file.jpg',
      );

      // Assert
      verify(mockNotifications.show(
        any,
        any,
        any,
        any,
      )).called(1);
    });
  });
}
```

### Example 4: Testing with Mocktail (No Code Generation)

```dart
// Using mocktail instead of mockito
import 'package:mocktail/mocktail.dart';

class MockWallpaperRepository extends Mock implements WallpaperRepository {}

void main() {
  late GetWallpapers useCase;
  late MockWallpaperRepository mockRepository;

  setUp(() {
    mockRepository = MockWallpaperRepository();
    useCase = GetWallpapers(mockRepository);
  });

  test('should get wallpapers', () async {
    // Arrange
    when(() => mockRepository.getWallpapers(page: 1))
        .thenAnswer((_) async => tWallpapers);

    // Act
    final result = await useCase.call(page: 1);

    // Assert
    expect(result, equals(tWallpapers));
    verify(() => mockRepository.getWallpapers(page: 1)).called(1);
  });
}
```

### Example 5: Testing Async Operations

```dart
test('should handle async operations correctly', () async {
  // Arrange
  when(mockRepository.getWallpapers(page: 1))
      .thenAnswer((_) async {
    await Future.delayed(Duration(milliseconds: 100));
    return tWallpapers;
  });

  // Act
  final result = await useCase.call(page: 1);

  // Assert
  expect(result, equals(tWallpapers));
});
```

### Example 6: Testing Error Scenarios

```dart
test('should throw exception when network fails', () async {
  // Arrange
  when(mockRepository.getWallpapers(page: 1))
      .thenThrow(NetworkException('No internet'));

  // Act & Assert
  expect(
    () => useCase.call(page: 1),
    throwsA(isA<NetworkException>()),
  );
});
```

---

## ✅ Best Practices {#best-practices}

### 1. **Test Organization**
```
test/
  ├── domain/
  │   ├── entities/
  │   ├── repositories/
  │   └── use_cases/
  ├── data/
  │   ├── data_sources/
  │   ├── models/
  │   └── repositories/
  └── core/
      └── services/
```

### 2. **Naming Conventions**
- Test files: `*_test.dart`
- Mock files: `*.mocks.dart` (if using mockito)
- Descriptive test names: `should_return_wallpapers_when_repository_succeeds`

### 3. **AAA Pattern (Arrange-Act-Assert)**
```dart
test('description', () {
  // Arrange: Set up test data and mocks
  final mockRepo = MockRepository();
  when(mockRepo.getData()).thenAnswer((_) async => testData);
  
  // Act: Execute the code under test
  final result = await useCase.call();
  
  // Assert: Verify the results
  expect(result, equals(expectedResult));
});
```

### 4. **One Assertion Per Test (When Possible)**
- Each test should verify one behavior
- Makes tests easier to understand and debug

### 5. **Use setUp() and tearDown()**
```dart
setUp(() {
  // Initialize test dependencies
  mockRepository = MockRepository();
  useCase = GetWallpapers(mockRepository);
});

tearDown(() {
  // Clean up after each test
});
```

### 6. **Test Edge Cases**
- Empty lists
- Null values
- Error conditions
- Boundary values

### 7. **Keep Tests Independent**
- Tests should not depend on each other
- Each test should be able to run in isolation

### 8. **Use Meaningful Test Data**
```dart
// Good
final wallpaper = Wallpaper(
  id: 'test-id-123',
  url: 'https://example.com/test.jpg',
);

// Bad
final wallpaper = Wallpaper(
  id: '1',
  url: 'url',
);
```

---

## 🎨 Testing Patterns {#testing-patterns}

### Pattern 1: Dependency Injection
```dart
// Good: Dependencies injected
class GetWallpapers {
  final WallpaperRepository repository;
  GetWallpapers(this.repository);
}

// Bad: Hard-coded dependencies
class GetWallpapers {
  final repository = WallpaperRepositoryImpl();
}
```

### Pattern 2: Mocking External Dependencies
```dart
// Mock HTTP client
@GenerateMocks([Dio])
class MockDio extends Mock implements Dio {}

// Mock database
@GenerateMocks([Database])
class MockDatabase extends Mock implements Database {}
```

### Pattern 3: Testing State Changes
```dart
test('should update state when data is loaded', () {
  // Arrange
  final provider = WallpaperProvider(mockRepository);
  
  // Act
  provider.loadWallpapers();
  
  // Assert
  expect(provider.isLoading, isTrue);
  // Wait for async
  // expect(provider.wallpapers, isNotEmpty);
});
```

### Pattern 4: Testing Error Handling
```dart
test('should handle and log errors gracefully', () async {
  when(mockRepository.getWallpapers(any))
      .thenThrow(Exception('Error'));
  
  expect(() => useCase.call(), throwsException);
});
```

---

## 📚 Resources {#resources}

### Official Documentation
- [Flutter Testing Guide](https://docs.flutter.dev/testing)
- [Dart Testing Guide](https://dart.dev/guides/testing)
- [Mockito Package](https://pub.dev/packages/mockito)
- [Mocktail Package](https://pub.dev/packages/mocktail)

### Recommended Packages
```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  mockito: ^5.4.4
  build_runner: ^2.4.7
  mocktail: ^1.0.1  # Alternative to mockito
  fake_async: ^1.3.1  # For time-based tests
```

### Learning Path Checklist

#### Week 1-2: Basics
- [ ] Write first unit test
- [ ] Understand test structure
- [ ] Learn about matchers
- [ ] Test pure functions
- [ ] Test classes and methods

#### Week 3-4: Mocking
- [ ] Install mockito/mocktail
- [ ] Create first mock
- [ ] Mock HTTP requests
- [ ] Mock database operations
- [ ] Test async operations

#### Week 5-6: Architecture Testing
- [ ] Test use cases
- [ ] Test repositories
- [ ] Test data sources
- [ ] Test model conversions

#### Week 7-8: Advanced
- [ ] Test services
- [ ] Test state management
- [ ] Achieve 80%+ code coverage
- [ ] Write integration tests

### Running Tests

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/domain/use_cases/get_wallpapers_test.dart

# Run with coverage
flutter test --coverage

# Generate coverage report
genhtml coverage/lcov.info -o coverage/html
```

---

## 🚀 Next Steps

1. **Start Small**: Begin with testing simple functions
2. **Add Dependencies**: Install `mockito` or `mocktail`
3. **Test Your Use Cases**: Start with `GetWallpapers` use case
4. **Expand Coverage**: Gradually test more components
5. **Set Coverage Goals**: Aim for 80%+ coverage on business logic

---

## 📝 Quick Reference

### Common Matchers
```dart
expect(value, equals(5));
expect(value, isTrue);
expect(value, isFalse);
expect(value, isNull);
expect(value, isNotNull);
expect(value, isEmpty);
expect(value, isNotEmpty);
expect(value, contains('text'));
expect(value, throwsException);
expect(value, throwsA(isA<Exception>()));
```

### Mockito Common Patterns
```dart
// Stub a method
when(mock.method()).thenReturn(value);
when(mock.method()).thenAnswer((_) async => value);
when(mock.method()).thenThrow(Exception());

// Verify calls
verify(mock.method()).called(1);
verifyNever(mock.method());
verifyZeroInteractions(mock);
```

---

**Happy Testing! 🎉**

