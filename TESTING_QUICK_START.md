# Unit Testing Quick Start Guide

## 🚀 Getting Started

### Step 1: Install Dependencies

Run this command to install all testing packages:

```bash
flutter pub get
```

### Step 2: Run Your First Test

```bash
# Run all tests
flutter test

# Run a specific test file
flutter test test/domain/use_cases/get_wallpapers_test.dart

# Run tests with coverage
flutter test --coverage
```

### Step 3: Generate Coverage Report (Optional)

```bash
# Install lcov (macOS)
brew install lcov

# Generate HTML coverage report
genhtml coverage/lcov.info -o coverage/html

# Open the report
open coverage/html/index.html
```

---

## 📝 Creating Your First Test

### Example: Testing a Simple Function

Create a file `test/utils/calculator_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';

// Simple function to test
int add(int a, int b) => a + b;

void main() {
  group('Calculator', () {
    test('add should return sum of two numbers', () {
      expect(add(2, 3), equals(5));
      expect(add(-1, 1), equals(0));
      expect(add(0, 0), equals(0));
    });
  });
}
```

### Example: Testing with Mocks (Using Mocktail)

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// Your class to test
class UserService {
  final UserRepository repository;
  UserService(this.repository);
  
  Future<String> getUserName(String id) async {
    final user = await repository.getUser(id);
    return user.name;
  }
}

// Repository interface
abstract class UserRepository {
  Future<User> getUser(String id);
}

class User {
  final String name;
  User(this.name);
}

// Create mock
class MockUserRepository extends Mock implements UserRepository {}

void main() {
  late UserService service;
  late MockUserRepository mockRepository;

  setUp(() {
    mockRepository = MockUserRepository();
    service = UserService(mockRepository);
  });

  test('should return user name from repository', () async {
    // Arrange
    when(() => mockRepository.getUser('123'))
        .thenAnswer((_) async => User('John Doe'));

    // Act
    final result = await service.getUserName('123');

    // Assert
    expect(result, equals('John Doe'));
    verify(() => mockRepository.getUser('123')).called(1);
  });
}
```

---

## 🎯 Testing Checklist

### Basic Tests
- [ ] Test happy path (successful execution)
- [ ] Test error cases
- [ ] Test edge cases (empty, null, boundary values)
- [ ] Test with different input values

### Mocking
- [ ] Mock external dependencies
- [ ] Verify method calls
- [ ] Test different mock responses

### Best Practices
- [ ] Use descriptive test names
- [ ] Follow AAA pattern (Arrange-Act-Assert)
- [ ] Keep tests independent
- [ ] One assertion per test (when possible)

---

## 📚 Common Test Patterns

### Pattern 1: Testing Async Functions

```dart
test('should handle async operations', () async {
  when(() => mockRepo.getData())
      .thenAnswer((_) async {
    await Future.delayed(Duration(milliseconds: 100));
    return testData;
  });

  final result = await service.getData();
  expect(result, equals(testData));
});
```

### Pattern 2: Testing Error Handling

```dart
test('should throw exception on error', () async {
  when(() => mockRepo.getData())
      .thenThrow(Exception('Network error'));

  expect(
    () => service.getData(),
    throwsA(isA<Exception>()),
  );
});
```

### Pattern 3: Testing with Parameters

```dart
test('should call repository with correct parameters', () async {
  when(() => mockRepo.getData(page: 1))
      .thenAnswer((_) async => testData);

  await service.getData(page: 1);

  verify(() => mockRepo.getData(page: 1)).called(1);
});
```

### Pattern 4: Testing Multiple Calls

```dart
test('should handle multiple calls', () async {
  when(() => mockRepo.getData())
      .thenAnswer((_) async => testData);

  await service.getData();
  await service.getData();

  verify(() => mockRepo.getData()).called(2);
});
```

---

## 🔧 Using Mockito (Alternative to Mocktail)

If you prefer Mockito, you need to generate mocks:

### Step 1: Create test file with annotations

```dart
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

@GenerateMocks([UserRepository])
import 'user_service_test.mocks.dart';

void main() {
  // Use MockUserRepository from generated file
  final mockRepo = MockUserRepository();
}
```

### Step 2: Generate mocks

```bash
flutter pub run build_runner build
```

### Step 3: Use generated mocks

```dart
import 'user_service_test.mocks.dart';

void main() {
  final mockRepo = MockUserRepository();
  
  when(mockRepo.getUser(any))
      .thenAnswer((_) async => User('John'));
}
```

---

## 📊 Test Coverage Goals

- **Business Logic**: 80-100% coverage
- **Services**: 70-90% coverage
- **Repositories**: 70-90% coverage
- **Use Cases**: 90-100% coverage
- **UI/Widgets**: 50-70% coverage (use widget tests)

---

## 🐛 Common Issues & Solutions

### Issue 1: "Mock not working"
**Solution**: Make sure you're using `when()` before calling the method, and `verify()` after.

### Issue 2: "Async test failing"
**Solution**: Make sure to use `async`/`await` in your test function.

### Issue 3: "Cannot find mock class"
**Solution**: 
- For Mocktail: Make sure you extend `Mock` and implement the interface
- For Mockito: Run `flutter pub run build_runner build`

---

## 📖 Next Steps

1. ✅ Read the full [UNIT_TESTING_ROADMAP.md](./UNIT_TESTING_ROADMAP.md)
2. ✅ Start with simple function tests
3. ✅ Practice with the example test file
4. ✅ Write tests for your use cases
5. ✅ Gradually expand to services and repositories

---

## 💡 Pro Tips

1. **Start Simple**: Begin with testing pure functions
2. **Test Behavior, Not Implementation**: Focus on what the code does, not how
3. **Use Meaningful Names**: Test names should describe what they test
4. **Keep Tests Fast**: Unit tests should run in milliseconds
5. **Test Edge Cases**: Don't just test the happy path

---

**Happy Testing! 🎉**

