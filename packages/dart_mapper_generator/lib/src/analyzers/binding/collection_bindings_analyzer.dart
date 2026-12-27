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
import 'package:dart_mapper_generator/src/analyzers/contexts/bindings_analyzer_context.dart';
import 'package:dart_mapper_generator/src/analyzers/mapping_method/extra_mapping_method_analyzer.dart';
import 'package:dart_mapper_generator/src/extensions/dart_type.dart';
import 'package:dart_mapper_generator/src/misc/expressions.dart';
import 'package:dart_mapper_generator/src/models/binding.dart';
import 'package:dart_mapper_generator/src/models/field/field.dart';
import 'package:source_gen/source_gen.dart';

/// A collection method has one binding, from its parameter to its result.
class CollectionBindingsAnalyzer extends Analyzer<List<Binding>> {
  const CollectionBindingsAnalyzer();

  @override
  List<Binding> analyze(AnalyzerContext context) {
    if (context is! BindingsAnalyzerContext) {
      throw ArgumentError('context must be a BindingsAnalyzerContext');
    }

    final method = context.method;
    Never invalid(String message) =>
        throw InvalidGenerationSourceError(message, element: method);

    final parameters = method.formalParameters;
    if (parameters.length != 1 ||
        !parameters.single.isRequiredPositional ||
        method.typeParameters.isNotEmpty) {
      invalid("Collection method '${method.name}' must be non-generic and "
          "take a single required positional collection parameter.");
    }
    if (context.configuredTargets.isNotEmpty ||
        context.valueMappings.isNotEmpty) {
      invalid("Move the mapping annotations on '${method.name}' to the "
          "element method.");
    }

    final parameter = parameters.single;
    final result = method.returnType;
    if (parameter.type.isNullable && !result.isNullable) {
      invalid("Collection method '${method.name}' needs a nullable return "
          "type because '${parameter.name}' is nullable.");
    }

    final source = IterableField(
        name: parameter.name ?? 'items',
        type: parameter.type,
        nullable: parameter.type.isNullable);
    final target = IterableField(
        name: method.name!, type: result, nullable: result.isNullable);
    var from = source.item!;
    var to = target.item!;
    while (true) {
      final converter =
          ExtraMappingMethodAnalyzer.findItemMethod(context, from, to);
      if (converter != null ||
          context.library.typeSystem.isSubtypeOf(from.type, to.type)) {
        // A positional parameter may be renamed without changing the API.
        final name = unusedName(
            [source.name],
            (name) =>
                name == '_' ||
                name == converter?.name.split('.').first ||
                context.importAliases.containsValue(name));
        return [
          Binding(
            source: IterableField(
                name: name, type: source.type, nullable: source.nullable),
            target: target,
            extraMappingMethod: converter,
          ),
        ];
      }

      if (from is! IterableField ||
          to is! IterableField ||
          (from.nullable && !to.nullable)) {
        invalid("No element converter from '${from.type.getDisplayString()}' "
            "to '${to.type.getDisplayString()}' for '${method.name}'. "
            "Declare a matching method on the mapper or in uses.");
      }
      from = from.item!;
      to = to.item!;
    }
  }
}
