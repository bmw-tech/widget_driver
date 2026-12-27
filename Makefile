.DEFAULT_GOAL    := help

publish: ## publish all projects to pub.dev
	bash scripts/run-publish.sh

example_run_build_runner: ## Generate code for the example app inside the widget_driver folder.
	dart run melos run build_runner:example
	make format

clean: ## Clean all the cache and dependencies from dart modules.
	@if [ -f .dart_tool/package_config.json ]; then dart run melos clean; else bash scripts/run-clean.sh; fi

install: ## Fetch all dependencies for all packages in the workspace
	flutter pub get

format: ## Format all Dart files in the project with the line length set to 120
	dart run melos run format

lint: ## Run flutter analyze and dart format check in all projects
	dart run melos run analyze
	dart run melos run format:check

test: ## Run all tests in all projects
	dart run melos run test

build_ios: install ## Run the iOS build of the example app (located inside `widget_driver/example`) without deploying to any device
	bash scripts/run-ios-build.sh

build_android: install ## Run the Android build of the example app (located inside `widget_driver/example`) without deploying to any device
	bash scripts/run-android-build.sh

build_macos: install ## Run the macOS build of the example app (located inside `widget_driver/example`) without deploying to any device
	bash scripts/run-macos-build.sh

build_web: install ## Run the web build of the example app (located inside `widget_driver/example`) without deploying to any device
	bash scripts/run-web-build.sh
watch: install ## Starts the example app and performs the hot reload in case of any change
	bash scripts/run-and-watch.sh

quality: clean install lint test ## Run only linter and tests

build: install build_ios build_android build_macos build_web ## Build the example Android, iOS, macOS, and web apps from the widget_driver package

all: clean install lint test build_ios build_android build_macos build_web ## Run all steps including building the Android, iOS, macOS, and web

help: ## Show all commands
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'
