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
import 'package:source_gen/source_gen.dart' show InvalidGenerationSourceError;
import 'package:dart_mapper_generator/src/extensions/class_element.dart';
import 'package:dart_mapper_generator/src/extensions/dart_type.dart';
import 'package:dart_mapper_generator/src/extensions/element.dart';
import 'package:dart_mapper_generator/src/factories/expression_factory.dart';
import 'package:dart_mapper_generator/src/misc/blocks.dart';
import 'package:dart_mapper_generator/src/misc/expressions.dart';
import 'package:dart_mapper_generator/src/models/binding.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapping/method/bases/bindable_mapping_method.dart';
import 'package:dart_mapper_generator/src/models/mapping_behavior.dart';
import 'package:dart_mapper_generator/src/processors/component_processor.dart';
import 'package:dart_mapper_generator/src/strategies/strategy_dispatcher.dart';

class BuiltMappingCodeProcessor extends ComponentProcessor<Code> {
  final StrategyDispatcher<MappingBehavior, ExpressionFactory>
      expressionStrategyDispatcher;

  const BuiltMappingCodeProcessor({
    required this.expressionStrategyDispatcher,
  });

  @override
  Code process(ProcessorContext context) {
    if (context is! ProcessorMethodContext) {
      throw ArgumentError(
        'Invalid context type. Expected ProcessorMethodContext.',
      );
    }

    final method = context.currentMethod;
    final targetClass = method.returnType!.element!.classElement;
    final targetConstructor = targetClass.mainConstructor;

    return Block(
      (builder) {
        if (method.optionalReturn) {
          for (final parameter in method.parameters) {
            builder.statements.addAll(
              earlyReturnIfNull(parameter.field.name).statements,
            );
          }
        }

        final reserved = {
          ...context.importAliases.values,
          for (final parameter in method.parameters) parameter.field.name,
        };
        Expression targetInstance;

        if (method.isOverride) {
          targetInstance = refer(
            context.resolveConstructor(targetConstructor),
          ).newInstance([
            builderClosure(
              method.bindings
                  .map(
                    (b) => (
                      b.target.name,
                      _buildExpression(method, b, context),
                    ),
                  )
                  .toList(growable: false),
              reserved: reserved,
            ),
          ]);
        } else {
          targetInstance = refer([
            context.resolveConstructor(targetConstructor),
            'Builder',
          ].join())
              .newInstance([])
              .cascade('replace')
              .call([
                refer(
                  context.resolveConstructor(targetConstructor),
                ).newInstance([
                  builderClosure(
                    method.bindings
                        .map(
                          (b) => (
                            b.target.name,
                            _buildExpression(method, b, context),
                          ),
                        )
                        .toList(growable: false),
                    reserved: reserved,
                  ),
                ])
              ]);
        }

        builder.addExpression(targetInstance.returned);
      },
    );
  }

  Expression _buildExpression(
    BindableMappingMethod method,
    Binding binding,
    ProcessorContext context,
  ) {
    final targetClass = method.returnType!.element!.classElement;

    var result = expressionStrategyDispatcher.get(method.behavior).create(
          ExpressionContext(
            field: binding.source,
            origin: FieldOrigin.source,
            counterpartField: binding.target,
            currentMethod: method,
            ignored: binding.ignored,
            forceNonNull: binding.forceNonNull,
            expressionMappingMethod: binding.expressionMappingMethod,
            importAliases: context.importAliases,
            library: context.library,
            extraMappingMethod: binding.extraMappingMethod,
            defaultValue: binding.defaultValue,
            constant: binding.constant,
            expression: binding.expression,
            conditionExpression: binding.conditionExpression,
            accessChain: binding.accessChain,
            sources: binding.sources,
            sourceAccessChains: binding.sourceAccessChains,
          ),
        );

    // Ternary wrapping for conditionExpression (D-07)
    if (binding.conditionExpression != null) {
      final isTargetNullable = binding.target.nullable;
      if (!isTargetNullable && binding.defaultValue == null) {
        throw InvalidGenerationSourceError(
          "conditionExpression on non-nullable target '${binding.target.name}': "
          "requires a defaultValue or a nullable target type.\n"
          "Fix: Add defaultValue: '...' to the @Mapping annotation, or make the target field nullable.",
          element: targetClass,
        );
      }
      final condition = CodeExpression(
          Code(resolveConditionExpression(binding.conditionExpression!)));
      Expression falseExpr = binding.defaultValue != null
          ? (binding.target.type.isDartCoreString
              ? literalString(binding.defaultValue!)
              : CodeExpression(Code(binding.defaultValue!)))
          : literalNull;
      // The builder setters take builders: a built value and the built
      // collections are wrapped in theirs. A `null` default needs none.
      if (binding.defaultValue != null &&
          binding.defaultValue!.trim() != 'null') {
        final targetType = binding.target.type;
        final collectionBuilder = targetType.isBuiltList
            ? 'ListBuilder'
            : targetType.isBuiltSet
                ? 'SetBuilder'
                : targetType.isBuiltMap
                    ? 'MapBuilder'
                    : null;

        if (collectionBuilder != null) {
          falseExpr = refer(
            context.resolveSibling(targetType, collectionBuilder),
          ).call([falseExpr]);
        } else if (targetType.isBuiltValue) {
          final constructor = targetType.element!.classElement.mainConstructor;
          falseExpr = refer(
            [context.resolveConstructor(constructor), 'Builder'].join(),
          ).newInstance([]).cascade('replace').call([falseExpr]).parenthesized;
        }
      }
      result = condition.conditional(result, falseExpr);
    }

    return result;
  }
}
