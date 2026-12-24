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

// Golden test source for the validations of @ValueMapping, applied to every
// direction: enum to String (and other raw types), String to enum and enum to
// enum. enum to String has no unmapped values: they are matched by name.

import 'package:dart_mapper/dart_mapper.dart';
import 'package:source_gen_test/annotations.dart';

enum Status { paid, pending, unknown }

enum TargetStatus { paid, pending }

@ShouldThrow(
  '<THROW_ERROR> cannot be used as a source. '
  'Use it as the target of the value that must throw an error.',
)
@Mapper()
abstract class ThrowErrorSourceEnumToStringMapper {
  @ValueMapping(source: ValueMapping.throwError, target: 'other')
  String? convert(Status status);
}

@ShouldThrow(
  'errorMessage requires the <THROW_ERROR> target, but the '
  "@ValueMapping of source 'unknown' has target 'other'. "
  'Use target: ValueMapping.throwError or remove errorMessage.',
)
@Mapper()
abstract class ErrorMessageWithoutThrowErrorEnumToStringMapper {
  @ValueMapping(source: 'unknown', target: 'other', errorMessage: 'Nope')
  String? convert(Status status);
}

@ShouldThrow(
  '<ANY_REMAINING> and <ANY_UNMAPPED> cannot be used on the same method. '
  'Use <ANY_REMAINING> to map to a default value, or <ANY_UNMAPPED> to map to null.',
)
@Mapper()
abstract class BothFallbacksEnumToStringMapper {
  @ValueMapping(source: ValueMapping.anyRemaining, target: ValueMapping.throwError)
  @ValueMapping(source: ValueMapping.anyUnmapped, target: ValueMapping.nullValue)
  String? convert(Status status);
}

@ShouldThrow(
  '<ANY_UNMAPPED> requires a nullable return type. '
  'Change the return type to a nullable type (e.g., String?).',
)
@Mapper()
abstract class AnyUnmappedRequiredReturnEnumToStringMapper {
  @ValueMapping(source: ValueMapping.anyUnmapped, target: ValueMapping.nullValue)
  String convert(Status status);
}

@ShouldThrow(
  '<NULL> source requires a nullable source type. '
  'Change the parameter type to nullable (e.g., Status?).',
)
@Mapper()
abstract class NullValueRequiredSourceEnumToStringMapper {
  @ValueMapping(source: ValueMapping.nullValue, target: ValueMapping.throwError)
  String? convert(Status status);
}

@ShouldThrow(
  '<THROW_ERROR> cannot be used as a source. '
  'Use it as the target of the value that must throw an error.',
)
@Mapper()
abstract class ThrowErrorSourceStringToEnumMapper {
  @ValueMapping(source: ValueMapping.throwError, target: 'paid')
  Status? convert(String status);
}

@ShouldThrow(
  'errorMessage requires the <THROW_ERROR> target, but the '
  "@ValueMapping of source 'unknown' has target 'paid'. "
  'Use target: ValueMapping.throwError or remove errorMessage.',
)
@Mapper()
abstract class ErrorMessageWithoutThrowErrorStringToEnumMapper {
  @ValueMapping(source: 'unknown', target: 'paid', errorMessage: 'Nope')
  Status? convert(String status);
}

@ShouldThrow(
  '<ANY_REMAINING> and <ANY_UNMAPPED> cannot be used on the same method. '
  'Use <ANY_REMAINING> to map to a default value, or <ANY_UNMAPPED> to map to null.',
)
@Mapper()
abstract class BothFallbacksStringToEnumMapper {
  @ValueMapping(source: ValueMapping.anyRemaining, target: ValueMapping.throwError)
  @ValueMapping(source: ValueMapping.anyUnmapped, target: ValueMapping.nullValue)
  Status? convert(String status);
}

@ShouldThrow(
  '<ANY_UNMAPPED> requires a nullable return type. '
  'Change the return type to a nullable type (e.g., Status?).',
)
@Mapper()
abstract class AnyUnmappedRequiredReturnStringToEnumMapper {
  @ValueMapping(source: ValueMapping.anyUnmapped, target: ValueMapping.nullValue)
  Status convert(String status);
}

@ShouldThrow(
  '<NULL> source requires a nullable source type. '
  'Change the parameter type to nullable (e.g., String?).',
)
@Mapper()
abstract class NullValueRequiredSourceStringToEnumMapper {
  @ValueMapping(source: ValueMapping.nullValue, target: ValueMapping.throwError)
  Status? convert(String status);
}

@ShouldThrow(
  '<THROW_ERROR> cannot be used as a source. '
  'Use it as the target of the value that must throw an error.',
)
@Mapper()
abstract class ThrowErrorSourceEnumToEnumMapper {
  @ValueMapping(source: ValueMapping.throwError, target: 'paid')
  TargetStatus? convert(Status status);
}

@ShouldThrow(
  'errorMessage requires the <THROW_ERROR> target, but the '
  "@ValueMapping of source 'unknown' has target 'paid'. "
  'Use target: ValueMapping.throwError or remove errorMessage.',
)
@Mapper()
abstract class ErrorMessageWithoutThrowErrorEnumToEnumMapper {
  @ValueMapping(source: 'unknown', target: 'paid', errorMessage: 'Nope')
  TargetStatus? convert(Status status);
}

@ShouldThrow(
  '<ANY_REMAINING> and <ANY_UNMAPPED> cannot be used on the same method. '
  'Use <ANY_REMAINING> to map to a default value, or <ANY_UNMAPPED> to map to null.',
)
@Mapper()
abstract class BothFallbacksEnumToEnumMapper {
  @ValueMapping(source: ValueMapping.anyRemaining, target: ValueMapping.throwError)
  @ValueMapping(source: ValueMapping.anyUnmapped, target: ValueMapping.nullValue)
  TargetStatus? convert(Status status);
}

@ShouldThrow(
  '<ANY_UNMAPPED> requires a nullable return type. '
  'Change the return type to a nullable type (e.g., TargetStatus?).',
)
@Mapper()
abstract class AnyUnmappedRequiredReturnEnumToEnumMapper {
  @ValueMapping(source: ValueMapping.anyUnmapped, target: ValueMapping.nullValue)
  TargetStatus convert(Status status);
}

@ShouldThrow(
  '<NULL> source requires a nullable source type. '
  'Change the parameter type to nullable (e.g., Status?).',
)
@Mapper()
abstract class NullValueRequiredSourceEnumToEnumMapper {
  @ValueMapping(source: ValueMapping.nullValue, target: ValueMapping.throwError)
  TargetStatus? convert(Status status);
}

@ShouldThrow(
  'Unmapped source enum values: pending. '
  'Provide @ValueMapping for each value or use '
  '<ANY_REMAINING>/<ANY_UNMAPPED> as a default fallback.',
)
@Mapper()
abstract class UnmappedEnumToIntMapper {
  @ValueMapping(source: 'paid', target: '1')
  @ValueMapping(source: 'unknown', target: ValueMapping.throwError)
  int? convert(Status status);
}

@ShouldThrow(
  'Unmapped source enum values: unknown. '
  'Provide @ValueMapping for each value or use '
  '<ANY_REMAINING>/<ANY_UNMAPPED> as a default fallback.',
)
@Mapper()
abstract class UnmappedEnumToEnumMapper {
  @ValueMapping(source: 'pending', target: ValueMapping.throwError)
  TargetStatus? convert(Status status);
}
