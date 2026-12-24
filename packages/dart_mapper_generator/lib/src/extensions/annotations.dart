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

import 'package:analyzer/dart/constant/value.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:dart_mapper/dart_mapper.dart';
import 'package:dart_mapper_generator/src/models/annotations/resolved_mapping.dart';
import 'package:dart_mapper_generator/src/models/annotations/resolved_value_mapping.dart';
import 'package:source_gen/source_gen.dart';

extension MapperAnnotation on Mapper {
  static Mapper load(ConstantReader annotation) => Mapper(
        implementationName: annotation.peek('implementationName')!.stringValue,
        uses: annotation
            .peek('uses')
            ?.setValue
            .map((e) => e.toTypeValue())
            .where((type) => type != null)
            .whereType<Object>()
            .toSet(),
      );
}

extension MappingAnnotation on Mapping {
  static Iterable<ResolvedMapping> load(
    MethodElement method, {
    bool inverse = false,
  }) =>
      TypeChecker.typeNamed(Mapping)
          .annotationsOf(method)
          .where(
            (annotation) => inverse
                ? annotation.getField('source')?.toStringValue() != null &&
                    annotation.getField('target')?.toStringValue() != null &&
                    // A comma-separated mapping cannot be inverted.
                    !annotation
                        .getField('source')!
                        .toStringValue()!
                        .contains(',')
                : true,
          )
          .map(
            (annotation) => ResolvedMapping(
              source: inverse
                  ? annotation.getField('target')!.toStringValue()
                  : annotation.getField('source')?.toStringValue(),
              target: inverse
                  ? annotation.getField('source')!.toStringValue()!
                  : annotation.getField('target')!.toStringValue()!,
              ignore: annotation.getField('ignore')?.toBoolValue() ?? false,
              forceNonNull:
                  annotation.getField('forceNonNull')?.toBoolValue() ?? false,
              callable: annotation.getField('callable')?.toFunctionValue(),
              defaultValue:
                  annotation.getField('defaultValue')?.toStringValue(),
              constant: annotation.getField('constant')?.toStringValue(),
              expression: annotation.getField('expression')?.toStringValue(),
              conditionExpression:
                  annotation.getField('conditionExpression')?.toStringValue(),
              // The method that converts one way does not convert the other way.
              qualifiedBy: inverse
                  ? null
                  : annotation.getField('qualifiedBy')?.toStringValue(),
            ),
          );
}

extension ValueMappingAnnotation on ValueMapping {
  static Iterable<ResolvedValueMapping> load(MethodElement method) =>
      TypeChecker.typeNamed(ValueMapping).annotationsOf(method).map(
            (annotation) => ResolvedValueMapping(
              source: annotation.getField('source')!.toStringValue()!,
              target: annotation.getField('target')!.toStringValue()!,
              errorMessage:
                  annotation.getField('errorMessage')?.toStringValue(),
            ),
          );
}

extension InheritConfigurationAnnotation on InheritConfiguration {
  static InheritConfiguration? loadFirst(MethodElement method) {
    final annotation =
        TypeChecker.typeNamed(InheritConfiguration).firstAnnotationOf(method);

    return annotation != null ? InheritConfiguration() : null;
  }
}

extension InheritInverseConfigurationAnnotation on InheritInverseConfiguration {
  static InheritInverseConfiguration? loadFirst(MethodElement method) {
    final annotation = TypeChecker.typeNamed(InheritInverseConfiguration)
        .firstAnnotationOf(method);

    return annotation != null ? InheritInverseConfiguration() : null;
  }
}

/// A @SubclassMapping as written in the source: the sides left out are null.
typedef ResolvedSubclassMapping = ({
  DartType? sourceType,
  DartType? targetType,
  DartObject? discriminatorValue,
});

extension SubclassMappingAnnotation on SubclassMapping {
  /// Returns all @SubclassMapping annotations on [method]. Returns empty
  /// iterable if none present.
  static Iterable<ResolvedSubclassMapping> loadAll(MethodElement method) =>
      TypeChecker.typeNamed(SubclassMapping)
          .annotationsOf(method)
          .map((annotation) => (
                sourceType: annotation.getField('source')?.toTypeValue(),
                targetType: annotation.getField('target')?.toTypeValue(),
                discriminatorValue: annotation
                    .getField('discriminatorValue')
                    .nonNullObject,
              ));
}

extension on DartObject? {
  /// This object, or null when absent or the `null` constant.
  DartObject? get nonNullObject {
    final object = this;
    return object == null || object.isNull ? null : object;
  }
}

extension DiscriminatorKeyAnnotation on DiscriminatorKey {
  /// The key of the first @DiscriminatorKey on [element], or null when it is
  /// not annotated.
  static String? loadFirst(Element element) => TypeChecker.typeNamed(
        DiscriminatorKey,
      ).firstAnnotationOf(element)?.getField('key')?.toStringValue();

  /// Whether [element] is annotated with @DiscriminatorKey.
  static bool isPresent(Element element) =>
      TypeChecker.typeNamed(DiscriminatorKey).hasAnnotationOf(element);
}
