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
import 'package:dart_mapper_generator/src/extensions/dart_type.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapping/method/bases/bindable_mapping_method.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapping/method/bases/mapping_method.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapping/method/callable_mapping_method.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapping/method/external_mapping_method.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapping/method/internal_mapping_method.dart';
import 'package:dart_mapper_generator/src/models/mapping_behavior.dart';

extension MappingMethodExtension on MappingMethod {
  /// The type of the first parameter of this method, when known.
  DartType? get firstParameterType => switch (this) {
        ExternalMappingMethod(:final mapperUsage) =>
          mapperUsage.parameters.firstOrNull?.field.type,
        InternalMappingMethod(:final mapperUsage) =>
          mapperUsage.parameters.firstOrNull?.field.type,
        BindableMappingMethod(:final parameters) =>
          parameters.firstOrNull?.field.type,
        CallableMappingMethod(:final parameters) =>
          parameters.firstOrNull?.field.type,
        _ => null,
      };

  /// Whether this method takes a value of the given [type], regardless of its
  /// nullability.
  bool convertsFrom(DartType type) => _isSame(firstParameterType, type);

  /// Whether this method returns a value of the given [type], regardless of
  /// its nullability.
  bool convertsTo(DartType type) => _isSame(returnType, type);

  static bool _isSame(DartType? a, DartType b) {
    final system = (a?.element ?? b.element)?.library?.typeSystem;

    return a != null &&
        system != null &&
        system.promoteToNonNull(a) == system.promoteToNonNull(b);
  }

  /// Whether this method returns the builder of a built_value class instead
  /// of the class itself, as the generated private methods do.
  bool get returnsBuilder => switch (this) {
        BindableMappingMethod(
          isOverride: false,
          :final behavior,
          :final returnType
        ) =>
          behavior == MappingBehavior.built ||
              (behavior == MappingBehavior.fromMap &&
                  returnType?.isBuiltValue == true),
        _ => false,
      };

  /// The type of the parameter at [index] of this method, when known: the
  /// callable, the mapper method (external or internal) or the bindable
  /// method it stands for.
  DartType? parameterTypeAt(int index) => switch (this) {
        ExternalMappingMethod(:final mapperUsage) =>
          mapperUsage.parameters.elementAtOrNull(index)?.field.type,
        InternalMappingMethod(:final mapperUsage) =>
          mapperUsage.parameters.elementAtOrNull(index)?.field.type,
        BindableMappingMethod(:final parameters) =>
          parameters.elementAtOrNull(index)?.field.type,
        CallableMappingMethod(:final parameters) =>
          parameters.elementAtOrNull(index)?.field.type,
        _ => null,
      };
}
