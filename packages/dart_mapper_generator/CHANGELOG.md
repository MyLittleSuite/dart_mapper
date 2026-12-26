## Unreleased

- Feature: declare collection methods such as `List<UserDto> toDtos(List<User> users)` or `List<Map<String, dynamic>> toMaps(List<UserDto> users)`. The generated code delegates each element to a method on the mapper or in `uses`. Supports Dart, built and fast immutable iterables (#120)
- Breaking (build error only): combining `ignore: true` and `expression` on the same target now fails generation, including when the settings appear on separate annotations. Remove `expression` to skip the field or remove `ignore` to assign it.
- Fix: class → class mappings convert nested collection elements and map values recursively, including built collections and fast_immutable_collections. A method converting a whole collection takes precedence at each level (#148)
- Fix: class → class mappings call declared element and map value converters even when either type is primitive. This also applies to same-type converters such as `String trim(String value)`, which were previously skipped (#151)
- Fix: `expression` is honored on Built Value targets in class → class mappings, including properties without a matching source field (#156)
- Fix: `expression` on a collection supplies the final value without remapping its elements or making the result nullable (#157)

- Feature: support for the collections of [fast_immutable_collections](https://pub.dev/packages/fast_immutable_collections): `IList`, `ISet`, `IMap`, `IMapOfSets`, `ListSet` and `ListMap` fields are mapped to and from `dart:core` and built collections, in standard, Freezed and Built Value classes, and in class ↔ `Map` mappings, where an `IMapOfSets` is not converted (it is written as it is and read with a cast). Immutable collections of the same type are shared instead of being copied, unless a method converts them or their items (#93)
- Feature: a hand-written method converting a whole map (`IMap<K, B> convert(Map<K, A> map)`) is called as it is, as for iterables
- Feature: a hand-written method converting a whole collection to or from a type which is not a collection (`String encode(IMap<String, int> map)`) is called on the whole collection: for every collection in class → class mappings, for the ones of fast_immutable_collections in class ↔ `Map` mappings
- Fix: built collections held by another collection are built, instead of being passed as builders, when a Built Value class is read from a `Map`
- Fix: in class → `Map` mappings a method picked by `qualifiedBy` which returns the type of the items, or takes a supertype of it, is applied instead of being ignored
- Fix: `BuiltList`, `BuiltSet` and `BuiltMap` targets whose items are converted by a generated method received the builders of the items instead of the items
- Fix: a `BuiltMap` source mapped to a `Map` target is converted with `toMap()`
- Fix: a `BuiltList` / `BuiltSet` target is built according to its own type, not the one of the source (`List` → `BuiltSet`), and the dead `?? []` fallback is no longer generated for non-nullable sources
- Fix: import prefixes are applied in the mappings of Built Value targets
- Fix: `BuiltList`, `BuiltSet` and `BuiltMap` fields of standard and Freezed classes are built (`BuiltList.of(...)`) instead of receiving a `List` or a `Map`
- Fix: the items of the sets of an `IMapOfSets` are converted from and to `Map<K, Set<V>>`, `IMap<K, ISet<V>>`, `ListMap` and `BuiltMap` too, and these targets are constructed instead of receiving the `IMapOfSets`
- Fix: the sets of an `IMapOfSets` are converted to the set type of the target map (`IMap<K, Set<V>>`, `Map<K, ISet<V>>`) or to `List`, `IList` or `BuiltList` values, and left unchanged for `Iterable`
- Fix: a field whose type is the value type of the map (`Map<String, BuiltList<int>> toMap(...)`) is stored as it is instead of being converted to a `dart:core` collection
- Fix: the default of a fast_immutable_collections field read from a `Map` is applied after the conversion of the source: its items are not converted again
- Fix: `defaultValue` on a collection field of a class → class mapping (`List`, `Set`, `Map`, built and immutable collections) generated code that did not compile. It is now the fallback of the converted collection, a value of the target type
- Fix: `forceNonNull` on a collection field generated a null-aware access (`dto.items!?.map(...)`) that did not compile with a non-nullable target
- Fix: `forceNonNull` with a nullable dot-notation source ends the null-aware chain (`(dto.inner?.items)!`), and nullable chains are checked before constructing `ListSet`, `ListMap`, `IMapOfSets` and built collections
- Fix: `conditionExpression` with `defaultValue` on a `BuiltList`, `BuiltSet` or `BuiltMap` field of a Built Value target assigned the default to the builder setter without wrapping it in its builder, which did not compile (#149)
- Breaking: `defaultValue` on a collection read from a `Map` is a value of the target type, as everywhere else, and its items are no longer converted: `const [Role.admin]` for a `List<Role>` threw at runtime. A default in raw form must be replaced (#147):
  - `const ['admin']` for a `List<Role>`: write `const [Role.admin]`
  - `const {}` for a `BuiltMap` of a standard or Freezed class: write `BuiltMap()`, which did not compile
- Fix: values of a typed `Map` which already have the type of the field are no longer read as raw data, which threw at runtime: a `BuiltMap` is shared, decoded enums (as fields, items, keys and values of collections) are taken as they are. A `BuiltMap` can also be read as a `Map`. Mutable collections are still copied (#150)
- Fix: in class → `Map` mappings with a typed map (`Map<String, List<String>>`), a method converting the items of a collection is checked against the type of the items instead of the one of the whole collection, so it is no longer discarded (#152)
- Fix: `BuiltList`, `BuiltSet`, `BuiltMap` and their builders are generated with the prefix of the import of built_collection
- Fix: when a library is imported both with and without a prefix, the names shown by the import without a prefix are generated without it, the others with it
- Fix: the parameters of the generated closures (`(b) => b..`, `(e) => ...`, `(item) => ...`, `(key, value) => ...`) are renamed when they would hide an import prefix, a parameter of the method or a member of the mapper that the closure refers to
- New build error: when the generated code names types that the file of the mapper does not import, as the ones of nested objects declared in another file, the build fails with the list of the types and the imports to add, instead of writing code that does not compile (#31)
- Feature: `@ValueMapping(target: ValueMapping.throwError)` generates `throw ArgumentError(...)` for the matching source, in every direction (enum → enum, enum → `String`/`int`/..., `String`/`int`/... → enum), with nullable and non-nullable return types. It works with a specific value, `anyRemaining`, `anyUnmapped` and `nullValue`; `errorMessage` replaces the default message (#144)
- Breaking (build error only): the validations of enum → enum mappings now apply to enum → `String`/`int`/... and `String`/`int`/... → enum as well. Mappers with an invalid configuration that used to compile must be adjusted (#144):
  - `<ANY_REMAINING>` and `<ANY_UNMAPPED>` on the same method
  - `<ANY_UNMAPPED>` with a non-nullable return type, unless the target is `<THROW_ERROR>`
  - `<NULL>` source with a non-nullable source type
  - enum values left unmapped without a fallback, e.g. an enum → `int?` method that maps only some values: add `@ValueMapping(source: ValueMapping.anyUnmapped, target: ValueMapping.nullValue)` to keep returning `null` for the others
- New build errors: `<THROW_ERROR>` as a source, and `errorMessage` without the `<THROW_ERROR>` target (#144)
- Fix: in `String` → enum mappings, an explicit `@ValueMapping` source wins over the enum value with the same name, instead of depending on the order of declaration (#144)
- Fix: in `String` → enum mappings, a `<NULL>` source is no longer also matched as the string `'<NULL>'`, and no longer disables the name matching of its target (#144)
- Fix: the default error of enum → `String`/`int`/... mappings names the source enum instead of the raw type (`Unknown value for enum Status` instead of `Unknown value for enum String`) (#144)
- Fix: numeric-looking values of `String` ↔ enum mappings are generated as strings (`'1'`) instead of numbers (`1`) (#144)
- Fix: static aliases of an enum (`static const alias = Status.paid;`) are no longer reported as unmapped source values (#144)
- Fix: enum mapping methods whose parameter name contains `$` generate valid error messages (#144)

## 1.1.2

- Fix: fields typed `Object`, and collections or maps whose elements/values are `Object` (e.g. `Map<String, Object>`), are assigned as they are, like `dynamic`, instead of being replaced by a new `Object()` through a generated `_mapObjectToObject` method. A mapper method that converts an `Object` source (e.g. `String stringify(Object value)`) is still called (#137)

## 1.1.1

- Compatibility: `build` is now allowed up to `<6.0.0`, so the generator can be used with `build_runner >=2.17.1` (which requires `build ^5.0.0`)

## 1.1.0

- Feature: class ↔ `Map<String, dynamic>` mapping, detected automatically from the method signature (class → Map when the return type is a `Map<String, ...>`, Map → class when a source parameter is a `Map`). Works with standard classes, Freezed and Built Value
- Feature: raw `Map`, `Map<Object?, Object?>` and `Map<dynamic, dynamic>` sources (Firebase Realtime Database)
- Feature: nested classes, collections of classes, `Map<K, X>` fields, enums (by name) and `double` (read via `num`) in map conversions
- Feature: converters via `@Mapper(uses: ...)` and declared methods (e.g. `DateTime` ↔ epoch milliseconds)
- Feature: dot notation on map sources, and multi-source Map → class methods (e.g. `fromRealtime(Map map, String id)`)
- Feature: `@InheritConfiguration` / `@InheritInverseConfiguration` across mapping directions
- Feature: target dot notation builds nested target objects in class → class, Map → class and class → Map mappings (`@Mapping(source: 'street', target: 'address.street')` generates `address: Address(street: ...)`), at any depth and with every `@Mapping` option. `@InheritInverseConfiguration` of a class → Map method flattening a nested source builds the nested object (#118)
- Behavior change: dotted targets on class → class methods, previously ignored, now build nested objects; invalid dotted targets of a class target raise `InvalidNestedTargetError`
- Feature: Map ↔ sealed/abstract class hierarchy mapping via a discriminator, integrated with `@SubclassMapping`. The key is declared with `@DiscriminatorKey` and the value per subclass with `@SubclassMapping(discriminatorValue: ...)`; values can be `String`, `int`, `double`, `num`, `bool` or enum constants (stored by name). Map → class generates a switch with a wildcard arm throwing `ArgumentError` on unknown values; class → Map writes the discriminator last (overriding a same-named key produced by the delegate) (#119)
- Feature: `@InheritInverseConfiguration` / `@InheritConfiguration` inherit `@DiscriminatorKey` and `@SubclassMapping`s (the inverse swaps source/target and keeps the values), for Map ↔ class hierarchies and class ↔ class
- Feature: sealed/abstract typed fields nested in a Map ↔ class mapping (e.g. `List<Shape>`) are converted through the declared dispatch method
- Feature: a comma-separated `source` without `callable` is resolved through a mapper method: the generator looks (`uses` mappers first, then the mapper itself) for a method whose parameters accept the sources in order and whose return type fits the target. Works in class, Map (class ↔ Map) and Built Value mappings; source dot notation, target dot notation, `defaultValue` and `conditionExpression` apply to the call. Nullability is strict: a nullable source needs a nullable parameter (#126)
- Feature: `@Mapping(qualifiedBy: ...)` picks the method by name (`'method'` or `'Class.method'`) for comma-separated sources and for single-source converters (also in Map mappings, where it resolves `AmbiguousMapConverterError`)
- Among several matching methods, the ones returning exactly the target type win over the ones returning a subtype, so a `@SubclassMapping` dispatch method is chosen over its delegates; `qualifiedBy` also picks among several dispatch methods of the same sealed type
- Feature: method parameters are sources: a parameter binds to the target property with the same name and can be named in `source`, also in a comma-separated list. `SettingsDTO fromCreate(CreateSettings from, String id)` needs no `expression: 'id'`. Precedence: explicit `@Mapping`, then property of a source parameter, then parameter name
- Feature: new build errors `NoMatchingMappingMethodError` (lists the rejected candidates with the reason), `AmbiguousMappingMethodError` (suggests `qualifiedBy`) and `UnknownQualifiedMethodError` (lists the available methods); compile-time errors for invalid discriminator configurations (missing or empty key, missing/forbidden/duplicate/mixed/unsupported values, wrong side given, missing delegate); `FromMapTargetNotInstantiableError` hints at `@DiscriminatorKey` + `@SubclassMapping` for sealed/abstract targets of a Map → class method
- Breaking (build error only): `forceNonNull` on a comma-separated `source` without `callable` is an error; `qualifiedBy` combined with `callable`, `expression`, `constant` or `ignore` raises `InvalidMappingCombinationError`
- Fix: the constructor that builds the target no longer depends on the order of declaration. Public constructors are preferred over private ones (a Freezed class without fields, with `const Foo._()` next to `const factory Foo()`, is built with `Foo()`), factories over generative constructors of abstract classes, then the most parameters and the unnamed constructor. A target whose only constructors are private to another library raises `InaccessibleConstructorError` instead of generating code that does not compile (#117)
- Compatibility: `analyzer` is now allowed up to `<15.0.0`, so the generator works alongside `freezed ^4` (which requires `analyzer >=13`/`>=14`). The unnamed constructor, reported as `Class.new` by `analyzer` 14, is still emitted as `Class` (and `ClassBuilder` for Built Value); generated code is unchanged
- Docs: callable examples show typed parameters instead of `dynamic`; new "Mapper Methods as Sources" and Map mapping guides
- Known limitation: collection-level mapping methods (#120)

## 1.0.10

- Fix: skip nested converter synthesis for ignored targets — `@Mapping(target: '...', ignore: true)` no longer triggers `NoRelationFoundError` for code that is never emitted (#110)
- Fix: resolve `<NULL>` sentinel and non-enum return types in enum value mapping (#110)
- Fix: render `<ANY_REMAINING>` / `<ANY_UNMAPPED>` fallbacks through the expression factory instead of assuming an enum return type (#110)
- chore: update dependency flutter to v3.44.8 (#108)

## 1.0.9

- chore: widen analyzer constraint to >=10.0.0 <14.0.0
- chore: widen build constraint to >=3.1.0 <5.0.0

## 1.0.8

- chore: bump analyzer version to >=12.0.0 <14.0.0 and refactor default expression method (#106)

## 1.0.7

- Fix: update source expression handling and default value logic in mapping (#105)
- Fix: improve regex for interpolation detection and add support for dollar signs in property expressions (#104)
- Add coercions between list-to-set and set-to-list (#95)
- chore: update dependency flutter to v3.44.5 (#100)
- chore: update dependency melos to v8 (#101)

## 1.0.6

- chore: update dependency analyzer to v12
- chore: update dependency dart_style to v3.1.0

## 1.0.5

- Fix: `@ValueMapping` now correctly applies `anyRemaining` and `anyUnmapped` strategies (#86)
- Fix: `forceNonNull` is no longer incorrectly applied during nested object mapping (#86)

## 1.0.4

- Fix: handle null value mapping in enum-to-raw conversion (#85)

## 1.0.3

- Fix: resolve import alias for types re-exported via barrel files (#67)

## 1.0.2

- Fix: preserve import alias in null-source and ANY_REMAINING enum mapping (#80)
- Fix: skip nullability guard when callable handles the conversion (#44)
- Fix: resolve generic field types using InterfaceType substitution for generic classes like `Pagination<T>` (#81)

## 1.0.1

- Add support for nullValue-as-source in enum mapping
- Fix inherit-config ignore behavior

## 1.0.0

- Implement @SubclassMapping support for runtime-type dispatch in mappers (#76)
- Add support for conditional field mapping with expressions and default values (#75)
- Add support for default, constant values, dot notation and multiple params access (#74)
- Add dynamic and generic field support with corresponding mappers (#73)
- Add golden tests for mapping validation (#72)

## 0.9.0

- Escape ArgumentError for enum by sanitizing display name (#64)
- Add support for multiple value mapping in enums (#65)
- Update dependency analyzer to v8.
- Update dependency build to v4.
- Update dependency lints to v6 (#42)
- Update dependency strings to v4 (#48)
- Update dependency source_gen to v4 (#55)
- Update dependency flutter to v3.38.5 (#58)

## 0.8.0

- Checking ExternalMappingMethods when field is NestedField for BuiltExpressionFactory (#38)
- Add support for callable function in @Mapping annotation. (#39)

## 0.7.0

- Add support for force non null flag in Mapping annotation.

## 0.6.0

- Add support for InheritConfiguration and InheritInverseConfiguration annotations.
- Update dependency analyzer to v7.
- Update dependency dart_style to v3.
- Update dependency freezed to v3.
- Update dependency freezed_annotation to v3.
- Update dependency lints to v5.
- Update dependency source_gen to v2.
- Update dependency flutter to v3.29.2.

## 0.5.0

- Add support for import aliases during the generation of mapping methods.
- Add support for circular object mapping, via lazy analysis.
- Introduce reusing of user-defined method during the generation of mapping methods.
 
## 0.4.0

- Enhance error handling.
- Add support for built enum mapping.
- Enhance transformation from num to double and int.

## 0.3.0

- Add support for automatic transformation mapping if two fields are primitive. DateTime included.
- Improve find nullability in external mapping method.

## 0.2.2

- Auto skipping copyWith, toString, hashCode, runtimeType from getters.
- Fix support for first level ignoring mapping.

## 0.2.1

- Enhance enum mapping function reusing from other mappers.
- Remove meta dependency.

## 0.2.0

- Add support to freezed classes.
- Add support to built classes.
- Add support to enums.
- Add support to uses external mappers.

## 0.1.0

- Initial version.
