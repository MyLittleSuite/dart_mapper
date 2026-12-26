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

import 'package:code_builder/code_builder.dart' hide Field;
import 'package:dart_mapper/dart_mapper.dart';
import 'package:dart_mapper_generator/src/exceptions/unknown_return_type_error.dart';
import 'package:dart_mapper_generator/src/extensions/dart_type.dart';
import 'package:dart_mapper_generator/src/extensions/element.dart';
import 'package:dart_mapper_generator/src/factories/expression_factory.dart';
import 'package:dart_mapper_generator/src/misc/expressions.dart';
import 'package:dart_mapper_generator/src/misc/strings.dart';
import 'package:dart_mapper_generator/src/models/field/field.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapping/method/defined_mapping_method.dart';
import 'package:dart_mapper_generator/src/models/mapping_behavior.dart';
import 'package:dart_mapper_generator/src/processors/component_processor.dart';
import 'package:dart_mapper_generator/src/strategies/strategy_dispatcher.dart';

class EnumMappingCodeProcessor extends ComponentProcessor<Code> {
  final StrategyDispatcher<MappingBehavior, ExpressionFactory>
      expressionStrategyDispatcher;

  EnumMappingCodeProcessor({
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
    final methodBindings = method.bindings;

    final targetEnum = method.returnType?.element?.interfaceElementOrNull;
    if (targetEnum == null) {
      throw UnknownReturnTypeError(
        mapperClass: context.mapperClass,
        method: method,
      );
    }

    final sourceField = method.parameters.first.field;
    // A raw type (String, int, ...) on the target side is not the enum.
    final enumDisplayName = method.returnType!.isEnum
        ? targetEnum.displayName
        : sourceField.type.element?.displayName ?? targetEnum.displayName;
    final unknownValueError = throwArgumentError(
      'Unknown value for enum ${escapeLiteral(enumDisplayName)}: '
      '{${interpolate(sourceField.name)}}',
    );
    final definedMethod = method is DefinedMappingMethod ? method : null;
    final expressionFactory = expressionStrategyDispatcher.get(method.behavior);

    // Sentinel-driven cases (<NULL> source, <ANY_REMAINING>, <ANY_UNMAPPED>)
    // carry a target *name* rather than a Binding. Route them through the
    // expression factory like every other case, so the target type — enum,
    // String, num — decides how the value is rendered.
    Expression sentinelTarget(String targetName) => expressionFactory.create(
          ExpressionContext(
            field: Field.from(
              name: targetName,
              type: method.returnType!,
            ),
            origin: FieldOrigin.target,
            counterpartField: sourceField,
            currentMethod: method,
            importAliases: context.importAliases,
            library: context.library,
          ),
        );

    // The error of a `<THROW_ERROR>` target: the custom message declared for
    // the source, or the default error.
    Expression errorOf(String sourceName, {Expression? defaultError}) {
      final message = definedMethod?.valueErrorMessages[sourceName];
      return message != null
          ? throwArgumentError(escapeLiteral(message))
          : defaultError ?? unknownValueError;
    }

    return Block(
      (b) => b
        ..addExpression(
          returnSwitch(
            refer(sourceField.name),
            cases: [
              if (sourceField.nullable)
                (
                  literal(null),
                  switch (definedMethod?.nullSourceTarget) {
                    ValueMapping.throwError => errorOf(
                        ValueMapping.nullValue,
                        defaultError:
                            throwArgumentErrorNotNull(sourceField.name),
                      ),
                    final target? => sentinelTarget(target),
                    null when method.optionalReturn => literal(null),
                    null => throwArgumentErrorNotNull(sourceField.name),
                  },
                ),
              ...methodBindings.map((binding) {
                final sourceValue = expressionFactory.create(
                  ExpressionContext(
                    field: binding.source,
                    origin: FieldOrigin.source,
                    counterpartField: binding.target,
                    currentMethod: method,
                    importAliases: context.importAliases,
                    library: context.library,
                  ),
                );
                final targetValue =
                    binding.target.name == ValueMapping.throwError
                        ? errorOf(binding.source.name)
                        : expressionFactory.create(
                            ExpressionContext(
                              field: binding.target,
                              origin: FieldOrigin.target,
                              counterpartField: binding.source,
                              currentMethod: method,
                              importAliases: context.importAliases,
                              library: context.library,
                            ),
                          );

                return (sourceValue, targetValue);
              }),
            ],
            ignoreUnreachableCode: true,
            otherwise: switch ((
              definedMethod?.anyRemainingTarget,
              definedMethod?.anyUnmappedTarget,
            )) {
              (ValueMapping.throwError, _) =>
                errorOf(ValueMapping.anyRemaining),
              (final target?, _) => sentinelTarget(target),
              (null, ValueMapping.throwError) =>
                errorOf(ValueMapping.anyUnmapped),
              (null, final target?) => sentinelTarget(target),
              _ when method.optionalReturn => literal(null),
              _ => unknownValueError,
            },
          ).returned,
        ),
    );
  }
}
