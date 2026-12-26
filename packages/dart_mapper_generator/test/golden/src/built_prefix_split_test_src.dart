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

// Golden test source for the names of a library shown by two imports, only one
// of which has a prefix.

// ignore_for_file: depend_on_referenced_packages, unused_import, unused_shown_name

import 'package:built_collection/built_collection.dart' as bc
    show BuiltList, SetBuilder, MapBuilder;
import 'package:built_collection/built_collection.dart'
    show BuiltMap, BuiltSet, ListBuilder;
import 'package:dart_mapper/dart_mapper.dart';
import 'package:source_gen_test/annotations.dart';

import 'built_prefix_models.dart';

@ShouldGenerate(
  r'''
class PxSplitMapperImpl extends PxSplitMapper {
  PxSplitMapperImpl();

  @override
  PxBuilt fromSource(PxSource source) {
    return PxBuilt(
      (b) => b
        ..list = source.on
            ? ListBuilder(
                (source.list.map((item) => item).toList(growable: true)) ??
                    bc.BuiltList<int>([9]),
              )
            : ListBuilder(bc.BuiltList<int>([9]))
        ..set = bc.SetBuilder(source.set.map((item) => item).toSet())
        ..map = bc.MapBuilder(
          source.map.map((key, value) => MapEntry(key, value)),
        ),
    );
  }

  @override
  PxBuilt fromMap(Map<String, dynamic> map) {
    return PxBuilt(
      (b) => b
        ..list = ListBuilder(List<int>.from(map['list'] as Iterable))
        ..set = bc.SetBuilder(Set<int>.from(map['set'] as Iterable))
        ..map = bc.MapBuilder(Map<String, int>.from(map['map'] as Map)),
    );
  }

  @override
  PxPlain plain(Map<String, dynamic> map) {
    return PxPlain(
      bc.BuiltList.of(List<int>.from(map['list'] as Iterable)),
      BuiltSet.of(Set<int>.from(map['set'] as Iterable)),
      BuiltMap.of(Map<String, int>.from(map['map'] as Map)),
    );
  }

  @override
  PxPlain plainSource(PxSource source) {
    return PxPlain(
      bc.BuiltList.of(source.list),
      BuiltSet.of(source.set),
      BuiltMap.of(source.map.map((key, value) => MapEntry(key, value))),
    );
  }

  @override
  PxMapOnly shared(Map<String, BuiltMap<String, int>> map) {
    return PxMapOnly(map['map'] as BuiltMap<String, int>);
  }
}
''',
)
@Mapper()
abstract class PxSplitMapper {
  @Mapping(
      target: 'list',
      conditionExpression: 'source.on',
      defaultValue: 'bc.BuiltList<int>([9])')
  PxBuilt fromSource(PxSource source);

  PxBuilt fromMap(Map<String, dynamic> map);

  PxPlain plain(Map<String, dynamic> map);

  PxPlain plainSource(PxSource source);

  PxMapOnly shared(Map<String, BuiltMap<String, int>> map);
}
