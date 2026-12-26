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

// ignore_for_file: depend_on_referenced_packages

import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';

import 'missing_import_inner.dart';

class MiOutA {
  final MiInA i;

  const MiOutA(this.i);
}

class MiOutB {
  final MiInB i;

  const MiOutB(this.i);
}

class MiListA {
  final List<MiInA> items;

  const MiListA(this.items);
}

class MiListB {
  final List<MiInB> items;

  const MiListB(this.items);
}

class MiAccount {
  final MiRole role;

  const MiAccount(this.role);
}

class MiInnerMapper {
  const MiInnerMapper();

  MiInB convert(MiInA a) => MiInB(a.v);
}

class MiNumbers {
  final List<int> values;

  const MiNumbers(this.values);
}

abstract class MiBuiltNumbers
    implements Built<MiBuiltNumbers, MiBuiltNumbersBuilder> {
  BuiltList<int> get values;

  factory MiBuiltNumbers([void Function(MiBuiltNumbersBuilder)? updates]) =>
      throw UnimplementedError();
}

abstract class MiBuiltNumbersBuilder
    implements Builder<MiBuiltNumbers, MiBuiltNumbersBuilder> {}

class MiInnerValue {
  final MiInB i;
  final int value;
  final int total;
  final int last;

  const MiInnerValue({
    required this.i,
    required this.value,
    required this.total,
    required this.last,
  });
}
