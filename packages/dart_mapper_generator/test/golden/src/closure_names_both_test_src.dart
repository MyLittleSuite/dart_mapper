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

// Golden test source for a library imported both with and without a prefix,
// which is also the name of a parameter.

// ignore_for_file: depend_on_referenced_packages, unused_import

import 'package:built_collection/built_collection.dart';
import 'package:built_collection/built_collection.dart' as e;
import 'package:dart_mapper/dart_mapper.dart';
import 'package:source_gen_test/annotations.dart';

import 'closure_names_models.dart';

@ShouldGenerate(
  r'''
class CnBothMapperImpl extends CnBothMapper {
  CnBothMapperImpl();

  @override
  CnNested fromMap(Map<String, dynamic> e) {
    return CnNested(
      (e['lists'] as Iterable)
          .map<BuiltList<int>>(
            (e0) => BuiltList.of(List<int>.from(e0 as Iterable)),
          )
          .toList(),
      (e['colors'] as Map).map<String, CnColor>(
        (key, value) =>
            MapEntry(key as String, CnColor.values.byName(value as String)),
      ),
    );
  }
}
''',
)
@Mapper()
abstract class CnBothMapper {
  CnNested fromMap(Map<String, dynamic> e);
}

@ShouldGenerate(
  r'''
class CnReadMapperImpl extends CnReadMapper {
  CnReadMapperImpl();

  @override
  CnTexts fromMap(Map<String, dynamic> map) {
    return CnTexts(
      (map['items'] as Iterable)
          .map<CnText>((e0) => value(Map<String, dynamic>.from(e0 as Map)))
          .toList(),
      (map['named'] as Map).map<String, CnText>(
        (key, value0) => MapEntry(
          key as String,
          value(Map<String, dynamic>.from(value0 as Map)),
        ),
      ),
    );
  }
}
''',
)
@Mapper()
abstract class CnReadMapper {
  CnTexts fromMap(Map<String, dynamic> map);

  CnText value(Map<String, dynamic> map) => CnText('${map['n']}');
}
