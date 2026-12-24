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

String chain(Iterable<Object?> parts) =>
    parts.where((part) => part != null).join();

String chainDot(Iterable<Object?> parts) =>
    parts.where((part) => part != null).join('.');

String interpolate(Object object) {
  final string = object.toString();
  // `$name` stops at a `$`, so an identifier containing one needs the braces.
  return string.contains('.') || string.contains(r'$')
      ? '\${$string}'
      : '\$$string';
}

/// Escapes [text] so that a non-raw string literal built from it evaluates to
/// [text] itself. Quotes and `\n` are left to `code_builder`'s `literal`.
String escapeLiteral(String text) => text
    .replaceAll('\\', r'\\')
    .replaceAll(r'$', r'\$')
    .replaceAll('\r', r'\r');
