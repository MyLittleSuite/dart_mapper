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

// Golden test source for defaultValue on the collections read from a map
// (#147): a value of the target, whose items are not converted again.

// ignore_for_file: depend_on_referenced_packages

import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:dart_mapper/dart_mapper.dart';
import 'package:source_gen_test/annotations.dart';

enum CdRole { admin, user }

class CdItem {
  final int id;
  const CdItem(this.id);
}

class CdPlain {
  final List<CdRole> roles;
  final Set<CdItem> items;
  final Map<String, CdRole> byName;
  final BuiltList<CdRole> builtRoles;
  final BuiltMap<String, int> counts;
  final List<String> tags;
  final Map<CdRole, int>? byRole;
  const CdPlain(
      {required this.roles,
      required this.items,
      required this.byName,
      required this.builtRoles,
      required this.counts,
      required this.tags,
      this.byRole});
}

abstract class CdBuilt implements Built<CdBuilt, CdBuiltBuilder> {
  BuiltList<CdRole> get roles;
  BuiltSet<CdRole>? get roleSet;
  BuiltMap<String, CdRole> get byName;
  BuiltMap<String, int> get counts;

  factory CdBuilt([void Function(CdBuiltBuilder)? updates]) =>
      throw UnimplementedError();
}

abstract class CdBuiltBuilder implements Builder<CdBuilt, CdBuiltBuilder> {}

@ShouldGenerate(
  r'''
class CdPlainMapperImpl extends CdPlainMapper {
  CdPlainMapperImpl();

  @override
  CdPlain fromMap(Map<String, dynamic> map) {
    return CdPlain(
      roles: map['roles'] != null
          ? (map['roles'] as Iterable)
                .map<CdRole>((e) => CdRole.values.byName(e as String))
                .toList()
          : const [CdRole.admin],
      items: map['items'] != null
          ? (map['items'] as Iterable)
                .map<CdItem>(
                  (e) => _mapMapToCdItem(Map<String, dynamic>.from(e as Map)),
                )
                .toSet()
          : const {CdItem(1)},
      byName: map['byName'] != null
          ? (map['byName'] as Map).map<String, CdRole>(
              (key, value) => MapEntry(
                key as String,
                CdRole.values.byName(value as String),
              ),
            )
          : const {'a': CdRole.user},
      builtRoles: BuiltList.of(
        map['builtRoles'] != null
            ? (map['builtRoles'] as Iterable)
                  .map<CdRole>((e) => CdRole.values.byName(e as String))
                  .toList()
            : BuiltList([CdRole.user]),
      ),
      counts: map['counts'] != null
          ? BuiltMap.of(Map<String, int>.from(map['counts'] as Map))
          : BuiltMap(),
      tags: List<String>.from(map['tags'] as Iterable? ?? const ['x']),
      byRole: map['byRole'] != null
          ? (map['byRole'] as Map).map<CdRole, int>(
              (key, value) =>
                  MapEntry(CdRole.values.byName(key as String), value as int),
            )
          : const {CdRole.admin: 1},
    );
  }

  CdItem _mapMapToCdItem(Map<String, dynamic> map) {
    return CdItem(map['id'] as int);
  }
}
''',
)
@Mapper()
abstract class CdPlainMapper {
  @Mapping(target: 'roles', defaultValue: 'const [CdRole.admin]')
  @Mapping(target: 'items', defaultValue: 'const {CdItem(1)}')
  @Mapping(target: 'byName', defaultValue: "const {'a': CdRole.user}")
  @Mapping(target: 'builtRoles', defaultValue: 'BuiltList([CdRole.user])')
  @Mapping(target: 'counts', defaultValue: 'BuiltMap()')
  @Mapping(target: 'tags', defaultValue: "const ['x']")
  @Mapping(target: 'byRole', defaultValue: 'const {CdRole.admin: 1}')
  CdPlain fromMap(Map<String, dynamic> map);
}

@ShouldGenerate(
  r'''
class CdBuiltMapperImpl extends CdBuiltMapper {
  CdBuiltMapperImpl();

  @override
  CdBuilt fromMap(Map<String, dynamic> map) {
    return CdBuilt(
      (b) => b
        ..roles = ListBuilder(
          map['roles'] != null
              ? (map['roles'] as Iterable)
                    .map<CdRole>((e) => CdRole.values.byName(e as String))
                    .toList()
              : BuiltList<CdRole>([CdRole.admin]),
        )
        ..roleSet = SetBuilder(
          map['roleSet'] != null
              ? (map['roleSet'] as Iterable)
                    .map<CdRole>((e) => CdRole.values.byName(e as String))
                    .toSet()
              : BuiltSet<CdRole>([CdRole.admin]),
        )
        ..byName = MapBuilder(
          map['byName'] != null
              ? (map['byName'] as Map).map<String, CdRole>(
                  (key, value) => MapEntry(
                    key as String,
                    CdRole.values.byName(value as String),
                  ),
                )
              : BuiltMap<String, CdRole>({'a': CdRole.user}),
        )
        ..counts = MapBuilder(
          map['counts'] != null
              ? Map<String, int>.from(map['counts'] as Map)
              : BuiltMap<String, int>(),
        ),
    );
  }
}
''',
)
@Mapper()
abstract class CdBuiltMapper {
  @Mapping(target: 'roles', defaultValue: 'BuiltList<CdRole>([CdRole.admin])')
  @Mapping(target: 'roleSet', defaultValue: 'BuiltSet<CdRole>([CdRole.admin])')
  @Mapping(
      target: 'byName',
      defaultValue: "BuiltMap<String, CdRole>({'a': CdRole.user})")
  @Mapping(target: 'counts', defaultValue: 'BuiltMap<String, int>()')
  CdBuilt fromMap(Map<String, dynamic> map);
}
