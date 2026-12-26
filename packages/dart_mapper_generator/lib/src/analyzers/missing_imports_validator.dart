/*
 *
 *  Copyright (c) 2026 MyLittleSuite
 *
 *  Permission is hereby granted, free of charge, to any person
 *  obtaining a copy of this software and associated documentation
 *  files (the "Software"), to deal in the Software without
 *  restriction, including without limitation the rights to use,
 *  copy, modify, merge, publish, distribute, sublicense, and/or sell
 *  copies of the Software, and to permit persons to whom the
 *  Software is furnished to do so, subject to the following
 *  conditions:
 *
 *  The above copyright notice and this permission notice shall be
 *  included in all copies or substantial portions of the Software.
 *
 *  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
 *  EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES
 *  OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
 *  NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT
 *  HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
 *  WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
 *  FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR
 *  OTHER DEALINGS IN THE SOFTWARE.
 *
 */

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:dart_mapper_generator/src/exceptions/missing_import_error.dart';
import 'package:dart_mapper_generator/src/misc/library_scope.dart';
import 'package:dart_mapper_generator/src/models/binding.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapper_class.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapping/method/bases/bindable_mapping_method.dart';

/// Checks that the generated code, a part of the file of the mapper, only
/// names types visible from it: the types of nested objects are often declared
/// in files that the mapper does not import.
class MissingImportsValidator {
  const MissingImportsValidator();

  /// Throws a [MissingImportError] when the generated [code] of [mapper] names
  /// types that the library of [mapperClass] cannot see.
  void validate({
    required ClassElement mapperClass,
    required MapperClass mapper,
    required Map<Uri, String> importAliases,
    required String code,
  }) {
    final methods =
        mapper.mappingMethods.whereType<BindableMappingMethod>().toSet();
    // The signatures always name their types.
    final signatures = {
      for (final method in methods) ...[
        for (final parameter in method.parameters)
          ..._elements(parameter.field.type),
        if (method.returnType != null) ..._elements(method.returnType!),
      ],
    };
    final fields = {
      for (final method in methods) ..._bindingElements(method.bindings),
    };

    final missing = {...signatures, ...fields}.where((element) {
      final visible =
          lookupGeneratedName(mapperClass.library, element, importAliases);

      // The same name, in the code, can be the one of the visible type when
      // [element] is only the type of a field: that is not an error.
      return visible != element &&
          (visible == null || signatures.contains(element));
    }).toList();
    if (missing.isEmpty) {
      return;
    }

    // The type of a field is not always named by the code.
    final names = _names(code);
    final named = missing.where((element) {
      final prefix = importAliases[element.library.firstFragment.source.uri];

      return names.contains((prefix, element.name));
    }).toList();
    if (named.isNotEmpty) {
      throw MissingImportError(mapperClass: mapperClass, types: named);
    }
  }

  Iterable<InterfaceElement> _bindingElements(List<Binding> bindings) =>
      bindings.expand(
        (binding) => [
          ..._elements(binding.source.type),
          ..._elements(binding.target.type),
          ..._bindingElements(binding.nestedBindings ?? const []),
        ],
      );

  /// The declarations of [type] and of its type arguments.
  Iterable<InterfaceElement> _elements(DartType type) sync* {
    if (type is InterfaceType) {
      yield type.element;
      yield* type.typeArguments.expand(_elements);
    }
  }

  /// The identifiers of [code] which are not members of another one, with
  /// their import prefix: `Foo` is `(null, 'Foo')`, `models.Foo` is both
  /// `(null, 'models')` and `('models', 'Foo')`.
  Set<(String?, String)> _names(String code) {
    final names = <(String?, String)>{};
    var token =
        parseString(content: code, throwIfDiagnostics: false).unit.beginToken;
    for (; !token.isEof; token = token.next!) {
      if (token.type != TokenType.IDENTIFIER) {
        continue;
      }

      final previous = token.previous;
      if (previous?.type == TokenType.PERIOD) {
        names.add((previous!.previous?.lexeme, token.lexeme));
      } else if (previous?.type != TokenType.QUESTION_PERIOD) {
        names.add((null, token.lexeme));
      }
    }

    return names;
  }
}
