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
import 'package:dart_mapper_generator/src/extensions/dart_type.dart';
import 'package:dart_mapper_generator/src/extensions/expression.dart';
import 'package:dart_mapper_generator/src/factories/expression_factory.dart';
import 'package:dart_mapper_generator/src/models/field/field.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapping/method/bases/mapping_method.dart';

class DefaultExpressionFactory extends ExpressionFactory {
  @override
  Expression create(ExpressionContext context) {
    // Constant bindings: skip all collection/nested/map special handling.
    if (context.constant != null) {
      return super.basic(context);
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
      if (context.field is MapField) {
        return _createMap(context, context.field as MapField);
      } else if (context.field is IterableField) {
        return _createIterable(context);
      } else if ((context.field is NestedField ||
              context.field is EnumField ||
              context.field is PrimitiveField) &&
          context.extraMappingMethod != null) {
        return _mapFieldWithMethod(context, context.extraMappingMethod!);
      }
    }

    return basicExpression;
  }

  Expression _createMap(
    ExpressionContext context,
    MapField field,
  ) {
    final basicExpression = super.basic(context);
    final hasValueConverter = context.extraMappingMethod != null;

    final mapProperty = field.nullable
        ? basicExpression.nullSafeProperty('map')
        : basicExpression.property('map');

    if (!hasValueConverter) {
      // No conversion needed -- identity map
      return mapProperty.call([
        Method((b) {
          b.requiredParameters.add(Parameter((b) => b..name = 'key'));
          b.requiredParameters.add(Parameter((b) => b..name = 'value'));
          b.body = refer('MapEntry').newInstance([
            refer('key'),
            refer('value'),
          ]).code;
        }).closure,
      ]);
    }

    // Value needs conversion via extraMappingMethod
    return mapProperty.call([
      Method((b) {
        b.requiredParameters.add(Parameter((b) => b..name = 'key'));
        b.requiredParameters.add(Parameter((b) => b..name = 'value'));
        b.body = refer('MapEntry').newInstance([
          refer('key'),
          refer(context.extraMappingMethod!.name).call([refer('value')]),
        ]).code;
      }).closure,
    ]);
  }

  Expression _createIterable(ExpressionContext context) {
    final sourceField = context.field as IterableField;
    final targetField = context.counterpartField as IterableField;
    final basicExpression = super.basic(context);

    if (context.extraMappingMethod?.returnType?.isIterable == true) {
      return sourceField.nullable && !context.forceNonNull
          ? basicExpression.conditionalNull(
              refer(context.extraMappingMethod!.name).call(
                [basicExpression.nullChecked],
              ),
            )
          : refer(context.extraMappingMethod!.name).call([basicExpression]);
    }

    final mapProperty = sourceField.nullable
        ? basicExpression.nullSafeProperty('map')
        : basicExpression.property('map');
    final cloneExpression = mapProperty.call([
      Method(
        (b) {
          final itemName = 'item';
          final itemRefer = refer(itemName);

          b.requiredParameters.add(
            Parameter(
              (b) => b..name = itemName,
            ),
          );
          b.body = context.extraMappingMethod != null
              ? refer(context.extraMappingMethod!.name).call([itemRefer]).code
              : itemRefer.code;
        },
      ).closure,
    ]);

    if (targetField.type.isList) {
      return cloneExpression.propertyToList();
    } else if (targetField.type.isSet) {
      return cloneExpression.propertyToSet();
    } else if (targetField.type.isDartCoreIterable) {
      return cloneExpression;
    }

    return basicExpression;
  }

  Expression _mapFieldWithMethod(
    ExpressionContext context,
    MappingMethod extraMethod,
  ) {
    final sourceExpression = super.sourceOnly(context);

    Expression buildDefaultExpr() => context.counterpartField.type.isDartCoreString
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
