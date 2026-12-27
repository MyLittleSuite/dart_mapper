# 🗺️ dart_mapper

**Write the mapping once. Generate both directions.**

[![Pipeline](https://github.com/MyLittleSuite/dart_mapper/actions/workflows/default.yml/badge.svg?branch=master)](https://github.com/MyLittleSuite/dart_mapper/actions/workflows/default.yml?query=branch%3Amaster)
[![dart_mapper on pub.dev](https://img.shields.io/pub/v/dart_mapper?label=dart_mapper&logo=dart)](https://pub.dev/packages/dart_mapper)
[![Generator on pub.dev](https://img.shields.io/pub/v/dart_mapper_generator?label=generator&logo=dart)](https://pub.dev/packages/dart_mapper_generator)
[![Pub points](https://img.shields.io/pub/points/dart_mapper)](https://pub.dev/packages/dart_mapper/score)
[![Documentation](https://img.shields.io/badge/docs-docs.page-0175C2)](https://docs.page/MyLittleSuite/dart_mapper)
[![MIT license](https://img.shields.io/badge/license-MIT-2ea44f)](https://github.com/MyLittleSuite/dart_mapper/blob/master/LICENSE)

[🚀 Quickstart](https://docs.page/MyLittleSuite/dart_mapper/getting-started) · [📚 Guides](https://docs.page/MyLittleSuite/dart_mapper) · [🧪 Examples](https://github.com/MyLittleSuite/dart_mapper/tree/master/example) · [📝 Changelog](https://github.com/MyLittleSuite/dart_mapper/blob/master/packages/dart_mapper_generator/CHANGELOG.md)

Turn API payloads into domain objects, build view models from several inputs, or map a whole list at once. **dart_mapper** generates plain Dart at build time. Your models stay independent, and you can step through every conversion in the debugger.

## ✨ One rule, two directions

Your API sends `profile.display_name`. Your app calls it `user.name`. Describe that difference once in `lib/user_mapper.dart`.

```dart
import 'package:dart_mapper/dart_mapper.dart';

part 'user_mapper.g.dart';

class User {
  final int id;
  final String name;

  const User({required this.id, required this.name});
}

@Mapper()
abstract class UserMapper {
  @Mapping(source: 'profile.display_name', target: 'name')
  User fromMap(Map<String, dynamic> data);

  @InheritInverseConfiguration()
  Map<String, dynamic> toMap(User user);
}

void main() {
  final mapper = UserMapperImpl();
  final user = mapper.fromMap({
    'id': 42,
    'profile': {'display_name': 'Ada'},
  });

  print(user.name); // Ada
  print(mapper.toMap(user)); // {id: 42, profile: {display_name: Ada}}
}
```

`id` matches by name. `@Mapping` flattens the nested key. `@InheritInverseConfiguration` flips the path on the way back. The generator writes `UserMapperImpl` in `user_mapper.g.dart`.

## 🚀 Try it

In your project, install the annotations and the two build tools.

```sh
dart pub add dart_mapper
dart pub add dev:build_runner dev:dart_mapper_generator
```

Save the example above, then generate and run it.

```sh
dart run build_runner build
dart run lib/user_mapper.dart
```

In a Flutter project, use `flutter pub add` for installation. Run `dart run build_runner watch` to regenerate as you edit.

## 🎉 New in 1.2.0

Need all the search results? Add one method to `UserMapper`. The generator applies `fromMap` to each item, including the nested name rule.

```dart
List<User> fromMaps(List<Map<String, dynamic>> results);
```

- 📚 [Map collections](https://docs.page/MyLittleSuite/dart_mapper/guides/collections) with a single method, or convert nested lists and map values inside a model.
- 🧊 [Use Fast Immutable Collections](https://docs.page/MyLittleSuite/dart_mapper/guides/fast-immutable-collections) alongside Dart and built collections.
- 🚦 [Reject invalid enum values](https://docs.page/MyLittleSuite/dart_mapper/guides/enum-mapping) with `ValueMapping.throwError` and your own message.

[Upgrading to 1.2.0? Check the migration notes →](https://docs.page/MyLittleSuite/dart_mapper/troubleshooting#upgrading-to-120)

## 🧰 What else can I map?

| I want to… | Start here |
| --- | --- |
| 🧩 Turn a DTO into a domain object | [Match fields, rename them and map nested objects](https://docs.page/MyLittleSuite/dart_mapper/guides/object-mapping) |
| 🪄 Combine a profile, an account and a separate ID | [Multiple inputs](https://docs.page/MyLittleSuite/dart_mapper/guides/multi-source) · [Custom converters](https://docs.page/MyLittleSuite/dart_mapper/guides/mapper-methods) |
| 🛟 Handle a missing value or hide a private field | [Defaults](https://docs.page/MyLittleSuite/dart_mapper/guides/defaults-and-constants) · [Conditions](https://docs.page/MyLittleSuite/dart_mapper/guides/conditional-expressions) |
| 🔄 Read and write Firestore documents or decoded JSON | [Maps and nested keys](https://docs.page/MyLittleSuite/dart_mapper/guides/map-mapping) |
| 🚦 Handle unfamiliar status codes or dispatch by type | [Enums](https://docs.page/MyLittleSuite/dart_mapper/guides/enum-mapping) · [Sealed classes and discriminators](https://docs.page/MyLittleSuite/dart_mapper/guides/subclass-mapping) |
| 📦 Convert a page of results | [Collections](https://docs.page/MyLittleSuite/dart_mapper/guides/collections) · [Generic models](https://docs.page/MyLittleSuite/dart_mapper/guides/generics) |
| 🧊 Keep models immutable | [Freezed](https://docs.page/MyLittleSuite/dart_mapper/guides/freezed-support) · [Built Value](https://docs.page/MyLittleSuite/dart_mapper/guides/built-value-support) |

## 🧭 Around the repository

| Package | What it contains |
| --- | --- |
| [dart_mapper](packages/dart_mapper) | The annotations you import in your app |
| [dart_mapper_generator](packages/dart_mapper_generator) | The builder that implements your mapper methods |
| [example](example) | Runnable quickstart and mapping recipes using the local packages |

## 💬 Get involved

Found a mapping that surprises you? [Open an issue](https://github.com/MyLittleSuite/dart_mapper/issues/new) with the source and target types, your mapper and the output you expected.

Made by [MyLittleSuite](https://github.com/MyLittleSuite) · [MIT license](https://github.com/MyLittleSuite/dart_mapper/blob/master/LICENSE)
