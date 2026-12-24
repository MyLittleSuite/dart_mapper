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

import 'package:dart_mapper_generator/src/misc/strings.dart';
import 'package:test/test.dart';

void main() {
  group('interpolate', () {
    test('uses the short form for a plain identifier', () {
      expect(interpolate('status'), r'$status');
    });

    test('uses braces for a property access', () {
      expect(interpolate('order.status'), r'${order.status}');
    });

    test(r'uses braces for an identifier containing $', () {
      expect(interpolate(r'$status'), r'${$status}');
      expect(interpolate(r'a$b'), r'${a$b}');
    });
  });

  group('escapeLiteral', () {
    test('leaves plain text untouched', () {
      expect(escapeLiteral('Status unknown'), 'Status unknown');
    });

    test(r'escapes $, so that nothing is interpolated', () {
      expect(escapeLiteral(r'$a ${b}'), r'\$a \${b}');
    });

    test('escapes backslashes before the other characters', () {
      expect(escapeLiteral(r'C:\new'), r'C:\\new');
      expect(escapeLiteral(r'\$'), r'\\\$');
    });

    test('escapes carriage returns', () {
      expect(escapeLiteral('a\rb'), r'a\rb');
    });
  });
}
