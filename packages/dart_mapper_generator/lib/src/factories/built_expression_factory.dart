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

import 'package:code_builder/code_builder.dart';
import 'package:dart_mapper_generator/src/extensions/class_element.dart';
import 'package:dart_mapper_generator/src/extensions/dart_type.dart';
import 'package:dart_mapper_generator/src/extensions/element.dart';
import 'package:dart_mapper_generator/src/extensions/expression.dart';
import 'package:dart_mapper_generator/src/extensions/mapping_method.dart';
import 'package:dart_mapper_generator/src/factories/expression_factory.dart';
import 'package:dart_mapper_generator/src/models/field/field.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapping/method/external_mapping_method.dart';

class BuiltExpressionFactory extends ExpressionFactory {
  final ExpressionFactory defaultFactory;

  const BuiltExpressionFactory({
    required this.defaultFactory,
  });

  @override
  Expression create(ExpressionContext context) {
    // An expression supplies a finished value. Only a builder setter
    // needs an adaptation, including for a nested built_value object.
    if (context.expression != null) {
      final value = super.basic(context);
      final target = context.counterpartField.type;
      if (context.expression!.trim() == 'null' ||
          !(target.isBuiltValue ||
              target.isBuiltList ||
              target.isBuiltSet ||
              target.isBuiltMap)) {
        return value;
      }
      return (target.isNullable
              ? value.parenthesized.nullSafeProperty('toBuilder')
              : value.parenthesized.property('toBuilder'))
          .call([]);
    }

    // Constant bindings: skip all collection/nested/map special handling.
    if (context.constant != null) {
      return super.basic(context);
    }

    if (context.expressionMappingMethod == null) {
      final targetType = context.counterpartField.type;

      // A collection of fast_immutable_collections has no builder, and an
      // `Object` or an `Iterable` property does not take one: they are assigned
      // as in any other class.
      if (targetType.isFicCollection ||
          context.assignsCollection ||
          (targetType.isDartCoreIterable &&
              context.field.type.isFicCollection)) {
        return defaultFactory.create(context);
      }

      // A method can turn a whole collection of fast_immutable_collections into
      // something which is not a collection.
      final convertsWhole = !targetType.isMap &&
          !targetType.isIterable &&
          context.field.type.isFicCollection &&
          context.extraMappingMethod?.convertsWhole(context.field.type) == true;

      if (convertsWhole && !targetType.isBuiltValue) {
        return defaultFactory.create(context);
      }

      if (!convertsWhole && context.field is MapField) {
        return _createBuilder(context, 'MapBuilder', empty: literal({}));
      } else if (!convertsWhole && context.field is IterableField) {
        final isSet = targetType.isBuiltSet ||
            (!targetType.isBuiltList && context.field.type.isSet);

        return _createBuilder(
          context,
          isSet ? 'SetBuilder' : 'ListBuilder',
          empty: literal(isSet ? {} : []),
        );
      } else if ((convertsWhole ||
              context.field is NestedField ||
              // `Object` sources are plain assignments, except when an
              // external method turns them into a built_value target.
              (context.field.type.isDartCoreObject &&
                  context.counterpartField.type.isBuiltValue &&
                  context.extraMappingMethod?.returnType?.isBuiltValue ==
                      true)) &&
          context.extraMappingMethod is ExternalMappingMethod) {
        final sourceExpression = super.sourceOnly(context);

        final method = context.extraMappingMethod!;
        final returnType = method.returnType;
        if (returnType?.element == null) {
          return defaultFactory.create(context);
        }

        final targetClass = returnType!.element!.classElement;
        final targetConstructor = targetClass.mainConstructor;

        final replaceExpression = refer([
          context.resolveConstructor(targetConstructor),
          'Builder',
        ].join())
            .newInstance([])
            .cascade('replace')
            .call([
          refer(method.name).call([sourceExpression.nullChecked])
        ])
            .parenthesized;

        Expression finalExpr = (context.field.nullable && !context.forceNonNull)
            ? sourceExpression.isNotNull.conditional(
          replaceExpression,
          literalNull,
        )
            : replaceExpression;

        if (context.defaultValue != null) {
          final defaultExpr = context.counterpartField.type.isDartCoreString
              ? literalString(context.defaultValue!)
              : CodeExpression(Code(context.defaultValue!));
          finalExpr = finalExpr.ifNullThen(defaultExpr);
        }

        return finalExpr;
      }
    }

    return defaultFactory.create(context);
  }

  /// The [builder] of a built collection, made of the converted source: `null`
  /// when the source is, unless a default is given. [empty] replaces the
  /// collection when a method converting it as a whole returns `null`.
  Expression _createBuilder(
    ExpressionContext context,
    String builder, {
    required Expression empty,
  }) {
    final name = context.resolveSibling(context.counterpartField.type, builder);
    final converted = defaultFactory.create(context);
    if (context.hasDefault) {
      return refer(name).call([converted]);
    }

    final returnType = context.extraMappingMethod?.returnType;
    final nullableResult = returnType != null &&
        returnType.isNullable &&
        (returnType.isIterable || returnType.isMap);
    // The null-aware conversion of a nullable iterable is nullable as well,
    // while a MapBuilder accepts any object.
    final nullableIterable =
        context.nullableSource && context.field is IterableField;
    // The call of a method on a nullable source is a conditional expression.
    final value = nullableResult && context.nullableSource
        ? converted.parenthesized
        : converted;
    final result = refer(name).call([
      nullableResult || nullableIterable ? value.ifNullThen(empty) : value,
    ]);

    return context.nullableSource
        ? super
            .basic(context, applyDefault: false)
            .isNotNull
            .conditional(result, literalNull)
        : result;
  }
}
