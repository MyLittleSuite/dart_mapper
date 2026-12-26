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

  /// Whether this method takes a value of the given [type]. The nullability is
  /// ignored, type arguments included, as in the lookup of the methods.
  bool convertsFrom(DartType type) =>
      firstParameterType?.same(type, useNullability: false) == true;

  /// Whether this method returns a value of the given [type]. The nullability
  /// is ignored, type arguments included, as in the lookup of the methods.
  bool convertsTo(DartType type) =>
      returnType?.same(type, useNullability: false) == true;

  /// Whether this method takes the whole collection [source] instead of its
  /// items. The parameter of a method named by `qualifiedBy` can be a
  /// supertype of the collection, such as `Iterable<int>` or `Object`.
  bool convertsWhole(DartType source, {DartType? target}) {
    if (convertsFrom(source)) return true;

    final parameter = firstParameterType;
    if (parameter == null || !_isAssignable(source, parameter)) return false;
    // A broad parameter such as Object also accepts the outer collection
    // of a nested item. Its result must fit the whole target in that case.
    if (target != null) return returnsWhole(target);

    final generics = source.asGenerics;
    final item = source.isMap || source.isFicIMapOfSets
        ? generics?.elementAtOrNull(1)
        : generics?.firstOrNull;

    return item == null || !convertsFrom(item);
  }

  /// Whether this method takes the item [type], which is not a collection. The
  /// parameter of a method named by `qualifiedBy` can be a supertype of it.
  bool convertsItem(DartType type) {
    if (type.isIterable || type.isMap || type.isFicCollection) return false;

    final parameter = firstParameterType;

    return parameter != null && _isAssignable(type, parameter);
  }

  /// Whether this method returns the whole collection [target] instead of its
  /// items. The return type of a method named by `qualifiedBy` can be a
  /// subtype of the collection.
  bool returnsWhole(DartType target) {
    final type = returnType;

    return type != null && (convertsTo(target) || _isAssignable(type, target));
  }

  static bool _isAssignable(DartType from, DartType to) {
    final library = from.element?.library ?? to.element?.library;
    final system = library?.typeSystem;

    return system != null &&
        system.isAssignableTo(system.promoteToNonNull(from), to);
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
