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

// Golden test source for import prefixes and members of the mapper named as
// the parameters of the generated closures.

// ignore_for_file: depend_on_referenced_packages, unused_import

import 'package:built_collection/built_collection.dart' as e;
import 'package:dart_mapper/dart_mapper.dart';
import 'package:source_gen_test/annotations.dart';

import 'closure_names_models.dart' as value;

@ShouldGenerate(
  r'''
class CnPrefixMapperImpl extends CnPrefixMapper {
  CnPrefixMapperImpl();

  @override
  value.CnNested fromMap(Map<String, dynamic> map) {
    return value.CnNested(
      (map['lists'] as Iterable)
          .map<e.BuiltList<int>>(
            (e0) => e.BuiltList.of(List<int>.from(e0 as Iterable)),
          )
          .toList(),
      (map['colors'] as Map).map<String, value.CnColor>(
        (key, value0) => MapEntry(
          key as String,
          value.CnColor.values.byName(value0 as String),
        ),
      ),
    );
  }
}
''',
)
@Mapper()
abstract class CnPrefixMapper {
  value.CnNested fromMap(Map<String, dynamic> map);
}

@ShouldGenerate(
  r'''
class CnMemberMapperImpl extends CnMemberMapper {
  CnMemberMapperImpl();

  @override
  value.CnBuilt fromMap(Map<String, dynamic> map) {
    return value.CnBuilt(
      (b0) => b0
        ..count = b(map['count'] as int, 1) + builder(map['count'] as int, 2),
    );
  }

  @override
  value.CnBuilt fromSource(value.CnCount source) {
    return value.CnBuilt(
      (builder) =>
          builder..count = b(source.count, 1) > 0 ? source.count ?? 9 : 9,
    );
  }
}
''',
)
@Mapper()
abstract class CnMemberMapper {
  @Mapping(
      target: 'count',
      expression:
          "b(map['count'] as int, 1) + builder(map['count'] as int, 2)")
  value.CnBuilt fromMap(Map<String, dynamic> map);

  @Mapping(
      target: 'count',
      conditionExpression: 'b(source.count, 1) > 0',
      defaultValue: '9')
  value.CnBuilt fromSource(value.CnCount source);

  int b(int number, int other) => number + other;

  int builder(int number, int other) => number * other;
}

@ShouldGenerate(
  r'''
class CnItemMapperImpl extends CnItemMapper {
  CnItemMapperImpl();

  @override
  value.CnTexts convert(value.CnNumbers source) {
    return value.CnTexts(
      source.items.map((item0) => item(item0)).toList(growable: true),
      source.named.map((key, value0) => MapEntry(key, item(value0))),
    );
  }
}
''',
)
@Mapper()
abstract class CnItemMapper {
  value.CnTexts convert(value.CnNumbers source);

  value.CnText item(value.CnNumber number) =>
      value.CnText('${number.number}');
}

@ShouldGenerate(
  r'''
class CnToMapMapperImpl extends CnToMapMapper {
  CnToMapMapperImpl();

  @override
  Map<String, dynamic> toMap(value.CnNumbers source) {
    return {
      'items': source.items.map((item0) => item(item0)).toList(),
      'named': source.named.map((key, value0) => MapEntry(key, item(value0))),
    };
  }
}
''',
)
@Mapper()
abstract class CnToMapMapper {
  Map<String, dynamic> toMap(value.CnNumbers source);

  Map<String, dynamic> item(value.CnNumber number) => {'n': number.number};
}
