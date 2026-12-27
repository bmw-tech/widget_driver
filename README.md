<div align="center">
  <img src="https://github.com/bmw-tech/widget_driver/blob/master/widget_driver/doc/resources/widget_driver_logo.png?raw=true" width="180">
</div>
<br>
<div align="center">

[![check-code-quality](https://github.com/bmw-tech/widget_driver/actions/workflows/check-code-quality.yml/badge.svg?branch=master)](https://github.com/bmw-tech/widget_driver/actions/workflows/check-code-quality.yml)
[![License](https://img.shields.io/badge/license-MIT-purple.svg)](LICENSE)

</div>

`WidgetDriver` is a Flutter presentation layer framework,  
which will clean up your widget code, make your widgets more maintainable and easier to test, and removes the need to mock thousands of dependencies in your widget tests.  
Let's go driving! 🚙💨

The `WidgetDriver` framework is built up on different dart packages. The core package which contains the actual framework is the `widget_driver`. Then there are some helper packages which support with code generation and making testing easier.

Here is an overview of all the packages:

## widget_driver [![pub package](https://img.shields.io/pub/v/widget_driver.svg)](https://pub.dev/packages/widget_driver)

- [Source code](widget_driver)

The core package which provides the `WidgetDriver` framework.

Import it into your pubspec `dependencies:` section.

## widget_driver_generator [![pub package](https://img.shields.io/pub/v/widget_driver_generator.svg)](https://pub.dev/packages/widget_driver_generator)

- [Source code](widget_driver_generator)

The package providing generators to automate the creation of your `TestDrivers` and `WidgetDriverProviders`.

Import it into your pubspec `dev_dependencies:` section.

## widget_driver_annotation [![pub package](https://img.shields.io/pub/v/widget_driver_annotation.svg)](https://pub.dev/packages/widget_driver_annotation)

- [Source code](widget_driver_annotation)

The annotation package which has no dependencies.

You do not need to import this since the `widget_driver` package already imports it for you.  
But if you need/want to import it then import it into your pubspec `dependencies:` section.

## widget_driver_test [![pub package](https://img.shields.io/pub/v/widget_driver_test.svg)](https://pub.dev/packages/widget_driver_test)

- [Source code](widget_driver_test)

Contains helper classes/methods to support with:

- Testing your `DrivableWidgets`
- Testing your `WidgetDrivers`
- Mocking your `TestDrivers`

Import it into your pubspec `dev_dependencies:` section.

## example

- [Source code](widget_driver/example)

A Flutter example app showing how to set up all dependencies and how to use the WidgetDriver framework and how to test your widgets and drivers.

## Contribute

So you're thinking about supporting us and contributing to the WidgetDriver package. That's great 😀

The first step is to read our [contributing guide](CONTRIBUTING.md).

### Monorepo setup (Pub Workspaces & Melos)

This repository uses [Dart Pub Workspaces](https://dart.dev/tools/pub/workspaces) (requiring Dart SDK `>=3.6.0`) together with [Melos](https://melos.invertase.dev/) (configured in the root [`pubspec.yaml`](pubspec.yaml)) to manage all packages in a single workspace.

Local cross-package dependencies (for example `widget_driver/example` depending on `widget_driver`, `widget_driver_test`, and `widget_driver_generator`) are resolved automatically without manual `path:` overrides. Melos is included as a workspace `dev_dependency`, so no global installation is required.

#### Getting started

From the repository root, install dependencies for all packages at once:

```bash
flutter pub get
# or
make install
```

#### Running Melos scripts

You can run any workspace script defined in the root `pubspec.yaml` via `dart run melos run <script>`:

```bash
dart run melos run analyze               # Run flutter analyze in all workspace packages
dart run melos run format                # Format all Dart files (line length 120)
dart run melos run format:check          # Verify formatting across the workspace
dart run melos run test                  # Run all Dart and Flutter package tests
dart run melos run test:dart             # Run tests in pure-Dart packages only
dart run melos run test:flutter          # Run tests in Flutter library packages only
dart run melos run build_runner:example  # Run build_runner code generation for the example app
```

You can also inspect or run ad-hoc commands across packages:

```bash
dart run melos list                                         # List all workspace packages
dart run melos clean                                        # Clean build/pub artifacts across packages
dart run melos exec --scope="widget_driver" -- "flutter test" # Run a command in a specific package
```

### Helpful commands

`Makefile` file located in the repository root wraps the Melos scripts and build commands for convenience.

Following `Makefile` targets are available in the project:

```bash
all                         Run all steps including building the Android, iOS, macOS, and web
build                       Build the example Android, iOS, macOS, and web apps from the widget_driver package
build_android               Run the Android build of the example app (located inside `widget_driver/example`) without deploying to any device
build_ios                   Run the iOS build of the example app (located inside `widget_driver/example`) without deploying to any device
build_macos                 Run the macOS build of the example app (located inside `widget_driver/example`) without deploying to any device
build_web                   Run the web build of the example app (located inside `widget_driver/example`) without deploying to any device
clean                       Clean all the cache and dependencies from dart modules.
example_run_build_runner    Generate code for the example app inside the widget_driver folder.
format                      Format all Dart files in the project with the line length set to 120
help                        Show all commands
install                     Fetch all dependencies for all packages in the workspace
lint                        Run flutter analyze and dart format check in all projects
publish                     publish all projects to pub.dev
quality                     Run only linter and tests
test                        Run all tests in all projects
watch                       Starts the example app and performs the hot reload in case of any change

```

### Publish to pub.dev

To make the plugins accessible, we plan to publish them to pub.dev. The first step in this process is to create Git tags, which is required for publishing. This can be done by triggering the [create-git-tags-for-publishing.yml](.github/workflows/create-git-tags-for-publishing.yml) workflow. This action generates Git tags for all packages in the repository

The second step is to publish the tagged packages to pub.dev, which can be done by triggering the [publish-package.yml](.github/workflows/publish-package.yml) workflow.
