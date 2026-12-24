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

import 'package:dart_mapper/dart_mapper.dart';
import 'package:dart_mapper_example/enums/enums.dart';

part 'enum_mapper.g.dart';

@Mapper()
abstract class EnumMapper {
  EnumTarget toTarget(EnumSource source);

  @ValueMapping(target: 'element14', source: 'element41')
  UnbalancedEnumTarget toTargetCustom(EnumSource source);

  EnumTarget toTargetWithSourceString(String source);

  String toStringTargetWithEnumSource(EnumSource source);

  @ValueMapping(target: 'element1', source: '1')
  @ValueMapping(target: 'element2', source: '2')
  @ValueMapping(target: 'element14', source: '14')
  UnbalancedEnumTarget toTargetWithSourceInt(int source);

  @ValueMapping(target: 'element1', source: '1')
  @ValueMapping(target: 'element2', source: '2')
  @ValueMapping(target: 'element14', source: '14')
  UnbalancedEnumTarget? toNullableTargetWithSourceInt(int source);

  @ValueMapping(target: '1', source: 'element1')
  @ValueMapping(target: '2', source: 'element2')
  @ValueMapping(target: '41', source: 'element41')
  int toIntTargetWithEnumSource(EnumSource source);

  EnumTarget toTargetWithNullableSource(EnumSource? source);

  EnumTarget? toTargetNullable(EnumSource source);

  EnumTarget? toTargetNullableBoth(EnumSource? source);

  // COLL-05: auto-populates switch cases from enum value .name — no @ValueMapping needed
  EnumTarget toTargetFromStringAutoPopulated(String source);
}

@Mapper()
abstract class AnyRemainingEnumMapper {
  @ValueMapping(source: ValueMapping.anyRemaining, target: 'blue')
  PrimaryTargetColor convert(ExtendedSourceColor source);
}

@Mapper()
abstract class AnyUnmappedEnumMapper {
  @ValueMapping(source: ValueMapping.anyUnmapped, target: ValueMapping.nullValue)
  PrimaryTargetColor? convert(ExtendedSourceColor source);
}

@Mapper()
abstract class NullValueSourceEnumMapper {
  @ValueMapping(source: ValueMapping.anyRemaining, target: 'blue')
  @ValueMapping(source: ValueMapping.nullValue, target: 'red')
  PrimaryTargetColor convertNullable(ExtendedSourceColor? source);
}

/// `unknown` only exists inside the app: it is never serialized, nor accepted
/// from the outside.
@Mapper()
abstract class ThrowErrorEnumMapper {
  @ValueMapping(source: 'unknown', target: ValueMapping.throwError)
  String? toRaw(PaymentStatus? status);

  @ValueMapping(
    source: 'unknown',
    target: ValueMapping.throwError,
    errorMessage: 'Status unknown cannot be serialized',
  )
  @ValueMapping(
    source: ValueMapping.nullValue,
    target: ValueMapping.throwError,
    errorMessage: 'A status is required',
  )
  String? toRawWithMessage(PaymentStatus? status);

  @ValueMapping(source: 'unknown', target: ValueMapping.throwError)
  @ValueMapping(source: ValueMapping.anyRemaining, target: 'pending')
  PaymentStatus fromRaw(String raw);

  @ValueMapping(source: 'paid', target: '1')
  @ValueMapping(source: ValueMapping.anyRemaining, target: ValueMapping.throwError)
  int? toCode(PaymentStatus status);

  @ValueMapping(source: 'unknown', target: ValueMapping.throwError)
  PaymentStatusDto toDto(PaymentStatus status);
}
