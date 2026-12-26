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

/// The prefix that the generated code, a part of [library], gives to the name
/// of [element]: the one that [importAliases] has for its library, unless the
/// import hides the name (`as models show Foo`) and another one, without a
/// prefix, shows it.
String? visibleImportPrefix(
  LibraryElement? library,
  Element? element,
  Map<Uri, String>? importAliases,
) {
  final prefix = importAliases?[element?.library?.firstFragment.source.uri];
  final name = element?.name;
  if (prefix == null || name == null || library == null) {
    return prefix;
  }

  final isHidden = _lookup(library, name, prefix) != element;

  return isHidden && _lookup(library, name, null) == element ? null : prefix;
}

/// The element that the name of [element] refers to in the generated code,
/// which is a part of [library], with its [visibleImportPrefix]. It is
/// [element] itself when the generated code can name it, `null` when the name
/// is not visible.
Element? lookupGeneratedName(
  LibraryElement library,
  InterfaceElement element,
  Map<Uri, String>? importAliases,
) {
  final name = element.name;

  return name == null
      ? null
      : _lookup(
          library,
          name,
          visibleImportPrefix(library, element, importAliases),
        );
}

Element? _lookup(LibraryElement library, String name, String? prefix) {
  final scope = library.firstFragment.scope;
  if (prefix == null) {
    return scope.lookup(name).getter;
  }

  final prefixElement = scope.lookup(prefix).getter;

  return prefixElement is PrefixElement
      ? prefixElement.scope.lookup(name).getter
      : null;
}
