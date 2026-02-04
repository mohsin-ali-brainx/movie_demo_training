# Flutter Unit Testing - Visual Learning Path

## 🗺️ Your 8-Week Journey to Master Unit Testing

```
Week 1-2: Foundations
├── Day 1-2: Test Basics
│   ├── Understanding test() and group()
│   ├── Learning expect() and matchers
│   └── Writing first test
│
├── Day 3-4: Pure Functions
│   ├── Testing calculations
│   ├── Testing string operations
│   └── Testing data transformations
│
└── Day 5-7: Classes & Methods
    ├── Testing class instantiation
    ├── Testing method returns
    └── Testing state changes

Week 3-4: Mocking & Dependencies
├── Week 3: Introduction to Mocking
│   ├── Why mock dependencies?
│   ├── Installing mockito/mocktail
│   ├── Creating first mock
│   └── Understanding stubs
│
└── Week 4: Advanced Mocking
    ├── Mocking HTTP requests
    ├── Mocking databases
    ├── Mocking file operations
    └── Testing async operations

Week 5-6: Testing Architecture
├── Week 5: Domain Layer
│   ├── Testing Use Cases ✅ (Example provided)
│   ├── Testing Entities
│   └── Testing Repository Interfaces
│
└── Week 6: Data Layer
    ├── Testing Repository Implementations
    ├── Testing Data Sources
    └── Testing Model Conversions

Week 7-8: Advanced Topics
├── Week 7: Services & Business Logic
│   ├── Testing DownloadService
│   ├── Testing ImageCacheService
    └── Testing error handling
│
└── Week 8: State Management
    ├── Testing Providers
    ├── Testing state changes
    └── Achieving 80%+ coverage
```

---

## 📋 Testing Options Comparison

### 1. **mockito** vs **mocktail**

| Feature | mockito | mocktail |
|---------|---------|----------|
| Code Generation | ✅ Required | ❌ Not needed |
| Setup Complexity | Medium | Low |
| Null Safety | Good | Excellent |
| Learning Curve | Steeper | Easier |
| **Recommendation** | For complex projects | **For beginners** ✅ |

**Our Choice**: We'll use **mocktail** in examples (easier to start)

### 2. **Unit Tests** vs **Widget Tests** vs **Integration Tests**

| Type | Speed | Scope | Use Case |
|------|-------|-------|----------|
| **Unit Tests** | ⚡⚡⚡ Fast | Single function/class | Business logic, services |
| **Widget Tests** | ⚡⚡ Medium | Single widget | UI components |
| **Integration Tests** | ⚡ Slow | Full app flow | End-to-end scenarios |

**Focus**: Unit Tests (this guide)

---

## 🎯 Testing Your Project Structure

Based on your current architecture:

```
lib/
├── domain/
│   ├── entities/          → Test: Value equality, properties
│   ├── repositories/      → Test: Interface contracts
│   └── use_cases/        → Test: Business logic ✅ (Example provided)
│
├── data/
│   ├── data_sources/      → Test: API calls, data fetching
│   ├── models/            → Test: JSON serialization
│   └── repositories/      → Test: Data transformation
│
└── core/
    └── services/          → Test: Business logic, error handling
```

### Priority Order for Testing:

1. **High Priority** (Start Here)
   - ✅ Use Cases (`GetWallpapers`)
   - ✅ Services (`DownloadService`, `ImageCacheService`)
   - ✅ Repositories

2. **Medium Priority**
   - Data Sources
   - Models (JSON conversion)
   - State Management (Providers)

3. **Low Priority**
   - Entities (usually simple data classes)
   - UI Components (use Widget Tests)

---

## 📚 Learning Resources Order

### 1. Start Here
- [ ] Read `TESTING_QUICK_START.md` (Quick reference)
- [ ] Run the example test: `test/domain/use_cases/get_wallpapers_test.dart`
- [ ] Modify the example to understand how it works

### 2. Deep Dive
- [ ] Read `UNIT_TESTING_ROADMAP.md` (Complete guide)
- [ ] Follow the 8-week roadmap
- [ ] Practice with your own code

### 3. Advanced Topics
- [ ] Flutter Testing Documentation
- [ ] Mockito/Mocktail documentation
- [ ] Testing best practices articles

---

## 🛠️ Tools & Commands Cheat Sheet

### Installation
```bash
flutter pub get
```

### Running Tests
```bash
# All tests
flutter test

# Specific file
flutter test test/domain/use_cases/get_wallpapers_test.dart

# With coverage
flutter test --coverage

# Watch mode (auto-run on changes)
flutter test --watch
```

### Code Generation (if using mockito)
```bash
# Generate mocks
flutter pub run build_runner build

# Watch mode (auto-generate on changes)
flutter pub run build_runner watch
```

### Coverage Reports
```bash
# Generate HTML report
genhtml coverage/lcov.info -o coverage/html

# Open report
open coverage/html/index.html  # macOS
start coverage/html/index.html # Windows
```

---

## ✅ Weekly Milestones

### Week 1-2 Milestone
- [ ] Write 5+ simple function tests
- [ ] Understand test structure
- [ ] Know common matchers

### Week 3-4 Milestone
- [ ] Create first mock
- [ ] Test a class with dependencies
- [ ] Understand async testing

### Week 5-6 Milestone
- [ ] Test a use case (like `GetWallpapers`)
- [ ] Test a repository
- [ ] Test error scenarios

### Week 7-8 Milestone
- [ ] Test a service
- [ ] Achieve 60%+ code coverage
- [ ] Write tests for critical paths

---

## 🎓 Practice Exercises

### Exercise 1: Test a Simple Calculator
```dart
// Create: lib/utils/calculator.dart
class Calculator {
  int add(int a, int b) => a + b;
  int multiply(int a, int b) => a * b;
}

// Test: test/utils/calculator_test.dart
// Write tests for add() and multiply()
```

### Exercise 2: Test a Validator
```dart
// Create: lib/utils/email_validator.dart
class EmailValidator {
  bool isValid(String email) {
    // Add validation logic
  }
}

// Test: test/utils/email_validator_test.dart
// Test valid emails, invalid emails, edge cases
```

### Exercise 3: Test Your Use Case
- [ ] Copy `test/domain/use_cases/get_wallpapers_test.dart`
- [ ] Modify it to test different scenarios
- [ ] Add more test cases

### Exercise 4: Test a Repository
- [ ] Create test for `WallpaperRepositoryImpl`
- [ ] Mock `WallpaperRemoteDataSource`
- [ ] Test success and error cases

---

## 🚨 Common Mistakes to Avoid

1. ❌ **Testing implementation details**
   - ✅ Test behavior, not how it's implemented

2. ❌ **Not mocking dependencies**
   - ✅ Always mock external dependencies

3. ❌ **Testing framework code**
   - ✅ Test your code, not Flutter's code

4. ❌ **One giant test**
   - ✅ Break into multiple focused tests

5. ❌ **Not testing error cases**
   - ✅ Test both success and failure paths

---

## 📊 Progress Tracker

### Week 1-2: Foundations
- [ ] Day 1: Read quick start guide
- [ ] Day 2: Write first test
- [ ] Day 3: Test pure functions
- [ ] Day 4: Test classes
- [ ] Day 5: Review and practice

### Week 3-4: Mocking
- [ ] Day 1: Install mocktail
- [ ] Day 2: Create first mock
- [ ] Day 3: Mock HTTP calls
- [ ] Day 4: Test async code
- [ ] Day 5: Review and practice

### Week 5-6: Architecture
- [ ] Day 1: Test use cases
- [ ] Day 2: Test repositories
- [ ] Day 3: Test data sources
- [ ] Day 4: Test models
- [ ] Day 5: Review and practice

### Week 7-8: Advanced
- [ ] Day 1: Test services
- [ ] Day 2: Test error handling
- [ ] Day 3: Achieve coverage goals
- [ ] Day 4: Refactor tests
- [ ] Day 5: Review and practice

---

## 🎯 Success Criteria

You'll know you've mastered unit testing when you can:

- ✅ Write tests for any function/class
- ✅ Mock dependencies confidently
- ✅ Test async operations
- ✅ Handle error scenarios
- ✅ Achieve 80%+ coverage on business logic
- ✅ Refactor code with confidence (tests catch bugs)

---

## 📞 Next Steps

1. **Today**: 
   - [ ] Install dependencies: `flutter pub get`
   - [ ] Run example test: `flutter test test/domain/use_cases/get_wallpapers_test.dart`
   - [ ] Read `TESTING_QUICK_START.md`

2. **This Week**:
   - [ ] Write 3-5 simple tests
   - [ ] Practice with mocktail
   - [ ] Test one use case

3. **This Month**:
   - [ ] Follow the 8-week roadmap
   - [ ] Test all use cases
   - [ ] Achieve 60%+ coverage

---

**Remember**: Testing is a skill that improves with practice. Start small, be consistent, and gradually expand your test coverage! 🚀

