/*
 * Copyright (c) 2026 MyLittleSuite
 *
 * Permission is hereby granted, free of charge, to any person
 * obtaining a copy of this software and associated documentation
 * files (the "Software"), to deal in the Software without
 * restriction, including without limitation the rights to use,
 * copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the
 * Software is furnished to do so, subject to the following
 * conditions:
 *
 * The above copyright notice and this permission notice shall be
 * included in all copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
 * EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES
 * OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
 * NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT
 * HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
 * WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
 * FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR
 * OTHER DEALINGS IN THE SOFTWARE.
 */

import 'package:analyzer/dart/element/type.dart';
import 'package:code_builder/code_builder.dart' hide Field;
import 'package:dart_mapper_generator/src/extensions/class_element.dart';
import 'package:dart_mapper_generator/src/extensions/dart_type.dart';
import 'package:dart_mapper_generator/src/extensions/element.dart';
import 'package:dart_mapper_generator/src/extensions/expression.dart';
import 'package:dart_mapper_generator/src/extensions/mapping_method.dart';
import 'package:dart_mapper_generator/src/factories/expression_factory.dart';
import 'package:dart_mapper_generator/src/misc/map_expressions.dart';
import 'package:dart_mapper_generator/src/models/field/field.dart';
import 'package:dart_mapper_generator/src/models/field/map_entry_field.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapping/method/bases/bindable_mapping_method.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapping/method/bases/mapping_method.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapping/method/generated_private_mapping_method.dart';

/// Builds the expressions reading a value out of a map (Map -> class).
///
/// Bindings whose source is not a map key (a plain method parameter or a field
/// of a non-map parameter, in multi-source methods) are delegated to
/// [defaultFactory].
class FromMapExpressionFactory extends ExpressionFactory {
  final ExpressionFactory defaultFactory;

  const FromMapExpressionFactory({
    required this.defaultFactory,
  });

  @override
  Expression create(ExpressionContext context) {
    // Expression / constant bindings never read the map.
    if (context.expression != null || context.constant != null) {
      return super.basic(context);
    }

    if (context.ignored) {
      return literalNull;
    }

    if (context.expressionMappingMethod != null) {
      return _callable(context);
    }

    final field = context.field;
    if (field is! MapEntryField) {
      return defaultFactory.create(context);
    }

    final result = _entry(context, field);

    // `b..field = value as String?..other = ...` does not lex: the `?..` is
    // taken as a null-aware cascade. Built value setters are cascades.
    return _isBuiltTarget(context) &&
            result.accept(DartEmitter()).toString().endsWith('?')
        ? result.parenthesized
        : result;
  }

  Expression _callable(ExpressionContext context) {
    final sources = context.sources;
    final fields =
        sources != null && sources.isNotEmpty ? sources : [context.field];
    final chains = sources != null && sources.isNotEmpty
        ? context.sourceAccessChains
        : [context.accessChain];

    final arguments = [
      for (var i = 0; i < fields.length; i++)
        _castArgument(
          context,
          fields[i],
          _forceNonNull(
            context,
            fields.length == 1,
            fields[i],
            _sourceRead(fields[i], chains?[i]),
          ),
          context.expressionMappingMethod!.parameterTypeAt(i),
        ),
    ];

    final method = context.expressionMappingMethod!;
    var call = refer(method.name).call(arguments);
    final defaultValue = context.defaultValue;
    if (defaultValue != null) {
      // Only mapper methods carry a defaultValue: applied to the call result.
      call = call.ifNullThen(
        context.counterpartField.type.isDartCoreString
            ? literalString(defaultValue)
            : CodeExpression(Code(defaultValue)),
      );
    }

    // The value of a built value is assigned to a builder setter as a builder.
    return _wrapBuilt(
      context,
      call,
      method,
      context.counterpartField.type,
      direct: true,
    );
  }

  /// `forceNonNull` unwraps a nullable typed map value before it is used.
  Expression _forceNonNull(
    ExpressionContext context,
    bool single,
    Field source,
    Expression read,
  ) =>
      single &&
              context.forceNonNull &&
              source is MapEntryField &&
              source.nullable
          ? read.nullChecked
          : read;

  /// Typed map values (`Map<String, Object?>`) do not flow into the typed
  /// parameter of a callable: they are cast to it. `dynamic` values do.
  Expression _castArgument(
    ExpressionContext context,
    Field source,
    Expression read,
    DartType? parameterType,
  ) {
    if (source is! MapEntryField ||
        parameterType == null ||
        parameterType is DynamicType ||
        (parameterType.isDartCoreObject && parameterType.isNullable)) {
      return read;
    }

    final valueType = _mapValueType(context, source);
    if (valueType == null || valueType is DynamicType) {
      return read;
    }

    // A map read is always nullable (`map['key']` is `T?`), so it flows as it
    // is only into a parameter accepting null.
    if (_sameBase(valueType, parameterType) && parameterType.isNullable) {
      return read;
    }

    return read.castTo(context.resolveTypeDeep(parameterType));
  }

  /// The value type of the map [source] is read from, `null` for the nested
  /// paths of dot notation (always `dynamic`).
  DartType? _mapValueType(ExpressionContext context, MapEntryField source) {
    if (source.keys.length != 1) {
      return null;
    }

    final method = context.currentMethod;
    final parameter = method is BindableMappingMethod
        ? method.parameters
            .where((p) => p.field.name == source.instance!.name)
            .firstOrNull
        : null;
    final generics = parameter?.field.type.asGenerics;

    return generics != null && generics.length > 1 ? generics[1] : null;
  }

  Expression _sourceRead(Field source, List<(String, bool)>? chain) {
    if (source is MapEntryField) {
      return mapRead(source.instance!.name, source.keys);
    }

    if (chain != null && chain.isNotEmpty) {
      Expression result = refer(source.instance!.name);
      for (final (segment, parentIsNullable) in chain) {
        result = parentIsNullable
            ? result.nullSafeProperty(segment)
            : result.property(segment);
      }
      return result;
    }

    return source.instance != null
        ? refer(source.instance!.name).property(source.name)
        : refer(source.name);
  }

  Expression _entry(ExpressionContext context, MapEntryField source) {
    final target = context.counterpartField;
    var raw = mapRead(source.instance!.name, source.keys);

    // A typed `Map<String, T?>` value with forceNonNull is unwrapped, whether
    // or not the target is nullable (as the class -> class mapping does). A
    // defaultValue takes precedence: the null entry falls back to it instead.
    var bang = false;
    if (context.forceNonNull &&
        source.nullable &&
        context.defaultValue == null) {
      raw = raw.nullChecked;
      bang = true;
    }

    final defaultValue = context.defaultValue;
    final isCollection = target.type.isIterable || target.type.isMap;
    final defaultExpression = defaultValue == null ||
            (isCollection && !context.hasDefault)
        ? null
        : target.type.isDartCoreString
            ? literalString(defaultValue)
            : CodeExpression(Code(defaultValue));

    return _read(
      context,
      raw,
      target.type,
      nullable: target.nullable && !bang,
      defaultExpression: defaultExpression,
      extra: context.extraMappingMethod,
      direct: true,
      staticType: source.keys.length == 1 ? source.valueType : null,
      bang: bang,
    );
  }

  Expression _read(
    ExpressionContext context,
    Expression raw,
    DartType type, {
    required bool nullable,
    Expression? defaultExpression,
    MappingMethod? extra,
    bool direct = false,
    DartType? staticType,
    bool bang = false,
  }) {
    // The values of the map are already the immutable collection of the field,
    // such as `Map<String, IMap<String, int>>`: they are shared.
    final shared = extra == null &&
        ((direct && type.isFicImmutable && _isAlready(staticType, type)) ||
            _isSharedBuiltMap(staticType, type));
    // A method can return the whole collection instead of its elements.
    final whole =
        extra != null && type.isFicCollection && extra.returnsWhole(type);
    final asLeaf = shared || whole;

    // The setter of a built value takes the builder of the shared map.
    if (shared && type.isBuiltMap && direct && _isBuiltTarget(context)) {
      final value = defaultExpression != null
          ? raw.orElse(defaultExpression)
          : raw.castTo(context.resolveType(type));

      return _guard(
        raw,
        nullable && defaultExpression == null,
        null,
        refer(context.resolveSibling(type, 'MapBuilder')).call([value]),
      );
    }

    if (!asLeaf && type.isIterable) {
      return _readIterable(
        context,
        raw,
        type,
        nullable: nullable,
        defaultExpression: defaultExpression,
        extra: extra,
        direct: direct,
        staticType: staticType,
      );
    }

    if (!asLeaf && type.isMap) {
      return _readMap(
        context,
        raw,
        type,
        nullable: nullable,
        defaultExpression: defaultExpression,
        extra: extra,
        direct: direct,
        staticType: staticType,
      );
    }

    return _readLeaf(
      context,
      raw,
      type,
      nullable: nullable,
      defaultExpression: defaultExpression,
      extra: extra,
      direct: direct,
      staticType: staticType,
      bang: bang,
    );
  }

  Expression _readLeaf(
    ExpressionContext context,
    Expression raw,
    DartType type, {
    required bool nullable,
    Expression? defaultExpression,
    MappingMethod? extra,
    required bool direct,
    DartType? staticType,
    required bool bang,
  }) {
    if (extra != null) {
      return _readWithMethod(
        context,
        raw,
        type,
        extra,
        nullable: nullable,
        defaultExpression: defaultExpression,
        direct: direct,
      );
    }

    // Dynamic values are taken as they are.
    if (type is DynamicType || (type.isDartCoreObject && nullable)) {
      return defaultExpression != null ? raw.orElse(defaultExpression) : raw;
    }

    if (type.isEnum && !_isAlready(staticType, type)) {
      final enumReference = refer(context.resolveType(type));
      final name = raw.castTo('String');
      final value = type.isBuiltEnum
          ? enumReference.property('valueOf').call([name])
          : enumReference.property('values').property('byName').call([name]);

      return _guard(raw, nullable, defaultExpression, value);
    }

    // The items of a collection are read out of an untyped `Iterable` or `Map`.
    final canSkipCast = direct &&
        _isAlready(staticType, type) &&
        (nullable || bang || defaultExpression != null);
    final castNullable = nullable || defaultExpression != null;

    Expression value;
    if (type.isDartCoreDouble) {
      if (canSkipCast) {
        value = raw;
      } else {
        final number = raw.castTo(castNullable ? 'num?' : 'num').parenthesized;
        value = (castNullable
                ? number.nullSafeProperty('toDouble')
                : number.property('toDouble'))
            .call([]);
      }
    } else {
      value = canSkipCast
          ? raw
          : raw.castTo(
              context.resolveType(type, withNullability: castNullable),
            );
    }

    return defaultExpression != null ? value.orElse(defaultExpression) : value;
  }

  Expression _readWithMethod(
    ExpressionContext context,
    Expression raw,
    DartType type,
    MappingMethod method, {
    required bool nullable,
    Expression? defaultExpression,
    required bool direct,
  }) {
    final parameterType = method.firstParameterType;
    final isNested = parameterType == null || parameterType.isMapLikeSource;

    Expression argument;
    if (parameterType == null) {
      argument = raw;
    } else if (isNested) {
      argument = _mapArgument(context, raw, parameterType);
    } else {
      argument = raw.castTo(context.resolveTypeDeep(parameterType));
    }

    final call = _wrapBuilt(
      context,
      refer(method.name).call([argument]),
      method,
      type,
      direct: direct,
    );

    // A converter accepting null deals with null values on its own.
    if (!isNested && parameterType.isNullable) {
      return defaultExpression != null ? call.orElse(defaultExpression) : call;
    }

    return _guard(raw, nullable, defaultExpression, call);
  }

  /// Typed `Map<String, ...>` parameters get a normalized copy; raw and
  /// `Object?`-keyed maps are only cast.
  Expression _mapArgument(
    ExpressionContext context,
    Expression raw,
    DartType parameterType,
  ) {
    final generics = parameterType.asGenerics;
    final cast = raw.castTo('Map');
    if (generics == null ||
        generics.length < 2 ||
        !generics.first.isDartCoreString) {
      return cast;
    }

    return TypeReference(
      (b) => b
        ..symbol = 'Map'
        ..types.addAll([
          refer('String'),
          refer(context.resolveTypeDeep(generics[1])),
        ]),
    ).newInstanceNamed('from', [cast]);
  }

  /// Built values are assigned to builder setters as builders.
  Expression _wrapBuilt(
    ExpressionContext context,
    Expression call,
    MappingMethod method,
    DartType type, {
    required bool direct,
  }) {
    if (!type.isBuiltValue) {
      return call;
    }

    final inBuilder = direct && _isBuiltTarget(context);
    if (method is GeneratedPrivateMappingMethod) {
      // Generated methods return the builder.
      return inBuilder ? call : call.property('build').call([]);
    }

    if (!inBuilder) {
      return call;
    }

    final constructor = type.element!.classElement.mainConstructor;

    return refer([context.resolveConstructor(constructor), 'Builder'].join())
        .newInstance([])
        .cascade('replace')
        .call([call])
        .parenthesized;
  }

  bool _isBuiltTarget(ExpressionContext context) =>
      context.currentMethod.returnType?.isBuiltValue == true;

  Expression _readIterable(
    ExpressionContext context,
    Expression raw,
    DartType type, {
    required bool nullable,
    Expression? defaultExpression,
    MappingMethod? extra,
    required bool direct,
    DartType? staticType,
  }) {
    final element = type.asGenerics?.firstOrNull;
    final elementName = element == null
        ? 'dynamic'
        : context.resolveType(element, withNullability: element.isNullable);
    final isSet = type.isSet;
    final staticElement = staticType?.isIterable == true
        ? staticType!.asGenerics?.firstOrNull
        : null;
    final identity = extra == null && !_needsConversion(element, staticElement);
    // The copy of a collection takes its default too. Otherwise a default is
    // a value of the target, whose items must not be converted again.
    final folded = identity && !type.isFicCollection ? defaultExpression : null;

    Expression result;
    if (identity) {
      result = TypeReference(
        (b) => b
          ..symbol = isSet ? 'Set' : 'List'
          ..types.add(refer(elementName)),
      ).newInstanceNamed(
        'from',
        [_container(raw, 'Iterable', folded, parenthesized: false)],
      );
    } else {
      final item = context.closureParameter('e');
      final converted = _read(
        context,
        refer(item),
        element!,
        nullable: element.isNullable,
        extra: extra,
        staticType: staticElement,
      );
      final mapped =
          _container(raw, 'Iterable', folded).property('map').call(
        [
          Method(
            (b) => b
              ..requiredParameters.add(Parameter((p) => p.name = item))
              ..body = converted.code,
          ).closure,
        ],
        {},
        [refer(elementName)],
      );
      result = mapped
          .property(
            type.isFicIList
                ? 'toIList'
                : type.isFicISet
                    ? 'toISet'
                    : isSet
                        ? 'toSet'
                        : 'toList',
          )
          .call([]);
    }

    if (type.isBuiltList || type.isBuiltSet) {
      final builder = type.isBuiltList ? 'ListBuilder' : 'SetBuilder';
      final built = type.isBuiltList ? 'BuiltList' : 'BuiltSet';
      // Both take any iterable: the converted items or the default.
      final items = folded == null && defaultExpression != null
          ? _guard(raw, nullable, defaultExpression, result)
          : result;
      result = direct && _isBuiltTarget(context)
          ? refer(context.resolveSibling(type, builder)).call([items])
          : refer(context.resolveSibling(type, built))
              .property('of')
              .call([items]);

      return _guard(raw, nullable && defaultExpression == null, null, result);
    } else if (identity && type.isFicIList) {
      result = result.property('toIList').call([]);
    } else if (identity && type.isFicISet) {
      result = result.property('toISet').call([]);
    } else if (type.isFicListSet) {
      result = _ficReference(context, type).property('of').call([result]);
    }

    return folded != null
        ? result
        : _guard(raw, nullable, defaultExpression, result);
  }

  Expression _readMap(
    ExpressionContext context,
    Expression raw,
    DartType type, {
    required bool nullable,
    Expression? defaultExpression,
    MappingMethod? extra,
    required bool direct,
    DartType? staticType,
  }) {
    final generics = type.asGenerics;
    final key = generics?.firstOrNull;
    final value = generics != null && generics.length > 1 ? generics[1] : null;
    final keyName = key == null
        ? 'dynamic'
        : context.resolveType(key, withNullability: key.isNullable);
    final valueName = value == null
        ? 'dynamic'
        : context.resolveType(value, withNullability: value.isNullable);
    final staticGenerics =
        staticType?.isMap == true ? staticType!.asGenerics : null;
    final staticKey = staticGenerics?.firstOrNull;
    final staticValue = staticGenerics?.elementAtOrNull(1);
    final convertsKey =
        key != null && key.isEnum && !_isAlready(staticKey, key);
    final convertsValue =
        extra != null || _needsConversion(value, staticValue);
    final identity = !convertsKey && !convertsValue;
    // As for the iterables, but the copy of a `BuiltMap` does not take one.
    final folded = identity && !type.isFicCollection && !type.isBuiltMap
        ? defaultExpression
        : null;
    // A `BuiltMap` is not a `Map`.
    final builtSource = staticType?.isBuiltMap == true ? staticType : null;

    Expression result;
    if (identity) {
      result = TypeReference(
        (b) => b
          ..symbol = 'Map'
          ..types.addAll([refer(keyName), refer(valueName)]),
      ).newInstanceNamed(
        'from',
        [
          builtSource != null
              ? _builtContainer(context, raw, builtSource, folded)
              : _container(raw, 'Map', folded, parenthesized: false),
        ],
      );
    } else {
      final keyParameter = context.closureParameter('key');
      final valueParameter = context.closureParameter('value');
      final keyExpression = convertsKey
          ? _read(context, refer(keyParameter), key, nullable: key.isNullable)
          : key == null || key is DynamicType
              ? refer(keyParameter)
              : refer(keyParameter).castTo(keyName);
      final valueExpression = value == null
          ? refer(valueParameter)
          : _read(
              context,
              refer(valueParameter),
              value,
              nullable: value.isNullable,
              extra: extra,
              staticType: staticValue,
            );

      final container = builtSource != null
          ? _builtContainer(context, raw, builtSource, null)
          : _container(raw, 'Map', null);
      result = container.property('map').call(
        [
          Method(
            (b) => b
              ..requiredParameters.addAll([
                Parameter((p) => p.name = keyParameter),
                Parameter((p) => p.name = valueParameter),
              ])
              ..body = refer('MapEntry')
                  .newInstance([keyExpression, valueExpression]).code,
          ).closure,
        ],
        {},
        [refer(keyName), refer(valueName)],
      );
    }

    if (type.isBuiltMap) {
      if (direct && _isBuiltTarget(context)) {
        // The builder takes both a `Map` and a `BuiltMap`.
        final entries = defaultExpression != null
            ? _guard(raw, nullable, defaultExpression, result)
            : result;

        return _guard(
          raw,
          nullable && defaultExpression == null,
          null,
          refer(context.resolveSibling(type, 'MapBuilder')).call([entries]),
        );
      }
      result = refer(context.resolveSibling(type, 'BuiltMap'))
          .property('of')
          .call([result]);
    } else if (type.isFicIMap) {
      result = result.property('toIMap').call([]);
    } else if (type.isFicListMap) {
      result = _ficReference(context, type).property('of').call([result]);
    }

    return folded != null
        ? result
        : _guard(raw, nullable, defaultExpression, result);
  }

  /// The class of the fast_immutable_collections collection [type], with
  /// the prefix of its import.
  Expression _ficReference(ExpressionContext context, DartType type) => refer(
        context.resolveClass(type),
      );

  /// `raw as Iterable`, or `(raw as Iterable? ?? default)` when a default is given.
  Expression _container(
    Expression raw,
    String name,
    Expression? defaultExpression, {
    bool parenthesized = true,
  }) {
    if (defaultExpression == null) {
      final cast = raw.castTo(name);

      return parenthesized ? cast.parenthesized : cast;
    }

    final value = raw.castTo('$name?').orElse(defaultExpression);

    return parenthesized ? value.parenthesized : value;
  }

  /// The entries of a `BuiltMap` of the given [type], or the default. They are
  /// untyped, as the ones of a [_container].
  Expression _builtContainer(
    ExpressionContext context,
    Expression raw,
    DartType type,
    Expression? defaultExpression,
  ) {
    final name = context.resolveSibling(type, 'BuiltMap');
    if (defaultExpression == null) {
      return raw
          .castTo(name)
          .parenthesized
          .property('toMap')
          .call([]);
    }

    return raw
        .castTo('$name?')
        .parenthesized
        .nullSafeProperty('toMap')
        .call([])
        .orElse(defaultExpression);
  }

  /// Maps [value] only when [raw] is present; absent values fall back to the
  /// default (or `null`).
  Expression _guard(
    Expression raw,
    bool nullable,
    Expression? defaultExpression,
    Expression value,
  ) {
    if (defaultExpression == null) {
      return nullable ? raw.isNotNull.conditional(value, literalNull) : value;
    }

    return raw.isNotNull.conditional(value, defaultExpression);
  }

  bool _needsConversion(DartType? type, DartType? staticType) {
    if (type == null || type is DynamicType || type.isDartCoreObject) {
      return false;
    }
    if ((type.isEnum && _isAlready(staticType, type)) ||
        _isSharedBuiltMap(staticType, type)) {
      return false;
    }

    return type.isIterable ||
        type.isMap ||
        type.isEnum ||
        type.isDartCoreDouble ||
        needsGeneratedMapping(type);
  }

  /// Whether the values of the map, whose type is [staticType] when known,
  /// already have the given [type].
  bool _isAlready(DartType? staticType, DartType type) =>
      staticType != null && _sameBase(staticType, type);

  /// Unlike a `Map`, which is copied, a `BuiltMap` is shared.
  bool _isSharedBuiltMap(DartType? staticType, DartType type) =>
      type.isBuiltMap && _isAlready(staticType, type);

  /// Whether [a] and [b] are the same type, ignoring only their top-level
  /// nullability. Analyzer types are compared, not their names: same-named
  /// classes of different libraries and the nullability of type arguments
  /// (`List<int?>` and `List<int>`) still set them apart.
  bool _sameBase(DartType a, DartType b) {
    final system = (a.element ?? b.element)?.library?.typeSystem;
    if (system == null) {
      return a == b;
    }

    return system.promoteToNonNull(a) == system.promoteToNonNull(b);
  }
}

/// Whether [type] is a class that must be read through a (generated or
/// declared) Map -> class mapping method.
bool needsGeneratedMapping(DartType type) {
  final element = type.element;

  return element != null &&
      element.classElementOrNull != null &&
      !type.isEnum &&
      !type.isPrimitive &&
      !type.isDartCoreObject &&
      !type.isIterable &&
      !type.isMap &&
      !type.isLibraryFic &&
      element.library?.isInSdk != true;
}
