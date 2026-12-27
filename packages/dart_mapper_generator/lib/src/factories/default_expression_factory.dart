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
import 'package:code_builder/code_builder.dart';
import 'package:dart_mapper_generator/src/extensions/dart_type.dart';
import 'package:dart_mapper_generator/src/extensions/expression.dart';
import 'package:dart_mapper_generator/src/extensions/mapping_method.dart';
import 'package:dart_mapper_generator/src/factories/expression_factory.dart';
import 'package:dart_mapper_generator/src/models/field/field.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapping/method/bases/mapping_method.dart';

class DefaultExpressionFactory extends ExpressionFactory {
  @override
  Expression create(ExpressionContext context) {
    // Constants and expressions already supply a value of the target type.
    if (context.constant != null ||
        context.expression != null ||
        context.assignsCollection) {
      return super.basic(context);
    }

    // The default of a collection is a value of the target: it replaces the
    // converted collection, not the source.
    final field = context.field;
    if (context.expressionMappingMethod == null &&
        (field is MapField || field is IterableField)) {
      final source = super.basic(context, applyDefault: false);
      final converted = _collection(context, source);

      return context.hasDefault
          ? converted.parenthesized.ifNullThen(defaultExpression(context))
          : converted;
    }

    final basicExpression = super.basic(context);

    // Dynamic fields use direct assignment, no conversion. `Object` sources
    // are assigned directly too, unless a mapper method converts them
    // (e.g. `String stringify(Object value)`).
    if (context.field is DynamicField) {
      if (context.expressionMappingMethod == null &&
          context.extraMappingMethod != null &&
          context.field.type.isDartCoreObject) {
        return _mapFieldWithMethod(context, context.extraMappingMethod!);
      }

      return basicExpression;
    }

    if (context.expressionMappingMethod == null) {
      if ((context.field is NestedField ||
              context.field is EnumField ||
              context.field is PrimitiveField) &&
          context.extraMappingMethod != null) {
        return _mapFieldWithMethod(context, context.extraMappingMethod!);
      }
    }

    return basicExpression;
  }

  Expression _collection(ExpressionContext context, Expression source) {
    if (context.ignored && context.field.nullable) return literalNull;
    if (_convertsWhole(context)) return _convertWhole(context, source);

    final field = context.field;
    return field is MapField
        ? _createMap(context, field, source)
        : _createIterable(context, source);
  }

  /// A different collection type at the next level needs mapping even if
  /// there is no converter at the leaf (`List<List<int>>` to `IList<IList<int>>`).
  bool _convertsItems(ExpressionContext context) {
    if (context.extraMappingMethod != null) return true;
    final items = collectionItems(context.field, context.counterpartField);
    return items != null &&
        items.$1.type != items.$2.type &&
        collectionItems(items.$1, items.$2) != null;
  }

  /// Whether the extra mapping method converts the whole collection of the
  /// source instead of its items.
  bool _convertsWhole(ExpressionContext context) =>
      context.extraMappingMethod?.convertsWhole(
        context.field.type,
        target: context.counterpartField.type,
      ) ==
      true;

  /// The call of the method converting the whole collection.
  Expression _convertWhole(ExpressionContext context, Expression source) {
    final method = refer(context.extraMappingMethod!.name);

    return context.nullableSource
        ? source.conditionalNull(
            method.call([nonNullSource(context, source)]),
          )
        : method.call([source]);
  }

  Expression _createMap(
    ExpressionContext context,
    MapField field,
    Expression basicExpression,
  ) {
    final extra = context.extraMappingMethod;
    final sourceType = field.type;
    final targetType = context.counterpartField.type;
    final nullable = context.nullableSource;

    if (extra == null && _isShared(sourceType, targetType)) {
      return basicExpression;
    }

    if (sourceType.isFicIMapOfSets || targetType.isFicIMapOfSets) {
      return _createMapOfSets(context, field, basicExpression);
    }

    // The entries are mapped one by one to convert their values, or to copy
    // the map. Changing the type of the map is already a copy.
    final converts = _convertsItems(context) ||
        !(sourceType.isFicIMap || targetType.isFicMap) ||
        (sourceType.isFicIMap && targetType.isFicIMap);
    Expression mapped(Expression receiver, {required bool nullAware}) =>
        converts
            ? (nullAware
                    ? receiver.nullSafeProperty('map')
                    : receiver.property('map'))
                .call([
                _entryClosure(
                  context,
                  (value) => _convertItem(context, value),
                ),
              ])
            : receiver;

    late final entries =
        mapped(basicExpression, nullAware: context.nullAwareAccess);
    Expression access(Expression receiver, String name) =>
        context.nullAwareAccess && !converts
            ? receiver.nullSafeProperty(name)
            : receiver.property(name);

    if (targetType.isDartCoreMap) {
      if (sourceType.isBuiltMap) {
        return entries.property('toMap').call([]);
      }

      return sourceType.isFicIMap ? access(entries, 'unlock') : entries;
    } else if (targetType.isBuiltMap) {
      if (!_isBuiltOwner(context)) {
        // Only the builder of a built_value class wraps the map: the other
        // classes hold the BuiltMap itself.
        return _construct(
          context,
          targetType,
          basicExpression,
          nullable: nullable,
          constructor: 'of',
          argument: (receiver) => _plainMap(
            mapped(receiver, nullAware: false),
            sourceType,
          ),
        );
      }

      // A MapBuilder is created from a Map or a BuiltMap only.
      return sourceType.isFicIMap ? access(entries, 'unlockView') : entries;
    } else if (targetType.isFicIMap) {
      if (sourceType.isFicIMap) {
        return entries;
      }

      return sourceType.isBuiltMap
          ? access(entries, 'asMap').call([]).property('toIMap').call([])
          : access(entries, 'toIMap').call([]);
    } else if (targetType.isFicListMap) {
      return _construct(
        context,
        targetType,
        basicExpression,
        nullable: nullable,
        constructor: 'of',
        argument: (receiver) => _plainMap(
          mapped(receiver, nullAware: false),
          sourceType,
        ),
      );
    }

    return entries;
  }

  /// The mapping of a field when its source or its target is an `IMapOfSets`.
  /// Only the items of the sets of an `IMapOfSets` are converted.
  Expression _createMapOfSets(
    ExpressionContext context,
    MapField field,
    Expression basicExpression,
  ) {
    final sourceType = field.type;
    final targetType = context.counterpartField.type;
    final nullable = context.nullableSource;
    final converts = _convertsItems(context);

    Expression access(String name) => context.nullAwareAccess
        ? basicExpression.nullSafeProperty(name)
        : basicExpression.property(name);

    if (!sourceType.isFicIMapOfSets) {
      // The sets are given to the IMapOfSets as they are, or converted.
      return _construct(
        context,
        targetType,
        basicExpression,
        nullable: nullable,
        argument: (receiver) => _plainMap(
          converts
              ? receiver.property('map').call([
                  _entryClosure(
                    context,
                    (value) => _convertSet(context, value),
                  ),
                ])
              : receiver,
          sourceType,
        ),
      );
    }

    // The map of the target, whose sets hold the type of set of the target.
    final setType = targetType.asGenerics?.elementAtOrNull(1);
    Expression sets(Expression map, {required bool changesSets}) => converts ||
            changesSets
        ? map.property('map').call([
            _entryClosure(
              context,
              (value) =>
                  _collectionOf(context, setType, _convertSet(context, value)),
            ),
          ])
        : map;

    if (targetType.isFicIMapOfSets) {
      return access('map').call([
        _entryClosure(
          context,
          (value) => converts
              ? _convertSet(context, value).property('toISet').call([])
              : value,
        ),
      ]);
    } else if (targetType.isFicIMap) {
      return sets(
        access('asIMap').call([]),
        changesSets: _changesSets(setType, immutable: true),
      );
    } else if (targetType.isDartCoreMap) {
      return sets(
        access('unlock'),
        changesSets: _changesSets(setType, immutable: false),
      );
    }

    // The other maps are created out of a plain map whose sets are of the
    // type of the sets of the target.
    final changesSets = _changesSets(setType, immutable: false);
    if (targetType.isFicListMap ||
        (targetType.isBuiltMap && !_isBuiltOwner(context))) {
      return _construct(
        context,
        targetType,
        basicExpression,
        nullable: nullable,
        constructor: 'of',
        argument: (receiver) => sets(
          receiver.property('unlock'),
          changesSets: changesSets,
        ),
      );
    }

    return sets(access('unlock'), changesSets: changesSets);
  }

  Expression _createIterable(
    ExpressionContext context,
    Expression basicExpression,
  ) {
    final sourceField = context.field as IterableField;
    final targetField = context.counterpartField as IterableField;
    final nullable = context.nullableSource;

    final targetType = targetField.type;
    if (context.extraMappingMethod == null &&
        _isShared(sourceField.type, targetType)) {
      return basicExpression;
    }

    final mapProperty = context.nullAwareAccess
        ? basicExpression.nullSafeProperty('map')
        : basicExpression.property('map');
    late final cloneExpression = mapProperty.call([_itemClosure(context)]);

    // The collections of fast_immutable_collections are created out of the
    // source itself when its items are not converted.
    final converts = _convertsItems(context);

    if ((targetType.isBuiltList || targetType.isBuiltSet) &&
        !_isBuiltOwner(context)) {
      // Only the builder of a built_value class wraps the items: the other
      // classes hold the BuiltList or the BuiltSet itself.
      return _construct(
        context,
        targetType,
        basicExpression,
        nullable: nullable,
        constructor: 'of',
        argument: (receiver) => converts
            ? receiver.property('map').call([_itemClosure(context)])
            : receiver,
      );
    }

    Expression immutable(String name) => converts
        ? cloneExpression.property(name).call([])
        : (context.nullAwareAccess
                ? basicExpression.nullSafeProperty(name)
                : basicExpression.property(name))
            .call([]);

    if (targetType.isList) {
      return cloneExpression.propertyToList();
    } else if (targetType.isSet) {
      return cloneExpression.propertyToSet();
    } else if (targetType.isFicIList) {
      return immutable('toIList');
    } else if (targetType.isFicISet) {
      return immutable('toISet');
    } else if (targetType.isFicListSet) {
      return _construct(
        context,
        targetType,
        basicExpression,
        nullable: nullable,
        constructor: 'of',
        argument: (receiver) => converts
            ? receiver.property('map').call([_itemClosure(context)])
            : receiver,
      );
    } else if (targetType.isDartCoreIterable) {
      return cloneExpression;
    }

    return basicExpression;
  }

  /// Whether the mapped class is a built_value one: its builder wraps the
  /// built collections, so they are not created here.
  bool _isBuiltOwner(ExpressionContext context) =>
      !context.isCollectionItem &&
      context.currentMethod.returnType?.isBuiltValue == true;

  /// The items of the [set] of an `IMapOfSets`, converted by the extra mapping
  /// method if any.
  Expression _convertSet(ExpressionContext context, Expression set) =>
      _convertsItems(context)
          ? set.property('map').call([_itemClosure(context)])
          : set;

  /// Whether the sets of a map, `ISet`s when [immutable] and `Set`s
  /// otherwise, are not of the [type] of the sets of the target. A set is
  /// compatible with an `Iterable` target as it is.
  bool _changesSets(DartType? type, {required bool immutable}) =>
      type != null &&
      !type.isDartCoreIterable &&
      !(immutable ? type.isFicISet : type.isDartCoreSet);

  /// The [items] as the collection [type] requested, a `Set` when it is unknown.
  Expression _collectionOf(
    ExpressionContext context,
    DartType? type,
    Expression items,
  ) {
    if (type == null || type.isDartCoreSet) {
      return items.property('toSet').call([]);
    } else if (type.isFicISet) {
      return items.property('toISet').call([]);
    } else if (type.isDartCoreIterable) {
      return items;
    } else if (type.isDartCoreList) {
      return items.property('toList').call([]);
    } else if (type.isFicIList) {
      return items.property('toIList').call([]);
    } else if (!type.isBuiltSet && !type.isBuiltList && !type.isFicListSet) {
      return items.property('toSet').call([]);
    }

    return refer(
      context.resolveClass(type),
    ).newInstanceNamed('of', [items]);
  }

  /// Whether a [source] value is assigned to the [target] as it is: an
  /// immutable collection is shared, there is no need to copy it.
  bool _isShared(DartType source, DartType target) {
    final system = target.element?.library?.typeSystem;

    return target.isFicImmutable &&
        system != null &&
        system.isSubtypeOf(
          system.promoteToNonNull(source),
          system.promoteToNonNull(target),
        );
  }

  /// `(item) => convert(item)`
  Expression _itemClosure(ExpressionContext context) => Method(
        (b) {
          final itemName = context.closureParameter('item');

          b.requiredParameters.add(
            Parameter(
              (b) => b..name = itemName,
            ),
          );
          b.body = _convertItem(context, refer(itemName)).code;
        },
      ).closure;

  /// `(key, value) => MapEntry(key, <value>)`
  Expression _entryClosure(
    ExpressionContext context,
    Expression Function(Expression value) convert,
  ) {
    final key = context.closureParameter('key');
    final value = context.closureParameter('value');

    return Method((b) {
      b.requiredParameters.add(Parameter((b) => b..name = key));
      b.requiredParameters.add(Parameter((b) => b..name = value));
      b.body = refer('MapEntry').newInstance([
        refer(key),
        convert(refer(value)),
      ]).code;
    }).closure;
  }

  /// The [item] of a collection, converted by the extra mapping method if
  /// any. A collection holds built values, never their builders.
  Expression _convertItem(ExpressionContext context, Expression item) {
    final extra = context.extraMappingMethod;
    if (!_convertsItems(context)) return item;

    final items = collectionItems(context.field, context.counterpartField);
    if (items != null &&
        extra?.convertsFrom(items.$1.type) != true &&
        collectionItems(items.$1, items.$2) != null) {
      final (source, target) = items;
      return _collection(
        ExpressionContext(
          field: source,
          counterpartField: target,
          origin: context.origin,
          currentMethod: context.currentMethod,
          extraMappingMethod: extra,
          importAliases: context.importAliases,
          library: context.library,
          isCollectionItem: true,
        ),
        item,
      );
    }
    if (extra == null) return item;

    final call = refer(extra.name).call([item]);
    final result = extra.returnsBuilder
        ? (extra.optionalReturn
                ? call.nullSafeProperty('build')
                : call.property('build'))
            .call([])
        : call;
    return items?.$1.nullable == true &&
            extra.firstParameterType?.isNullable == false
        ? item.conditionalNull(result)
        : result;
  }

  /// The [map], of the type of [sourceType], as a `dart:core` map.
  Expression _plainMap(Expression map, DartType sourceType) {
    if (sourceType.isBuiltMap) {
      return map.property('asMap').call([]);
    }

    return sourceType.isFicIMap ? map.property('unlockView') : map;
  }

  /// The instantiation of the collection [type] out of the [argument] made of
  /// the non-null source, `null` when the source is.
  Expression _construct(
    ExpressionContext context,
    DartType type,
    Expression basicExpression, {
    required bool nullable,
    required Expression Function(Expression receiver) argument,
    String? constructor,
  }) {
    final reference = refer(
      context.resolveClass(type),
    );
    final arguments = [
      argument(nullable &&
              context.field.instance != null &&
              !context.isCollectionItem
          ? nonNullSource(context, basicExpression)
          : basicExpression),
    ];
    final instance = constructor != null
        ? reference.newInstanceNamed(constructor, arguments)
        : reference.newInstance(arguments);

    return nullable ? basicExpression.conditionalNull(instance) : instance;
  }

  Expression _mapFieldWithMethod(
    ExpressionContext context,
    MappingMethod extraMethod,
  ) {
    final sourceExpression = super.sourceOnly(context);

    Expression buildDefaultExpr() =>
        context.counterpartField.type.isDartCoreString
            ? literalString(context.defaultValue!)
            : CodeExpression(Code(context.defaultValue!));

    if (context.field.nullable && !context.forceNonNull) {
      final submapperCall =
          refer(extraMethod.name).call([sourceExpression.nullChecked]);
      if (context.defaultValue != null) {
        final defaultExpr = buildDefaultExpr();
        return sourceExpression.isNotNull.conditional(
          submapperCall.ifNullThen(defaultExpr),
          defaultExpr,
        );
      }
      return sourceExpression.conditionalNull(submapperCall);
    }

    final submapperCall = refer(extraMethod.name).call([sourceExpression]);
    if (context.defaultValue != null) {
      return submapperCall.ifNullThen(buildDefaultExpr());
    }

    return submapperCall;
  }
}
