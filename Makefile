# Quick commands for the Geraye Healthcare Flutter app

FLUTTER ?= flutter
DART ?= dart

.PHONY: bootstrap gen watch analyze format test lint run-android run-ios run-web build-debug build-release clean smoke

bootstrap:
	$(FLUTTER) pub get
	$(FLUTTER) pub run build_runner build --delete-conflicting-outputs

gen:
	$(FLUTTER) pub run build_runner build --delete-conflicting-outputs

watch:
	$(FLUTTER) pub run build_runner watch --delete-conflicting-outputs

analyze:
	$(FLUTTER) analyze

format:
	$(DART) format lib test

lint: analyze

test:
	$(FLUTTER) test --reporter=expanded

smoke:
	$(FLUTTER) analyze
	$(FLUTTER) test --reporter=expanded --coverage

run-android:
	$(FLUTTER) run -d android

run-ios:
	$(FLUTTER) run -d ios

run-web:
	$(FLUTTER) run -d chrome

build-debug:
	$(FLUTTER) build apk --debug

build-release:
	$(FLUTTER) build appbundle --release

clean:
	$(FLUTTER) clean
	$(DART) pub cache clean --force || true

# Legacy aliases to stay in sync with the shared playbook
mobile-bootstrap: bootstrap
mobile-run: run-android
mobile-analyze: analyze
mobile-test: test
