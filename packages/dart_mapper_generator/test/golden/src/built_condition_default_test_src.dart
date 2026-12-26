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

// Golden test source for conditionExpression with defaultValue on the built
// collections of a built_value target (#149): the setters take builders.

// ignore_for_file: depend_on_referenced_packages

import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:dart_mapper/dart_mapper.dart';
import 'package:source_gen_test/annotations.dart';

class BcSource {
  final bool on;
  final List<int> list;
  final Set<int> set;
  final Map<String, int> map;
  final List<int> optional;

  const BcSource(this.on, this.list, this.set, this.map, this.optional);
}

abstract class BcTarget implements Built<BcTarget, BcTargetBuilder> {
  BuiltList<int> get list;
  BuiltSet<int> get set;
  BuiltMap<String, int> get map;
  BuiltList<int>? get optional;

  factory BcTarget([void Function(BcTargetBuilder)? updates]) =>
      throw UnimplementedError();
}

abstract class BcTargetBuilder implements Builder<BcTarget, BcTargetBuilder> {}

@ShouldGenerate(
  r'''
class BcConditionMapperImpl extends BcConditionMapper {
  BcConditionMapperImpl();

  @override
  BcTarget to(BcSource s) {
    return BcTarget(
      (b) => b
        ..list = s.on
            ? ListBuilder(
                (s.list.map((item) => item).toList(growable: true)) ??
                    BuiltList(),
              )
            : ListBuilder(BuiltList())
        ..set = s.on
            ? SetBuilder((s.set.map((item) => item).toSet()) ?? BuiltSet())
            : SetBuilder(BuiltSet())
        ..map = s.on
            ? MapBuilder(
                (s.map.map((key, value) => MapEntry(key, value))) ?? BuiltMap(),
              )
            : MapBuilder(BuiltMap())
        ..optional = s.on
            ? ListBuilder(s.optional.map((item) => item).toList(growable: true))
            : null,
    );
  }
}
''',
)
@Mapper()
abstract class BcConditionMapper {
  @Mapping(
    target: 'list',
    conditionExpression: 's.on',
    defaultValue: 'BuiltList()',
  )
  @Mapping(
    target: 'set',
    conditionExpression: 's.on',
    defaultValue: 'BuiltSet()',
  )
  @Mapping(
    target: 'map',
    conditionExpression: 's.on',
    defaultValue: 'BuiltMap()',
  )
  @Mapping(
    target: 'optional',
    conditionExpression: 's.on',
    defaultValue: ' null ',
  )
  BcTarget to(BcSource s);
}

abstract class BcBox<T> implements Built<BcBox<T>, BcBoxBuilder<T>> {
  T get value;

  factory BcBox([void Function(BcBoxBuilder<T>)? updates]) =>
      throw UnimplementedError();
}

abstract class BcBoxBuilder<T> implements Builder<BcBox<T>, BcBoxBuilder<T>> {}

const bcLabel = 'named';

@ShouldGenerate("..value = 'x'", contains: true)
@ShouldGenerate('..value = bcLabel', contains: true)
@ShouldGenerate('..value = (BuiltList<int>(s.list)).toBuilder()',
    contains: true)
@Mapper()
abstract class BcGenericMapper {
  @Mapping(target: 'value', constant: "'x'")
  BcBox<String> quoted(BcSource s);

  @Mapping(target: 'value', constant: 'bcLabel')
  BcBox<String> named(BcSource s);

  @Mapping(target: 'value', expression: 'BuiltList<int>(s.list)')
  BcBox<BuiltList<int>> computed(BcSource s);
}

@ShouldThrow(
  "Invalid @Mapping combination for target 'optional': expression cannot be combined with ignore.\n"
  "Remove expression to skip the field or remove ignore to assign the expression.",
)
@Mapper()
abstract class BcIgnoredExpressionMapper {
  @Mapping(target: 'optional', expression: 'BuiltList<int>(s.optional)')
  @Mapping(target: 'optional', ignore: true)
  BcTarget convert(BcSource s);
}
