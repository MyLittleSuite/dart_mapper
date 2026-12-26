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

// Golden test source for typed maps whose values already have the type of the
// field (#150), with the built collections imported with a prefix.

// ignore_for_file: depend_on_referenced_packages

import 'package:built_collection/built_collection.dart' as bc;
import 'package:built_value/built_value.dart';
import 'package:dart_mapper/dart_mapper.dart';
import 'package:source_gen_test/annotations.dart';

enum TvKey { a, b }

class TvShared {
  final bc.BuiltMap<String, int> f;
  const TvShared(this.f);
}

class TvSharedNull {
  final bc.BuiltMap<String, int>? f;
  const TvSharedNull(this.f);
}

class TvKeys {
  final Map<TvKey, int> f;
  const TvKeys(this.f);
}

class TvEnums {
  final List<TvKey> f;
  const TvEnums(this.f);
}

class TvEnum {
  final TvKey f;
  const TvEnum(this.f);
}

class TvNested {
  final List<bc.BuiltMap<TvKey, int>> f;
  const TvNested(this.f);
}

class TvDeep {
  final Map<TvKey, List<TvKey>> f;
  const TvDeep(this.f);
}

class TvPlainMap {
  final Map<String, double> f;
  const TvPlainMap(this.f);
}

class TvPlainInts {
  final Map<String, int> f;
  const TvPlainInts(this.f);
}

abstract class TvBuilt implements Built<TvBuilt, TvBuiltBuilder> {
  bc.BuiltMap<String, int> get f;

  factory TvBuilt([void Function(TvBuiltBuilder)? updates]) =>
      throw UnimplementedError();
}

abstract class TvBuiltBuilder implements Builder<TvBuilt, TvBuiltBuilder> {}

abstract class TvBuiltNull implements Built<TvBuiltNull, TvBuiltNullBuilder> {
  bc.BuiltMap<String, int>? get f;
  bc.BuiltList<int>? get l;

  factory TvBuiltNull([void Function(TvBuiltNullBuilder)? updates]) =>
      throw UnimplementedError();
}

abstract class TvBuiltNullBuilder
    implements Builder<TvBuiltNull, TvBuiltNullBuilder> {}

class TvSrc {
  final List<int> l;
  final Set<int> s;
  final Map<String, int> f;
  const TvSrc(this.l, this.s, this.f);
}

abstract class TvColl implements Built<TvColl, TvCollBuilder> {
  bc.BuiltList<int> get l;
  bc.BuiltSet<int> get s;
  bc.BuiltMap<String, int> get f;

  factory TvColl([void Function(TvCollBuilder)? updates]) =>
      throw UnimplementedError();
}

abstract class TvCollBuilder implements Builder<TvColl, TvCollBuilder> {}

@ShouldGenerate(
  r'''
class TvMapperImpl extends TvMapper {
  TvMapperImpl();

  @override
  TvShared shared(Map<String, bc.BuiltMap<String, int>> map) {
    return TvShared(map['f'] as bc.BuiltMap<String, int>);
  }

  @override
  TvSharedNull sharedNull(Map<String, bc.BuiltMap<String, int>?> map) {
    return TvSharedNull(map['f']);
  }

  @override
  TvKeys keys(Map<String, Map<TvKey, int>> map) {
    return TvKeys(Map<TvKey, int>.from(map['f'] as Map));
  }

  @override
  TvEnums enums(Map<String, List<TvKey>> map) {
    return TvEnums(List<TvKey>.from(map['f'] as Iterable));
  }

  @override
  TvEnum single(Map<String, TvKey> map) {
    return TvEnum(map['f'] as TvKey);
  }

  @override
  TvNested nested(Map<String, List<bc.BuiltMap<TvKey, int>>> map) {
    return TvNested(List<bc.BuiltMap<TvKey, int>>.from(map['f'] as Iterable));
  }

  @override
  TvDeep deep(Map<String, Map<TvKey, List<TvKey>>> map) {
    return TvDeep(
      (map['f'] as Map).map<TvKey, List<TvKey>>(
        (key, value) =>
            MapEntry(key as TvKey, List<TvKey>.from(value as Iterable)),
      ),
    );
  }

  @override
  TvPlainMap plainMap(Map<String, bc.BuiltMap<String, int>> map) {
    return TvPlainMap(
      (map['f'] as bc.BuiltMap).toMap().map<String, double>(
        (key, value) => MapEntry(key as String, (value as num).toDouble()),
      ),
    );
  }

  @override
  TvPlainInts plainInts(Map<String, bc.BuiltMap<String, int>?> map) {
    return TvPlainInts(
      Map<String, int>.from(
        (map['f'] as bc.BuiltMap?)?.toMap() ?? const {'z': 1},
      ),
    );
  }

  @override
  TvBuilt built(Map<String, bc.BuiltMap<String, int>> map) {
    return TvBuilt(
      (b) => b..f = bc.MapBuilder(map['f'] as bc.BuiltMap<String, int>),
    );
  }

  @override
  TvBuiltNull builtNull(Map<String, bc.BuiltMap<String, int>?> map) {
    return TvBuiltNull(
      (b) => b
        ..f = map['f'] != null
            ? bc.MapBuilder(map['f'] as bc.BuiltMap<String, int>)
            : null,
    );
  }

  @override
  TvBuilt builtDefault(Map<String, bc.BuiltMap<String, int>?> map) {
    return TvBuilt(
      (b) => b..f = bc.MapBuilder(map['f'] ?? bc.BuiltMap<String, int>()),
    );
  }

  @override
  TvBuiltNull builtDynamic(Map<String, dynamic> map) {
    return TvBuiltNull(
      (b) => b
        ..f = map['f'] != null
            ? bc.MapBuilder(Map<String, int>.from(map['f'] as Map))
            : null
        ..l = map['l'] != null
            ? bc.ListBuilder(List<int>.from(map['l'] as Iterable))
            : null,
    );
  }

  @override
  TvColl coll(TvSrc src) {
    return TvColl(
      (b) => b
        ..l = src.l.isNotEmpty
            ? bc.ListBuilder(
                (src.l.map((item) => item).toList(growable: true)) ??
                    bc.BuiltList<int>([9]),
              )
            : bc.ListBuilder(bc.BuiltList<int>([9]))
        ..s = bc.SetBuilder(src.s.map((item) => item).toSet())
        ..f = bc.MapBuilder(src.f.map((key, value) => MapEntry(key, value))),
    );
  }
}
''',
)
@Mapper()
abstract class TvMapper {
  TvShared shared(Map<String, bc.BuiltMap<String, int>> map);
  TvSharedNull sharedNull(Map<String, bc.BuiltMap<String, int>?> map);
  TvKeys keys(Map<String, Map<TvKey, int>> map);
  TvEnums enums(Map<String, List<TvKey>> map);
  TvEnum single(Map<String, TvKey> map);
  TvNested nested(Map<String, List<bc.BuiltMap<TvKey, int>>> map);
  TvDeep deep(Map<String, Map<TvKey, List<TvKey>>> map);
  TvPlainMap plainMap(Map<String, bc.BuiltMap<String, int>> map);
  @Mapping(target: 'f', defaultValue: "const {'z': 1}")
  TvPlainInts plainInts(Map<String, bc.BuiltMap<String, int>?> map);
  TvBuilt built(Map<String, bc.BuiltMap<String, int>> map);
  @Mapping(target: 'l', ignore: true)
  TvBuiltNull builtNull(Map<String, bc.BuiltMap<String, int>?> map);
  @Mapping(target: 'f', defaultValue: 'bc.BuiltMap<String, int>()')
  TvBuilt builtDefault(Map<String, bc.BuiltMap<String, int>?> map);
  TvBuiltNull builtDynamic(Map<String, dynamic> map);
  @Mapping(
      target: 'l',
      conditionExpression: 'src.l.isNotEmpty',
      defaultValue: 'bc.BuiltList<int>([9])')
  TvColl coll(TvSrc src);
}
