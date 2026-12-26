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

// Models of the closure_names*_test_src.dart files.

// ignore_for_file: depend_on_referenced_packages

import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';

enum CnColor { red, green }

class CnNested {
  final List<BuiltList<int>> lists;
  final Map<String, CnColor> colors;
  const CnNested(this.lists, this.colors);
}

class CnCount {
  final int count;
  const CnCount(this.count);
}

abstract class CnBuilt implements Built<CnBuilt, CnBuiltBuilder> {
  int get count;

  factory CnBuilt([void Function(CnBuiltBuilder)? updates]) =>
      throw UnimplementedError();
}

abstract class CnBuiltBuilder implements Builder<CnBuilt, CnBuiltBuilder> {}

class CnNumber {
  final int number;
  const CnNumber(this.number);
}

class CnText {
  final String text;
  const CnText(this.text);
}

class CnNumbers {
  final List<CnNumber> items;
  final Map<String, CnNumber> named;
  const CnNumbers(this.items, this.named);
}

class CnTexts {
  final List<CnText> items;
  final Map<String, CnText> named;
  const CnTexts(this.items, this.named);
}
