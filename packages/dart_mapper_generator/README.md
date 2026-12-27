# ⚙️ dart_mapper_generator

[![Pipeline](https://github.com/MyLittleSuite/dart_mapper/actions/workflows/default.yml/badge.svg?branch=master)](https://github.com/MyLittleSuite/dart_mapper/actions/workflows/default.yml?query=branch%3Amaster)
[![dart_mapper on pub.dev](https://img.shields.io/pub/v/dart_mapper?label=dart_mapper&logo=dart)](https://pub.dev/packages/dart_mapper)
[![Generator on pub.dev](https://img.shields.io/pub/v/dart_mapper_generator?label=generator&logo=dart)](https://pub.dev/packages/dart_mapper_generator)
[![Pub points](https://img.shields.io/pub/points/dart_mapper_generator)](https://pub.dev/packages/dart_mapper_generator/score)
[![Documentation](https://img.shields.io/badge/docs-docs.page-0175C2)](https://docs.page/MyLittleSuite/dart_mapper)
[![MIT license](https://img.shields.io/badge/license-MIT-2ea44f)](https://github.com/MyLittleSuite/dart_mapper/blob/master/LICENSE)

Generate concrete implementations of [dart_mapper](https://pub.dev/packages/dart_mapper) classes with [build_runner](https://pub.dev/packages/build_runner). Add this package to `dev_dependencies` and import the annotations from `dart_mapper` in your code.

## ✨ From a mapping rule to Dart

Given a `User` with an `int id` and a `String name`, declare how to read a nested API response.

```dart
@Mapper()
abstract class UserMapper {
  @Mapping(source: 'profile.display_name', target: 'name')
  User fromMap(Map<String, dynamic> data);
}
```

The generator writes this method inside `UserMapperImpl`.

```dart
@override
User fromMap(Map<String, dynamic> data) {
  return User(
    id: data['id'] as int,
    name: (data['profile'] as Map?)?['display_name'] as String,
  );
}
```

[Run the complete example and generate the reverse mapping →](https://docs.page/MyLittleSuite/dart_mapper/getting-started)

## 🛠️ Install and generate

```sh
dart pub add dart_mapper
dart pub add dev:build_runner dev:dart_mapper_generator
```

Add `part 'user_mapper.g.dart';` to `user_mapper.dart` after the imports. The builder runs automatically with `dart run build_runner build`. During development, use `dart run build_runner watch` to rebuild on save.

## 📦 Generate batch conversions in 1.2.0

Add `List<User> fromMaps(List<Map<String, dynamic>> results);` to the mapper above. The generator calls `fromMap` for every item. Put field rules on the element method.

[Collection methods](https://docs.page/MyLittleSuite/dart_mapper/guides/collections) · [Migration notes](https://docs.page/MyLittleSuite/dart_mapper/troubleshooting#upgrading-to-120)

## 🔧 Configure the builder

For ordinary Dart classes you can skip `build.yaml`. To include a generation timestamp in the class documentation, add this optional setting to your project's `build.yaml`.

```yaml
global_options:
  dart_mapper_generator:dart_mapper_generator:
    options:
      timestamp_doc: true
```

The default is `false`. If another builder generates your models, check the build order for [Freezed](https://docs.page/MyLittleSuite/dart_mapper/guides/freezed-support) or [Built Value](https://docs.page/MyLittleSuite/dart_mapper/guides/built-value-support).

[📚 Guides](https://docs.page/MyLittleSuite/dart_mapper) · [🩺 Troubleshooting](https://docs.page/MyLittleSuite/dart_mapper/troubleshooting) · [📝 Changelog](https://github.com/MyLittleSuite/dart_mapper/blob/master/packages/dart_mapper_generator/CHANGELOG.md) · [📄 MIT license](https://github.com/MyLittleSuite/dart_mapper/blob/master/LICENSE)
