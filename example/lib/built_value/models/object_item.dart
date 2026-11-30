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

import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';

part 'object_item.g.dart';

@BuiltValue()
abstract class BVObjectInner
    implements Built<BVObjectInner, BVObjectInnerBuilder> {
  String get name;

  BVObjectInner._();

  // ignore: use_function_type_syntax_for_parameters
  factory BVObjectInner([void updates(BVObjectInnerBuilder b)]) =
      _$BVObjectInner;
}

@BuiltValue()
abstract class BVObjectSource
    implements Built<BVObjectSource, BVObjectSourceBuilder> {
  Object get payload;

  BuiltMap<String, Object> get metadata;

  BuiltList<Object>? get items;

  Object get tag;

  Object? get inner;

  BVObjectSource._();

  // ignore: use_function_type_syntax_for_parameters
  factory BVObjectSource([void updates(BVObjectSourceBuilder b)]) =
      _$BVObjectSource;
}

@BuiltValue()
abstract class BVObjectTarget
    implements Built<BVObjectTarget, BVObjectTargetBuilder> {
  Object get payload;

  BuiltMap<String, Object> get metadata;

  BuiltList<Object>? get items;

  String get tag;

  BVObjectInner? get inner;

  BVObjectTarget._();

  // ignore: use_function_type_syntax_for_parameters
  factory BVObjectTarget([void updates(BVObjectTargetBuilder b)]) =
      _$BVObjectTarget;
}
