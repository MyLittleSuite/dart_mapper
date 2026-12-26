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
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:dart_mapper_generator/src/exceptions/missing_import_error.dart';
import 'package:dart_mapper_generator/src/extensions/dart_type.dart';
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
    // Unlike the types of the signatures, a builder is not always needed.
    final builders = {...signatures, ...fields}
        .map(_builderOf)
        .whereType<InterfaceElement>()
        .toSet();

    final missing = {...signatures, ...fields, ...builders}.where((element) {
      final visible =
          lookupGeneratedName(mapperClass.library, element, importAliases);

      // The same name, in the code, can be the one of the visible type when
      // [element] is only the type of a field or a builder: that is not an error.
      return visible != element &&
          (visible == null || signatures.contains(element));
    }).toList();
    if (missing.isEmpty) {
      return;
    }

    // The type of a field is not always named by the code. In an expression,
    // the members of the mapper and the parameters are not types, whatever
    // their name is.
    final visitor = _TypeNamesVisitor(members: {
      for (final type in [mapperClass.thisType, ...mapperClass.allSupertypes])
        for (final method in type.methods) method.name,
      for (final field in mapper.instanceFields) field.name,
      for (final method in methods) method.name,
    }, parameters: {
      for (final method in methods)
        method.name: {
          for (final parameter in method.parameters) parameter.field.name,
        },
    });
    parseString(content: code, throwIfDiagnostics: false).unit.accept(visitor);

    final named = {
      for (final element in missing)
        element: importAliases[element.library.firstFragment.source.uri],
    }..removeWhere(
        (element, prefix) => !visitor.names.contains((prefix, element.name)),
      );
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

  /// The builder that the generated code can create for an [element] of
  /// built_value or built_collection, declared in the same library.
  InterfaceElement? _builderOf(InterfaceElement element) {
    final type = element.thisType;
    final name = type.isBuiltList
        ? 'ListBuilder'
        : type.isBuiltSet
            ? 'SetBuilder'
            : type.isBuiltMap
                ? 'MapBuilder'
                : type.isBuiltValue
                    ? '${element.name}Builder'
                    : null;

    return name == null ? null : element.library.getClass(name);
  }
}

/// Collects the names which can refer to a type, with their import prefix:
/// `Foo` is `(null, 'Foo')`, `models.Foo` is `('models', 'Foo')`.
class _TypeNamesVisitor extends RecursiveAstVisitor<void> {
  /// The names of the members of the mapper.
  final Set<String?> members;

  /// The names of the parameters of each method.
  final Map<String, Set<String>> parameters;
  final names = <(String?, String)>{};

  Set<String> _scope = const {};

  _TypeNamesVisitor({required this.members, required this.parameters});

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    _scope = parameters[node.name.lexeme] ?? const {};
    super.visitMethodDeclaration(node);
    _scope = const {};
  }

  @override
  void visitNamedType(NamedType node) {
    names.add((node.importPrefix?.name.lexeme, node.name.lexeme));
    super.visitNamedType(node);
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    final previous = node.token.previous?.type;
    final isArgumentLabel = node.token.next?.type == TokenType.COLON &&
        (previous == TokenType.OPEN_PAREN || previous == TokenType.COMMA);

    if (previous == TokenType.PERIOD) {
      names.add((node.token.previous!.previous?.lexeme, node.name));
    } else if (previous != TokenType.QUESTION_PERIOD &&
        !isArgumentLabel &&
        !members.contains(node.name) &&
        !_scope.contains(node.name)) {
      names.add((null, node.name));
    }
  }
}
