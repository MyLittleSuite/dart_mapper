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

import 'package:dart_mapper_generator/src/analyzers/analyzer.dart';
import 'package:dart_mapper_generator/src/analyzers/contexts/analyzer_context.dart';
import 'package:dart_mapper_generator/src/analyzers/contexts/field_analyzer_context.dart';
import 'package:dart_mapper_generator/src/analyzers/contexts/fields_analyzer_context.dart';
import 'package:dart_mapper_generator/src/models/binding.dart';
import 'package:dart_mapper_generator/src/models/field/field.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapping/mapping_parameter.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapping/method/external_mapping_method.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapping/method/generated_private_mapping_method.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapping/method/internal_mapping_method.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapping/method/bases/mapping_method.dart';
import 'package:dart_mapper_generator/src/models/mapper_usage.dart';
import 'package:dart_mapper_generator/src/models/mapping_behavior.dart';

class ExtraMappingMethodAnalyzer extends Analyzer<MappingMethod?> {
  final Analyzer<MappingBehavior> mappingBehaviorAnalyzer;

  const ExtraMappingMethodAnalyzer({
    required this.mappingBehaviorAnalyzer,
  });

  @override
  MappingMethod? analyze(AnalyzerContext context) {
    if (context is! FieldsAnalyzerContext) {
      throw ArgumentError('context must be a FieldsAnalyzerContext');
    }

    var source = context.source;
    var target = context.target;
    var isItem = false;

    // Try a whole converter before descending into elements or map values.
    // The expression factory follows the same pairs to emit the call.
    while (true) {
      final method = _findMethod(context, source, target, isItem: isItem);
      if (method != null) return method;

      final items = collectionItems(source, target);
      if (items == null) break;
      (source, target) = items;
      isItem = true;
    }

    // Only classes and enums can be mapped by a generated private method.
    if (!_canGenerate(source) || !_canGenerate(target)) return null;

    final sourceFields = _getNestedFields(source);
    final targetFields = _getNestedFields(target);
    final bindings = <Binding>[];
    for (final targetField in targetFields) {
      final field = sourceFields
          .where((sourceField) => sourceField.name == targetField.name)
          .firstOrNull;

      if (field != null) {
        final extraMappingMethod = analyze(
          FieldsAnalyzerContext(
            mapperAnnotation: context.mapperAnnotation,
            mapperUsages: context.mapperUsages,
            internalMapperUsages: context.internalMapperUsages,
            mapperClass: context.mapperClass,
            importAliases: context.importAliases,
            source: field,
            target: targetField,
          ),
        );

        bindings.add(
          Binding(
            source: field,
            target: targetField,
            extraMappingMethod: extraMappingMethod,
          ),
        );
      }
    }

    final behavior = mappingBehaviorAnalyzer.analyze(
      FieldAnalyzerContext(
        mapperAnnotation: context.mapperAnnotation,
        mapperUsages: context.mapperUsages,
        internalMapperUsages: context.internalMapperUsages,
        mapperClass: context.mapperClass,
        importAliases: context.importAliases,
        field: target,
      ),
    );

    return GeneratedPrivateMappingMethod(
      context: context,
      returnType: target.type,
      parameters: [
        MappingParameter(
          field: source,
          isNullable: source.nullable,
        ),
      ],
      optionalReturn: target.nullable,
      bindings: bindings,
      behavior: behavior,
    );
  }

  static MappingMethod? _findMethod(
    AnalyzerContext context,
    Field source,
    Field target, {
    required bool isItem,
  }) {
    MapperUsage? find({required bool internally}) {
      final method = context.findUsage(
        target.type,
        [source.type],
        internally: internally,
        useNullabilityForParams: isItem,
        useNullabilityForReturn: isItem,
      );
      if (method != null) return method;

      if (isItem) {
        final library = context.mapperClass.library;
        final system = library.typeSystem;
        final result = system.promoteToNonNull(target.type);

        // Prefer a converter taking the exact source type, even if its
        // non-null result will be used for a nullable target.
        if (target.nullable) {
          final acceptsSource = context.findUsage(
            result,
            [source.type],
            internally: internally,
          );
          if (acceptsSource != null) return acceptsSource;
        }

        // T can be passed to T?. The reverse needs a null guard, which is
        // only valid for a nullable target. Keep type arguments unchanged.
        if (source.nullable && !target.nullable) return null;
        final parameter = source.nullable
            ? system.promoteToNonNull(source.type)
            : system.leastUpperBound(
                source.type, library.typeProvider.nullType);
        final acceptsTarget = context.findUsage(
          target.type,
          [parameter],
          internally: internally,
        );
        if (acceptsTarget != null || !target.nullable) return acceptsTarget;
        return context.findUsage(result, [parameter], internally: internally);
      }

      // Preserve the field-based lookup for a direct mapping.
      return context.findUsage(
        target.type,
        _getNestedFields(source)
            .map((field) => field.type)
            .toList(growable: false),
        internally: internally,
        useNullabilityForReturn: false,
      );
    }

    final external = find(internally: false);
    if (external != null) return ExternalMappingMethod(mapperUsage: external);

    final internal = find(internally: true);
    return internal == null
        ? null
        : InternalMappingMethod(mapperUsage: internal);
  }

  static bool _canGenerate(Field field) =>
      field is NestedField || field is EnumField;

  static List<Field> _getNestedFields(Field field) => switch (field) {
        NestedField(:final fields) => fields,
        EnumField(:final values) => values,
        _ => [],
      };
}
