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

import 'package:dart_mapper/dart_mapper.dart';
import 'package:dart_mapper_generator/src/analyzers/contexts/method_analyzer_context.dart';
import 'package:dart_mapper_generator/src/exceptions/invalid_comma_separated_source_error.dart';
import 'package:dart_mapper_generator/src/exceptions/invalid_mapping_combination_error.dart';
import 'package:dart_mapper_generator/src/extensions/annotations.dart';
import 'package:dart_mapper_generator/src/misc/nested_targets.dart';
import 'package:dart_mapper_generator/src/models/annotations/resolved_mapping.dart';
import 'package:dart_mapper_generator/src/models/annotations/resolved_value_mapping.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapping/method/callable_mapping_method.dart';

class BindingsAnalyzerContext extends MethodAnalyzerContext {
  final Iterable<ResolvedMapping>? inheritedRenaming;
  final Iterable<ResolvedMapping>? inheritedRenamingReversed;

  const BindingsAnalyzerContext({
    required super.mapperAnnotation,
    required super.mapperUsages,
    required super.internalMapperUsages,
    required super.mapperClass,
    required super.method,
    required super.importAliases,
    this.inheritedRenaming,
    this.inheritedRenamingReversed,
  });

  Map<String, List<String>> get renamingMap => _renamingMappings
          .where((annotation) => annotation.source != null)
          .fold<Map<String, List<String>>>({}, (map, element) {
        map.update(
          element.source!,
          (targets) => targets..add(element.target),
          ifAbsent: () => [element.target],
        );
        return map;
      });

  Map<String, String> get renamingMapReversed => Map.fromEntries(
        renamingMap.entries.expand(
          (entry) => entry.value.map((target) => MapEntry(target, entry.key)),
        ),
      );

  Map<String, String> get defaultValueMap => Map.fromEntries(
        _renamingMappings
            .where((annotation) => annotation.defaultValue != null)
            .map(
              (annotation) =>
                  MapEntry(annotation.target, annotation.defaultValue!),
            ),
      );

  Map<String, String> get constantMap => Map.fromEntries(
        _renamingMappings
            .where((annotation) => annotation.constant != null)
            .map(
              (annotation) => MapEntry(annotation.target, annotation.constant!),
            ),
      );

  /// The `qualifiedBy` of every target that sets one (`'method'` or
  /// `'Class.method'`), inherited ones included.
  Map<String, String> get qualifiedByMap => Map.fromEntries(
        _renamingMappings
            .where((annotation) => annotation.qualifiedBy != null)
            .map(
              (annotation) =>
                  MapEntry(annotation.target, annotation.qualifiedBy!),
            ),
      );

  Map<String, String> get expressionMap => Map.fromEntries(
        _renamingMappings
            .where((annotation) => annotation.expression != null)
            .map(
              (annotation) =>
                  MapEntry(annotation.target, annotation.expression!),
            ),
      );

  Map<String, String> get conditionExpressionMap => Map.fromEntries(
        _renamingMappings
            .where((annotation) => annotation.conditionExpression != null)
            .map(
              (annotation) =>
                  MapEntry(annotation.target, annotation.conditionExpression!),
            ),
      );

  /// Every target configured by the effective `@Mapping` annotations.
  Set<String> get configuredTargets =>
      _renamingMappings.map((annotation) => annotation.target).toSet();

  /// Rejects invalid dotted targets (see [validateNestedTargetPaths]).
  void validateNestedTargets() =>
      validateNestedTargetPaths(configuredTargets, element: method);

  /// Rejects conflicting settings of a target. The effective `@Mapping`
  /// annotations (inherited ones overridden by the method's own) are combined
  /// by target first, so that a conflict split across separate annotations
  /// (`callable` in one, `defaultValue` in another) is rejected as well
  /// instead of silently dropping one of the settings.
  void validateMappingCombinations() {
    for (final annotation in _combinedByTarget(_renamingMappings)) {
      _validateMappingCombination(annotation);
    }
  }

  /// One [ResolvedMapping] per target, with the settings of every annotation
  /// of that target.
  Iterable<ResolvedMapping> _combinedByTarget(
    Iterable<ResolvedMapping> annotations,
  ) {
    final byTarget = <String, List<ResolvedMapping>>{};
    for (final annotation in annotations) {
      byTarget.putIfAbsent(annotation.target, () => []).add(annotation);
    }

    return byTarget.entries.map((entry) {
      final group = entry.value;
      if (group.length == 1) {
        return group.single;
      }

      T? first<T>(T? Function(ResolvedMapping annotation) read) =>
          group.map(read).whereType<T>().firstOrNull;

      return ResolvedMapping(
        target: entry.key,
        source: first((a) => a.source),
        ignore: group.any((a) => a.ignore),
        forceNonNull: group.any((a) => a.forceNonNull),
        callable: first((a) => a.callable),
        defaultValue: first((a) => a.defaultValue),
        constant: first((a) => a.constant),
        expression: first((a) => a.expression),
        conditionExpression: first((a) => a.conditionExpression),
        qualifiedBy: first((a) => a.qualifiedBy),
      );
    });
  }

  void _validateMappingCombination(ResolvedMapping annotation) {
    if (annotation.qualifiedBy != null) {
      final conflicting = [
        if (annotation.callable != null) 'callable',
        if (annotation.expression != null) 'expression',
        if (annotation.constant != null) 'constant',
        if (annotation.ignore) 'ignore',
      ];
      if (conflicting.isNotEmpty) {
        throw InvalidMappingCombinationError(
          target: annotation.target,
          conflictDescription:
              'qualifiedBy cannot be combined with ${conflicting.first}',
          element: method,
        );
      }
    }
    if (annotation.constant != null) {
      if (annotation.source != null) {
        throw InvalidMappingCombinationError(
          target: annotation.target,
          conflictDescription: 'constant cannot be combined with source',
          element: method,
        );
      }
      if (annotation.defaultValue != null) {
        throw InvalidMappingCombinationError(
          target: annotation.target,
          conflictDescription: 'constant cannot be combined with defaultValue',
          element: method,
        );
      }
      if (annotation.callable != null) {
        throw InvalidMappingCombinationError(
          target: annotation.target,
          conflictDescription: 'constant cannot be combined with callable',
          element: method,
        );
      }
      if (annotation.ignore == true) {
        throw InvalidMappingCombinationError(
          target: annotation.target,
          conflictDescription: 'constant cannot be combined with ignore',
          element: method,
        );
      }
    }
    if (annotation.expression != null) {
      if (annotation.ignore) {
        throw InvalidMappingCombinationError(
          target: annotation.target,
          conflictDescription: 'expression cannot be combined with ignore',
          guidance:
              'Remove expression to skip the field or remove ignore to assign the expression.',
          element: method,
        );
      }
      if (annotation.source != null) {
        throw InvalidMappingCombinationError(
          target: annotation.target,
          conflictDescription: 'expression cannot be combined with source',
          element: method,
        );
      }
      if (annotation.defaultValue != null) {
        throw InvalidMappingCombinationError(
          target: annotation.target,
          conflictDescription:
              'expression cannot be combined with defaultValue',
          element: method,
        );
      }
      if (annotation.constant != null) {
        throw InvalidMappingCombinationError(
          target: annotation.target,
          conflictDescription: 'expression cannot be combined with constant',
          element: method,
        );
      }
      if (annotation.callable != null) {
        throw InvalidMappingCombinationError(
          target: annotation.target,
          conflictDescription: 'expression cannot be combined with callable',
          element: method,
        );
      }
    }
    if (annotation.conditionExpression != null) {
      if (annotation.constant != null) {
        throw InvalidMappingCombinationError(
          target: annotation.target,
          conflictDescription:
              'conditionExpression cannot be combined with constant',
          element: method,
        );
      }
      if (annotation.callable != null) {
        throw InvalidMappingCombinationError(
          target: annotation.target,
          conflictDescription:
              'conditionExpression cannot be combined with callable',
          element: method,
        );
      }
    }
    if (annotation.defaultValue != null && annotation.callable != null) {
      throw InvalidMappingCombinationError(
        target: annotation.target,
        conflictDescription: 'defaultValue cannot be combined with callable',
        element: method,
      );
    }
  }

  /// Rejects the settings that cannot be combined with a comma-separated
  /// source. A comma-separated source without `callable` is resolved through
  /// a mapper method (see `MethodSignatureLookup`), whose result is never
  /// unwrapped, so `forceNonNull` has no meaning there.
  void validateCommaSeparatedSource() {
    for (final annotation in _combinedByTarget(_renamingMappings)) {
      if (annotation.source != null &&
          annotation.source!.contains(',') &&
          annotation.callable == null &&
          annotation.forceNonNull) {
        throw InvalidCommaSeparatedSourceError(
          target: annotation.target,
          element: method,
        );
      }
    }
  }

  Set<String> get ignoredTargets => _renamingMappings
      .where((annotation) => annotation.ignore)
      .map((annotation) => annotation.target)
      .toSet();

  Set<String> get forceNonNullTargets => _renamingMappings
      .where((annotation) => annotation.forceNonNull)
      .map((annotation) => annotation.target)
      .toSet();

  Iterable<ResolvedValueMapping> get valueMappings =>
      ValueMappingAnnotation.load(method);

  Map<String, String> get enumValues => Map.fromEntries(
        valueMappings.map(
          (element) => MapEntry(element.source, element.target),
        ),
      );

  /// The custom `errorMessage` of every source that sets one.
  Map<String, String> get valueErrorMessages => Map.fromEntries(
        valueMappings
            .where((element) => element.errorMessage != null)
            .map((element) => MapEntry(element.source, element.errorMessage!)),
      );

  Map<String, List<String>> get enumValuesReversed =>
      enumValues.entries.fold<Map<String, List<String>>>(
        {},
        (previousValue, element) => previousValue
          ..update(
            element.value,
            (value) => value..add(element.key),
            ifAbsent: () => [element.key],
          ),
      );

  String? get anyRemainingTarget => enumValues[ValueMapping.anyRemaining];

  String? get anyUnmappedTarget => enumValues[ValueMapping.anyUnmapped];
  bool get hasAnyUnmapped => anyUnmappedTarget != null;

  String? get nullSourceTarget => enumValues[ValueMapping.nullValue];

  Map<String, CallableMappingMethod> get callableMap => Map.fromEntries(
        _renamingMappings
            .where((annotation) => annotation.callable != null)
            .map(
              (annotation) => MapEntry(
                annotation.target,
                CallableMappingMethod.from(annotation.callable!),
              ),
            ),
      );

  /// The effective `@Mapping` annotations of the method: a target mapped by
  /// the method itself overrides every inherited mapping of that target, so
  /// that inherited and own settings are never mixed.
  Iterable<ResolvedMapping> get _renamingMappings {
    final own = MappingAnnotation.load(method).toList();
    final ownTargets = own.map((annotation) => annotation.target).toSet();
    bool notOverridden(ResolvedMapping annotation) =>
        !ownTargets.contains(annotation.target);

    return [
      ...?inheritedRenaming?.where(notOverridden),
      ...?inheritedRenamingReversed?.where(notOverridden),
      ...own,
    ];
  }
}
