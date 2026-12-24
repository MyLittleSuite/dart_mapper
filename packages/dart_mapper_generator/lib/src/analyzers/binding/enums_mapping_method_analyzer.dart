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

import 'package:analyzer/dart/element/element.dart';
import 'package:dart_mapper/dart_mapper.dart';
import 'package:dart_mapper_generator/src/analyzers/analyzer.dart';
import 'package:source_gen/source_gen.dart' show InvalidGenerationSourceError;
import 'package:dart_mapper_generator/src/analyzers/contexts/analyzer_context.dart';
import 'package:dart_mapper_generator/src/analyzers/contexts/bindings_analyzer_context.dart';
import 'package:dart_mapper_generator/src/exceptions/too_many_enum_mapping_method_parameters_error.dart';
import 'package:dart_mapper_generator/src/exceptions/unknown_source_class_error.dart';
import 'package:dart_mapper_generator/src/exceptions/unknown_target_class_error.dart';
import 'package:dart_mapper_generator/src/extensions/dart_type.dart';
import 'package:dart_mapper_generator/src/extensions/element.dart';
import 'package:dart_mapper_generator/src/extensions/interface_element.dart';
import 'package:dart_mapper_generator/src/models/binding.dart';
import 'package:dart_mapper_generator/src/models/field/field.dart';
import 'package:dart_mapper_generator/src/models/instance.dart';

class EnumsMappingMethodAnalyzer extends Analyzer<List<Binding>> {
  /// The sources that are not values of the source type.
  static const _sourceSentinels = {
    ValueMapping.anyRemaining,
    ValueMapping.anyUnmapped,
    ValueMapping.nullValue,
  };

  @override
  List<Binding> analyze(AnalyzerContext context) {
    if (context is! BindingsAnalyzerContext) {
      throw ArgumentError('context must be a BindingsAnalyzerContext');
    }

    if (context.method.formalParameters.length != 1) {
      throw TooManyEnumMappingMethodParametersError(
        mapperClass: context.mapperClass,
        method: context.method,
      );
    }

    final sourceType = context.method.formalParameters.first.type;
    final targetType = context.method.returnType;

    _validateValueMappings(context);

    if (targetType.isEnum && sourceType.isEnum) {
      return _bindTwoEnums(context);
    } else if (targetType.isEnum) {
      return _transformToEnum(context);
    } else if (sourceType.isEnum) {
      return _transformToRaw(context);
    }

    throw UnsupportedError(
      'Unknown enum mapping method between target: $targetType and source: $sourceType',
    );
  }

  List<Binding> _bindTwoEnums(BindingsAnalyzerContext context) {
    final bindings = <Binding>[];
    final enumValuesMap = context.enumValues;

    final sourceType = context.method.formalParameters.first.type;
    final sourceElement = sourceType.element?.interfaceElementOrNull;
    if (sourceElement == null) {
      throw UnknownSourceClassError(
        mapperClass: context.mapperClass,
        method: context.method,
      );
    }

    final targetReturnType = context.method.returnType;
    final targetEnum = targetReturnType.element?.interfaceElementOrNull;
    if (targetEnum == null) {
      throw UnknownTargetClassError(
        mapperClass: context.mapperClass,
        method: context.method,
      );
    }

    for (final sourceValue in sourceElement.enumValues) {
      final targetName = enumValuesMap[sourceValue.name] ?? sourceValue.name;

      if (targetName != null) {
        // <THROW_ERROR> is not a value of the target enum: it is kept as the
        // target name, for the processor to render the error.
        final resolvedTargetName = targetName == ValueMapping.throwError
            ? targetName
            : targetEnum.getEnumValue(targetName)?.name;

        if (sourceElement.name != null &&
            sourceValue.name != null &&
            targetEnum.name != null &&
            resolvedTargetName != null) {
          final sourceField = Field.from(
            name: sourceValue.name!,
            type: sourceType,
            instance: Instance(name: sourceElement.name!),
          );
          final targetField = Field.from(
            name: resolvedTargetName,
            type: targetReturnType,
            instance: Instance(name: targetEnum.name!),
          );

          bindings.add(
            Binding(
              source: sourceField,
              target: targetField,
            ),
          );
        }
      }
    }

    _validateUnmappedSourceValues(context, sourceElement, bindings);

    return bindings;
  }

  List<Binding> _transformToEnum(BindingsAnalyzerContext context) {
    final bindings = <Binding>[];
    final enumValuesMap = context.enumValuesReversed;

    final sourceType = context.method.formalParameters.first.type;
    final sourceElement = sourceType.element?.classElementOrNull;
    if (sourceElement == null) {
      throw UnknownSourceClassError(
        mapperClass: context.mapperClass,
        method: context.method,
      );
    }

    final targetReturnType = context.method.returnType;
    final targetEnum = targetReturnType.element?.interfaceElementOrNull;
    if (targetEnum == null) {
      throw UnknownTargetClassError(
        mapperClass: context.mapperClass,
        method: context.method,
      );
    }

    for (final targetValue in targetEnum.enumValues) {
      // Use user-provided @ValueMapping sources; if none provided and source is
      // String, auto-populate from .name. For non-String sources (e.g. int),
      // only user-provided @ValueMapping bindings are created — .index-based or
      // other mappings must be explicit. Sentinel sources are not values: they
      // drive the null and wildcard cases, not explicit bindings.
      final userSourceValues = (enumValuesMap[targetValue.name] ?? [])
          .where((source) => !_sourceSentinels.contains(source));
      final effectiveSourceValues = userSourceValues.isNotEmpty
          ? userSourceValues
          : [
              // A name mapped explicitly to something else is not matched.
              if (sourceType.isDartCoreString &&
                  targetValue.name != null &&
                  !context.enumValues.containsKey(targetValue.name))
                targetValue.name!,
            ];

      for (final sourceClassValue in effectiveSourceValues) {
        if (sourceElement.name != null &&
            targetEnum.name != null &&
            targetValue.name != null) {
          final sourceField = Field.from(
            name: sourceClassValue,
            type: sourceType,
            instance: Instance(name: sourceElement.name!),
          );
          final targetField = Field.from(
            name: targetValue.name!,
            type: targetReturnType,
            instance: Instance(name: targetEnum.name!),
          );

          bindings.add(
            Binding(
              source: sourceField,
              target: targetField,
            ),
          );
        }
      }
    }

    final errorSourceValues = (enumValuesMap[ValueMapping.throwError] ?? [])
        .where((source) => !_sourceSentinels.contains(source));
    for (final sourceClassValue in errorSourceValues) {
      bindings.add(
        Binding(
          source: Field.from(name: sourceClassValue, type: sourceType),
          target: Field.from(
            name: ValueMapping.throwError,
            type: targetReturnType,
          ),
        ),
      );
    }

    return bindings;
  }

  List<Binding> _transformToRaw(BindingsAnalyzerContext context) {
    final bindings = <Binding>[];
    final enumValuesMap = context.enumValues;

    final sourceType = context.method.formalParameters.first.type;
    final sourceEnum = sourceType.element?.interfaceElementOrNull;
    if (sourceEnum == null) {
      throw UnknownSourceClassError(
        mapperClass: context.mapperClass,
        method: context.method,
      );
    }

    final targetReturnType = context.method.returnType;
    final targetElement = targetReturnType.element?.classElementOrNull;
    if (targetElement == null) {
      throw UnknownTargetClassError(
        mapperClass: context.mapperClass,
        method: context.method,
      );
    }

    for (final sourceValue in sourceEnum.enumValues) {
      if (sourceValue.name != null) {
        final targetClassValue = switch (enumValuesMap[sourceValue.name!]) {
          null => targetReturnType.isDartCoreString ? sourceValue.name! : null,
          String() => enumValuesMap[sourceValue.name!],
        };

        if (targetClassValue != null &&
            sourceEnum.name != null &&
            targetElement.name != null) {
          final sourceField = Field.from(
            name: sourceValue.name!,
            type: sourceType,
            instance: Instance(name: sourceEnum.name!),
          );
          final targetField = Field.from(
            name: targetClassValue.toString(),
            type: targetReturnType,
            instance: Instance(name: targetElement.name!),
          );

          bindings.add(Binding(
            source: sourceField,
            target: targetField,
          ));
        }
      }
    }

    _validateUnmappedSourceValues(context, sourceEnum, bindings);

    return bindings;
  }

  /// Rejects the invalid `@ValueMapping`s of the method, whatever the mapping
  /// direction.
  void _validateValueMappings(BindingsAnalyzerContext context) {
    final method = context.method;
    final sourceType = method.formalParameters.first.type;
    final targetType = method.returnType;
    final enumValues = context.enumValues;

    if (enumValues.containsKey(ValueMapping.throwError)) {
      throw InvalidGenerationSourceError(
        '<THROW_ERROR> cannot be used as a source. '
        'Use it as the target of the value that must throw an error.',
        element: method,
      );
    }

    for (final mapping in context.valueMappings) {
      if (mapping.errorMessage != null &&
          mapping.target != ValueMapping.throwError) {
        throw InvalidGenerationSourceError(
          'errorMessage requires the <THROW_ERROR> target, but the '
          "@ValueMapping of source '${mapping.source}' has target "
          "'${mapping.target}'. "
          'Use target: ValueMapping.throwError or remove errorMessage.',
          element: method,
        );
      }
    }

    // Cannot use both sentinels on same method.
    if (enumValues.containsKey(ValueMapping.anyRemaining) &&
        enumValues.containsKey(ValueMapping.anyUnmapped)) {
      throw InvalidGenerationSourceError(
        '<ANY_REMAINING> and <ANY_UNMAPPED> cannot be used on the same method. '
        'Use <ANY_REMAINING> to map to a default value, or <ANY_UNMAPPED> to map to null.',
        element: method,
      );
    }

    // <ANY_UNMAPPED> yields null, unless it throws.
    final anyUnmappedTarget = context.anyUnmappedTarget;
    if (anyUnmappedTarget != null &&
        anyUnmappedTarget != ValueMapping.throwError &&
        !targetType.isNullable) {
      throw InvalidGenerationSourceError(
        '<ANY_UNMAPPED> requires a nullable return type. '
        'Change the return type to a nullable type '
        '(e.g., ${targetType.displayString}?).',
        element: method,
      );
    }

    if (enumValues.containsKey(ValueMapping.nullValue) &&
        !sourceType.isNullable) {
      throw InvalidGenerationSourceError(
        '<NULL> source requires a nullable source type. '
        'Change the parameter type to nullable '
        '(e.g., ${sourceType.displayString}?).',
        element: method,
      );
    }
  }

  /// Rejects the values of [sourceEnum] without a binding, unless a fallback
  /// covers them. Only an enum source has a known set of values. The static
  /// aliases of a Dart enum are not values of their own; the values of a
  /// built_value `EnumClass` are plain static fields.
  void _validateUnmappedSourceValues(
    BindingsAnalyzerContext context,
    InterfaceElement sourceEnum,
    List<Binding> bindings,
  ) {
    if (context.anyRemainingTarget != null ||
        context.anyUnmappedTarget != null) {
      return;
    }

    final mappedSourceNames = bindings.map((b) => b.source.name).toSet();
    final unmappedSourceValues = sourceEnum.enumValues
        .where((value) => sourceEnum is! EnumElement || value.isEnumConstant)
        .map((value) => value.name)
        .whereType<String>()
        .toSet()
        .difference(mappedSourceNames);

    if (unmappedSourceValues.isNotEmpty) {
      throw InvalidGenerationSourceError(
        'Unmapped source enum values: ${unmappedSourceValues.join(', ')}. '
        'Provide @ValueMapping for each value or use '
        '<ANY_REMAINING>/<ANY_UNMAPPED> as a default fallback.',
        element: context.method,
      );
    }
  }
}
