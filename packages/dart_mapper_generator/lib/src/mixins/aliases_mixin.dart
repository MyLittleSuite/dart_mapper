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

import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:dart_mapper_generator/src/misc/library_scope.dart';
import 'package:dart_mapper_generator/src/misc/strings.dart';

mixin AliasesMixin {
  Map<Uri, String>? get importAliases;

  /// The library of the mapper, whose imports the generated code sees.
  LibraryElement? get library;

  String? resolvePrefix(DartType type) =>
      importAliases?[type.element?.library?.firstFragment.source.uri];

  /// The name of the class of [type], without type arguments, with its import
  /// prefix.
  String resolveClass(DartType type) =>
      chainDot([_visiblePrefix(type.element), type.element?.name]);

  /// The [name] of a class declared in the library of [type], such as the
  /// builder of a built collection, with the import prefix of [type].
  String resolveSibling(DartType type, String name) {
    final sibling = type.element?.library?.getClass(name);

    return chainDot([
      sibling == null ? resolvePrefix(type) : _visiblePrefix(sibling),
      name,
    ]);
  }

  /// The prefix of the import that makes [element] visible to the mapper.
  String? _visiblePrefix(Element? element) =>
      visibleImportPrefix(library, element, importAliases);

  /// The name of [type] with its import prefix. The type arguments of a
  /// generic type are prefixed as well (`Box<models.Foo>`).
  String resolveType(DartType type, {bool withNullability = false}) {
    if (type is InterfaceType &&
        type.typeArguments.isNotEmpty &&
        type.alias == null) {
      final deep = resolveTypeDeep(type);
      final plain =
          deep.endsWith('?') ? deep.substring(0, deep.length - 1) : deep;

      return withNullability ? '$plain?' : plain;
    }

    return chainDot([
      _visiblePrefix(type.element),
      chain([
        _withoutNullability(type),
        if (withNullability) '?',
      ]),
    ]);
  }

  /// Like [resolveType], but the import prefix is applied to every type
  /// argument too (`Map<String, models.Item?>`). The nullability of the type
  /// and of its arguments is kept.
  String resolveTypeDeep(DartType type) {
    if (type is! InterfaceType) {
      return type.getDisplayString();
    }

    final name = type.element.name;
    if (name == null) {
      return type.getDisplayString();
    }

    final arguments = type.typeArguments;

    return chain([
      chainDot([
        _visiblePrefix(type.element),
        name,
      ]),
      if (arguments.isNotEmpty)
        '<${arguments.map(resolveTypeDeep).join(', ')}>',
      if (type.nullabilitySuffix == NullabilitySuffix.question) '?',
    ]);
  }

  /// The display string of [type] without the nullability suffix of the type
  /// itself; nullability of type arguments (`Map<String, Object?>`) is kept.
  String _withoutNullability(DartType type) {
    final display = type.getDisplayString();

    return display.endsWith('?')
        ? display.substring(0, display.length - 1)
        : display;
  }

  /// The expression that names [constructor]: `Class` for the unnamed
  /// constructor, `Class.named` for a named one, both prefixed by the import
  /// alias of the declaring library.
  ///
  /// The unnamed constructor is detected through the class instead of through
  /// its name: its `displayName` is `Class` up to analyzer 13 and `Class.new`
  /// from analyzer 14, and the analyzer exposes no constant for the `new` name.
  String resolveConstructor(ConstructorElement constructor) {
    final enclosing = constructor.enclosingElement;
    final isUnnamed =
        constructor.baseElement == enclosing.unnamedConstructor?.baseElement;

    return chainDot([
      _visiblePrefix(enclosing),
      isUnnamed ? enclosing.name : constructor.displayName,
    ]);
  }
}
