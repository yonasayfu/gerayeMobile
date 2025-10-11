# Flutter CI Job Snippet

Add the following job to `.github/workflows/ci.yml` (or create a dedicated `mobile-ci.yml`) at the Laravel repo root to run smoke checks for the Flutter app.

```yaml
  flutter_mobile:
    name: Flutter Smoke
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: gerayehealthcare-mobile-app
    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          channel: stable
          flutter-version: '3.24.3'
          cache: true

      - name: Flutter pub get
        run: flutter pub get

      - name: Generate code (build_runner)
        run: flutter pub run build_runner build --delete-conflicting-outputs

      - name: Flutter analyze
        run: flutter analyze

      - name: Flutter tests
        run: flutter test --reporter=expanded

      - name: Build debug APK
        run: flutter build apk --debug
```

> ℹ️ The sandbox session cannot write to the repository root, so apply this change manually when ready.
