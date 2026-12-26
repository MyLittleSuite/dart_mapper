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
import 'package:path/path.dart' as p;
import 'package:source_gen/source_gen.dart';

/// Thrown when the generated code names types that the file of the mapper, of
/// which it is a part, does not import.
class MissingImportError extends InvalidGenerationSourceError {
  /// The [types] with the prefix that the generated code gives them, if any.
  MissingImportError({
    required ClassElement mapperClass,
    required Map<InterfaceElement, String?> types,
  }) : super(
          "The code generated for '${mapperClass.displayName}' uses types that "
          "are not visible from the file of the mapper "
          "'${_fileName(mapperClass)}': "
          "${types.keys.map((type) => "'${type.displayName}'").join(', ')}.\n"
          "Fix: Add to '${_fileName(mapperClass)}' (and do not hide the types):\n"
          "${types.entries.map((type) => _import(mapperClass, type.key, type.value)).toSet().join('\n')}",
          element: mapperClass,
        );

  static String _fileName(ClassElement mapperClass) =>
      p.url.basename(_uri(mapperClass).path);

  static Uri _uri(InterfaceElement element) =>
      element.library.firstFragment.source.uri;

  static String _import(
    ClassElement mapperClass,
    InterfaceElement type,
    String? prefix,
  ) {
    final suffix = prefix == null ? '' : ' as $prefix';
    final from = _uri(mapperClass);
    final to = _uri(type);
    final package = to.pathSegments.firstOrNull;

    if (to.scheme == from.scheme && package == from.pathSegments.firstOrNull) {
      final path = p.url.relative(to.path, from: p.url.dirname(from.path));

      return "import '$path'$suffix;";
    }

    // The files in `src` are private to their package.
    if (to.scheme == 'package' && to.pathSegments.elementAtOrNull(1) == 'src') {
      return "the import of the library of 'package:$package' "
          "exporting '${type.displayName}'$suffix";
    }

    return "import '$to'$suffix;";
  }
}
