# 🧪 dart_mapper examples

Run the [quickstart](lib/quickstart/user_mapper.dart) against the packages in this checkout. The [local overrides](pubspec_overrides.yaml) point at the source under `packages/`.

## 🚀 Run the quickstart

From the repository root, with Dart 3.13 or later in the Dart 3 series, run the following commands. You can also use the Flutter SDK pinned in [.fvmrc](.fvmrc) via FVM.

```sh
cd example
dart pub get
dart run build_runner build
dart run lib/quickstart/user_mapper.dart
```

```text
Ada
{id: 42, profile: {display_name: Ada}}
```

Open `lib/quickstart/user_mapper.g.dart` to see how the two methods work. Change `display_name` in the annotation and the sample input, rebuild, and watch the output key change too.

## 🔍 Explore by task

The other examples are libraries. Open a mapper alongside its generated `.g.dart` file after the build.

| Task | Source |
| --- | --- |
| Match fields and reuse rules | [Basics](lib/basic/basic.dart) · [Nested models](lib/nested) · [Paths](lib/dot_notation) |
| Handle missing data | [Defaults](lib/defaults) · [Conditions](lib/condition_expression) · [Non-null assertions](lib/force_non_null) |
| Convert or compute a value | [Type conversions](lib/transformation) · [Functions](lib/callable) · [Expressions](lib/expression) |
| Combine inputs and inject converters | [Multiple sources](lib/multi_source) · [Mapper methods](lib/mapper_methods) |
| Read and write documents | [Maps](lib/map_conversion) · [Discriminators](lib/discriminator) |
| Handle different cases | [Enums](lib/enums) · [Subclasses](lib/subclass_mapping) |
| Map many objects | [Collections](lib/collections) · [Generic wrappers](lib/generics) |
| Work with immutable models | [Freezed](lib/freezed) · [Built Value](lib/built_value) · [Fast Immutable Collections](lib/fast_immutable_collections) |

[📚 Read the guides](https://docs.page/MyLittleSuite/dart_mapper) · [🛠️ See the build order](build.yaml) · [🏠 Project overview](../README.md)
