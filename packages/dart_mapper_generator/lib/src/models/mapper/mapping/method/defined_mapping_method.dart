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

import 'package:dart_mapper_generator/src/models/mapper/mapping/method/bases/bindable_mapping_method.dart';
import 'package:dart_mapper_generator/src/models/mapping_behavior.dart';

final class DefinedMappingMethod extends BindableMappingMethod {
  final String? anyRemainingTarget;
  final String? anyUnmappedTarget;
  final String? nullSourceTarget;

  /// The custom `errorMessage` of the `@ValueMapping`s of the method, by source
  /// (an enum value name, a raw value or a sentinel).
  final Map<String, String> valueErrorMessages;

  const DefinedMappingMethod({
    required super.name,
    super.isOverride = false,
    super.returnType,
    super.optionalReturn = false,
    super.behavior = MappingBehavior.standard,
    super.parameters = const [],
    super.bindings = const [],
    this.anyRemainingTarget,
    this.anyUnmappedTarget,
    this.nullSourceTarget,
    this.valueErrorMessages = const {},
  });

  @override
  String toString() => 'DefinedMappingMethod{'
      'name: $name, '
      'isOverride: $isOverride, '
      'returnType: $returnType, '
      'optionalReturn: $optionalReturn, '
      'behavior: $behavior, '
      'parameters: $parameters, '
      'bindings: $bindings, '
      'anyRemainingTarget: $anyRemainingTarget, '
      'anyUnmappedTarget: $anyUnmappedTarget, '
      'nullSourceTarget: $nullSourceTarget, '
      'valueErrorMessages: $valueErrorMessages'
      '}';
}
