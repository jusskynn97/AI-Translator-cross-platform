# README #

This repository stores the code for the AI Language Translator App.

---

## Note for GIT

* Please help apply GitFlow for this repository (https://danielkummer.github.io/git-flow-cheatsheet)
* Example:
  - Name for implementing features -> `feature/xxx-yyy`. Ex: `feature/implement-login-ui`
  - Name for fixing bugs -> `bugfix/xxx-yyy`. Ex: `bugfix/wrong-message-when-login`

* When creating a title for a pull request or a commit message, please ensure that both the title and message are meaningful, and include a description if necessary. Capitalize the first letter and avoid using special characters.

* Example:
  - `Implement the authentication feature`

* If the source code for multiple platforms is stored in the same repository, use the format below for the pull request title and commit message.

* Example:
  - `LP: Implement the authentication feature`
  - `System: Implement the authentication feature`
  - `Admin: Implement the authentication feature`
  - `API: Implement the authentication feature`
  - `Mobile: Implement the authentication feature`
  - `iOS: Implement the authentication feature`
  - `Android: Implement the authentication feature`
  - `Common: Update the content of the README`

---

## Getting Started

### Setup Pre-commit

To enforce code style and ensure quality before committing, we use a custom pre-commit hook.

Set up the hook (you must be in `language-translator-mobile` directory):

```bash
chmod +x ./hooks/set_up_git_hooks.sh
./hooks/set_up_git_hooks.sh
````

If you don't want to use the pre-commit hook, you can skip this step. But it is recommended to use it to ensure code quality.

---

### Setting environment

Navigate to the Flutter project directory:

```bash
cd language-translator
```

Create your local environment file before running the app:

```bash
cp .env.example .env
```

Then update `BASE_URL` in `.env` to point to your target backend.

---

### Installation

The project uses FVM (Flutter Version Management) to ensure consistent SDK versions across environments.

Make sure FVM is installed, then run:

```bash
fvm use 3.49.1
fvm flutter pub get
```

---

### Generated Files

#### build_runner

Run build_runner whenever you make changes that require code generation.

This includes models, DTOs, Retrofit APIs, or injectable classes.

```bash
# One-time generation/update
flutter pub run build_runner build --delete-conflicting-outputs

# Watch mode
flutter pub run build_runner watch --delete-conflicting-outputs
```

#### l10n
Run flutter gen-l10n after updating .arb files

```bash
flutter gen-l10n
```

---

### About DI & injectable

This project uses:

* get_it as service locator
* injectable for dependency injection

Use `@injectable` or `@LazySingleton` for:

* Datasource
* Repository implementation
* ViewModel
* Navigator

```dart
@injectable
class HomeNavigator extends BaseNavigator {
  const HomeNavigator({required super.router});
}
```

```dart
@LazySingleton(as: ProductRepository)
class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource _remoteDataSource;
}
```

---

### Running

```bash
flutter run
```

Or Press F5 in VSCode or Run > Run Without Debugging in Android Studio

---

### Build Scripts

```bash
./build_app.sh
```

Select:

* Platform: android / ios
* Build type: apk / aab / device / store

---

## Commenting Convention

Please ensure code is well-commented:

* Use `///` for documentation
* Use `//` for inline explanation

```dart
/// A utility class to handle date formatting.
class DateFormatter {
  /// Formats date as yyyy-MM-dd
  String format(DateTime date) {
    // Simple formatting logic
    return '${date.year}-${date.month}-${date.day}';
  }
}
```
