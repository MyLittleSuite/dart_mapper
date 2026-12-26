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

// Models of the built_prefix_*_test_src.dart files.

// ignore_for_file: depend_on_referenced_packages

import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';

class PxSource {
  final bool on;
  final List<int> list;
  final Set<int> set;
  final Map<String, int> map;
  const PxSource(this.on, this.list, this.set, this.map);
}

class PxPlain {
  final BuiltList<int> list;
  final BuiltSet<int> set;
  final BuiltMap<String, int> map;
  const PxPlain(this.list, this.set, this.map);
}

abstract class PxBuilt implements Built<PxBuilt, PxBuiltBuilder> {
  BuiltList<int> get list;
  BuiltSet<int> get set;
  BuiltMap<String, int> get map;

  factory PxBuilt([void Function(PxBuiltBuilder)? updates]) =>
      throw UnimplementedError();
}

abstract class PxBuiltBuilder implements Builder<PxBuilt, PxBuiltBuilder> {}

class PxMapOnly {
  final BuiltMap<String, int> map;
  const PxMapOnly(this.map);
}
