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

// Golden test source for an import prefix, or a parameter, named as the
// parameter of the closure which updates a builder.

// ignore_for_file: depend_on_referenced_packages, unused_import

import 'package:built_collection/built_collection.dart' as b;
import 'package:dart_mapper/dart_mapper.dart';
import 'package:source_gen_test/annotations.dart';

import 'built_prefix_models.dart';

@ShouldGenerate(
  r'''
class PxShadowMapperImpl extends PxShadowMapper {
  PxShadowMapperImpl();

  @override
  PxBuilt fromSource(PxSource source) {
    return PxBuilt(
      (builder) => builder
        ..list = source.on
            ? b.ListBuilder(
                (source.list.map((item) => item).toList(growable: true)) ??
                    b.BuiltList<int>([9]),
              )
            : b.ListBuilder(b.BuiltList<int>([9]))
        ..set = b.SetBuilder(source.set.map((item) => item).toSet())
        ..map = b.MapBuilder(
          source.map.map((key, value) => MapEntry(key, value)),
        ),
    );
  }

  @override
  PxBuilt fromBuilder(PxSource builder) {
    return PxBuilt(
      (b0) => b0
        ..list = b.ListBuilder(
          builder.list.map((item) => item).toList(growable: true),
        )
        ..set = b.SetBuilder(builder.set.map((item) => item).toSet())
        ..map = b.MapBuilder(
          builder.map.map((key, value) => MapEntry(key, value)),
        ),
    );
  }

  @override
  PxBuilt fromMap(Map<String, dynamic> map) {
    return PxBuilt(
      (builder) => builder
        ..list = b.ListBuilder(List<int>.from(map['list'] as Iterable))
        ..set = b.SetBuilder(Set<int>.from(map['set'] as Iterable))
        ..map = b.MapBuilder(
          map['map'] != null
              ? Map<String, int>.from(map['map'] as Map)
              : b.BuiltMap<String, int>(),
        ),
    );
  }
}
''',
)
@Mapper()
abstract class PxShadowMapper {
  @Mapping(
      target: 'list',
      conditionExpression: 'source.on',
      defaultValue: 'b.BuiltList<int>([9])')
  PxBuilt fromSource(PxSource source);

  PxBuilt fromBuilder(PxSource builder);

  @Mapping(target: 'map', defaultValue: 'b.BuiltMap<String, int>()')
  PxBuilt fromMap(Map<String, dynamic> map);
}
