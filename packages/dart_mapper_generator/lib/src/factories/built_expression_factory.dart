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
    // Constant bindings: skip all collection/nested/map special handling.
    if (context.constant != null) {
      return super.basic(context);
    }

    if (context.expressionMappingMethod == null) {
      final targetType = context.counterpartField.type;

      // A collection of fast_immutable_collections has no builder: the
      // property is assigned as in any other class.
      if (targetType.isFicCollection) {
        return defaultFactory.create(context);
      }

      if (context.field is MapField) {
        final basicExpression = super.basic(context);
        final convertedMap = defaultFactory.create(context);

        final builtMapExpression = refer('MapBuilder').call([
          convertedMap,
        ]);

        return (context.field.nullable)
            ? basicExpression.isNotNull.conditional(
          builtMapExpression,
          literalNull,
        )
            : builtMapExpression;
      } else if (context.field is IterableField) {
        final basicExpression = super.basic(context);
        final isSet = targetType.isBuiltSet ||
            (!targetType.isBuiltList && context.field.type.isSet);

        if (context.field.type.isIterable) {
          final cloneExpression = refer(
            isSet ? 'SetBuilder' : 'ListBuilder',
          ).call(
            [
              context.field.nullable
                  ? defaultFactory
                      .create(context)
                      .ifNullThen(literal(isSet ? {} : []))
                  : defaultFactory.create(context),
            ],
          );

          return (context.field.nullable)
              ? basicExpression.isNotNull.conditional(
            cloneExpression,
            literalNull,
          )
              : cloneExpression;
        }
      } else if ((context.field is NestedField ||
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
}
