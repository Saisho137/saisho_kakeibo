# Developer workflow. Run `make help` to list targets.
ENV ?= dev
MIN_COVERAGE ?= 80
APP_VERSION := $(shell sed -n 's/^version: \([^+]*\).*/\1/p' pubspec.yaml)

.DEFAULT_GOAL := help
.PHONY: help setup get gen gen-watch db-schema l10n run format format-check lint fix test coverage coverage-check build build-release build-apk check clean

help: ## List available targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}'

setup: get ## First-time setup: dependencies and git hooks
	git config core.hooksPath .githooks
	@echo "Git hooks enabled from .githooks/"

get: ## Install dependencies
	flutter pub get

gen: ## Run code generation (drift, freezed)
	dart run build_runner build --delete-conflicting-outputs

gen-watch: ## Run code generation in watch mode
	dart run build_runner watch --delete-conflicting-outputs

db-schema: ## Export the drift schema and regenerate migration test helpers
	dart run drift_dev make-migrations
	dart run drift_dev schema generate drift_schemas/app_database/ test/drift/app_database/generated/

l10n: ## Generate localizations from ARB files
	flutter gen-l10n

run: ## Run the app (ENV=dev|prod)
	flutter run --dart-define-from-file=env/$(ENV).json

format: ## Format all Dart code
	dart format lib test tool

format-check: ## Fail if any Dart file is not formatted
	dart format --output=none --set-exit-if-changed lib test tool

lint: ## Static analysis (fails on infos too)
	flutter analyze --fatal-infos

fix: ## Apply automated lint fixes
	dart fix --apply

test: ## Run unit and widget tests
	flutter test

coverage: ## Run tests with coverage (coverage/lcov.info)
	flutter test --coverage

coverage-check: coverage ## Fail if line coverage < MIN_COVERAGE (default 80)
	dart run tool/check_coverage.dart $(MIN_COVERAGE)

build: ## Build a debug APK (ENV=dev|prod)
	flutter build apk --debug --dart-define-from-file=env/$(ENV).json

build-release: ## Build a release App Bundle (ENV=prod by default)
	flutter build appbundle --release --dart-define-from-file=env/$(or $(filter-out dev,$(ENV)),prod).json

build-apk: ## Build the signed release APKs (arm64 + universal) into build/release (needs android/key.properties)
	@test -f android/key.properties || { echo "android/key.properties missing: the APKs would be signed with the debug key"; exit 1; }
	flutter build apk --release --split-per-abi --dart-define-from-file=env/$(or $(filter-out dev,$(ENV)),prod).json
	flutter build apk --release --dart-define-from-file=env/$(or $(filter-out dev,$(ENV)),prod).json
	rm -rf build/release && mkdir -p build/release
	cp build/app/outputs/flutter-apk/app-arm64-v8a-release.apk build/release/kakeibo-$(APP_VERSION)-arm64-v8a.apk
	cp build/app/outputs/flutter-apk/app-release.apk build/release/kakeibo-$(APP_VERSION)-universal.apk
	@ls -lh build/release

check: format-check lint coverage-check build ## Full quality gate (pre-push and CI)

clean: ## Remove build artifacts
	flutter clean
