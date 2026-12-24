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

// Golden test source for ValueMapping.throwError: every direction (enum to
// String, String to enum, enum to enum) x nullability of the source x
// nullability of the return type x kind of source (a specific value,
// anyRemaining, anyUnmapped, nullValue). The whole output is compared, so that
// the arms next to the error are pinned as well.
//
// nullValue with a non-nullable source is a build error: see
// enum_validation_error_test_src.dart.

import 'package:dart_mapper/dart_mapper.dart';
import 'package:source_gen_test/annotations.dart';

enum Status { paid, pending, unknown }

enum TargetStatus { paid, pending }

@ShouldGenerate(r'''
class EnumToStringNullableSourceMapperImpl
    extends EnumToStringNullableSourceMapper {
  EnumToStringNullableSourceMapperImpl();

  @override
  String? nullableSpecific([Status? status]) {
    return switch (status) {
      null => null,
      Status.paid => 'paid',
      Status.pending => 'pending',
      Status.unknown => throw ArgumentError(
        'Unknown value for enum Status: {$status}',
      ),
      // ignore:unreachable_switch_case
      _ => null,
    };
  }

  @override
  String requiredSpecific([Status? status]) {
    return switch (status) {
      null => throw ArgumentError.notNull(
        'The argument $status must not be null.',
      ),
      Status.paid => 'paid',
      Status.pending => 'pending',
      Status.unknown => throw ArgumentError(
        'Unknown value for enum Status: {$status}',
      ),
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$status}'),
    };
  }

  @override
  String? nullableAnyRemaining([Status? status]) {
    return switch (status) {
      null => null,
      Status.paid => 'paid',
      Status.pending => 'pending',
      Status.unknown => 'unknown',
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$status}'),
    };
  }

  @override
  String requiredAnyRemaining([Status? status]) {
    return switch (status) {
      null => throw ArgumentError.notNull(
        'The argument $status must not be null.',
      ),
      Status.paid => 'paid',
      Status.pending => 'pending',
      Status.unknown => 'unknown',
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$status}'),
    };
  }

  @override
  String? nullableAnyUnmapped([Status? status]) {
    return switch (status) {
      null => null,
      Status.paid => 'paid',
      Status.pending => 'pending',
      Status.unknown => 'unknown',
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$status}'),
    };
  }

  @override
  String requiredAnyUnmapped([Status? status]) {
    return switch (status) {
      null => throw ArgumentError.notNull(
        'The argument $status must not be null.',
      ),
      Status.paid => 'paid',
      Status.pending => 'pending',
      Status.unknown => 'unknown',
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$status}'),
    };
  }

  @override
  String? nullableNullValue([Status? status]) {
    return switch (status) {
      null => throw ArgumentError.notNull(
        'The argument $status must not be null.',
      ),
      Status.paid => 'paid',
      Status.pending => 'pending',
      Status.unknown => 'unknown',
      // ignore:unreachable_switch_case
      _ => null,
    };
  }

  @override
  String requiredNullValue([Status? status]) {
    return switch (status) {
      null => throw ArgumentError.notNull(
        'The argument $status must not be null.',
      ),
      Status.paid => 'paid',
      Status.pending => 'pending',
      Status.unknown => 'unknown',
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$status}'),
    };
  }
}
''')
@Mapper()
abstract class EnumToStringNullableSourceMapper {
  @ValueMapping(source: 'unknown', target: ValueMapping.throwError)
  String? nullableSpecific(Status? status);

  @ValueMapping(source: 'unknown', target: ValueMapping.throwError)
  String requiredSpecific(Status? status);

  @ValueMapping(source: ValueMapping.anyRemaining, target: ValueMapping.throwError)
  String? nullableAnyRemaining(Status? status);

  @ValueMapping(source: ValueMapping.anyRemaining, target: ValueMapping.throwError)
  String requiredAnyRemaining(Status? status);

  @ValueMapping(source: ValueMapping.anyUnmapped, target: ValueMapping.throwError)
  String? nullableAnyUnmapped(Status? status);

  @ValueMapping(source: ValueMapping.anyUnmapped, target: ValueMapping.throwError)
  String requiredAnyUnmapped(Status? status);

  @ValueMapping(source: ValueMapping.nullValue, target: ValueMapping.throwError)
  String? nullableNullValue(Status? status);

  @ValueMapping(source: ValueMapping.nullValue, target: ValueMapping.throwError)
  String requiredNullValue(Status? status);
}

@ShouldGenerate(r'''
class EnumToStringRequiredSourceMapperImpl
    extends EnumToStringRequiredSourceMapper {
  EnumToStringRequiredSourceMapperImpl();

  @override
  String? nullableSpecific(Status status) {
    return switch (status) {
      Status.paid => 'paid',
      Status.pending => 'pending',
      Status.unknown => throw ArgumentError(
        'Unknown value for enum Status: {$status}',
      ),
      // ignore:unreachable_switch_case
      _ => null,
    };
  }

  @override
  String requiredSpecific(Status status) {
    return switch (status) {
      Status.paid => 'paid',
      Status.pending => 'pending',
      Status.unknown => throw ArgumentError(
        'Unknown value for enum Status: {$status}',
      ),
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$status}'),
    };
  }

  @override
  String? nullableAnyRemaining(Status status) {
    return switch (status) {
      Status.paid => 'paid',
      Status.pending => 'pending',
      Status.unknown => 'unknown',
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$status}'),
    };
  }

  @override
  String requiredAnyRemaining(Status status) {
    return switch (status) {
      Status.paid => 'paid',
      Status.pending => 'pending',
      Status.unknown => 'unknown',
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$status}'),
    };
  }

  @override
  String? nullableAnyUnmapped(Status status) {
    return switch (status) {
      Status.paid => 'paid',
      Status.pending => 'pending',
      Status.unknown => 'unknown',
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$status}'),
    };
  }

  @override
  String requiredAnyUnmapped(Status status) {
    return switch (status) {
      Status.paid => 'paid',
      Status.pending => 'pending',
      Status.unknown => 'unknown',
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$status}'),
    };
  }
}
''')
@Mapper()
abstract class EnumToStringRequiredSourceMapper {
  @ValueMapping(source: 'unknown', target: ValueMapping.throwError)
  String? nullableSpecific(Status status);

  @ValueMapping(source: 'unknown', target: ValueMapping.throwError)
  String requiredSpecific(Status status);

  @ValueMapping(source: ValueMapping.anyRemaining, target: ValueMapping.throwError)
  String? nullableAnyRemaining(Status status);

  @ValueMapping(source: ValueMapping.anyRemaining, target: ValueMapping.throwError)
  String requiredAnyRemaining(Status status);

  @ValueMapping(source: ValueMapping.anyUnmapped, target: ValueMapping.throwError)
  String? nullableAnyUnmapped(Status status);

  @ValueMapping(source: ValueMapping.anyUnmapped, target: ValueMapping.throwError)
  String requiredAnyUnmapped(Status status);
}

@ShouldGenerate(r'''
class StringToEnumNullableSourceMapperImpl
    extends StringToEnumNullableSourceMapper {
  StringToEnumNullableSourceMapperImpl();

  @override
  Status? nullableSpecific([String? status]) {
    return switch (status) {
      null => null,
      'paid' => Status.paid,
      'pending' => Status.pending,
      'unknown' => throw ArgumentError(
        'Unknown value for enum Status: {$status}',
      ),
      // ignore:unreachable_switch_case
      _ => null,
    };
  }

  @override
  Status requiredSpecific([String? status]) {
    return switch (status) {
      null => throw ArgumentError.notNull(
        'The argument $status must not be null.',
      ),
      'paid' => Status.paid,
      'pending' => Status.pending,
      'unknown' => throw ArgumentError(
        'Unknown value for enum Status: {$status}',
      ),
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$status}'),
    };
  }

  @override
  Status? nullableAnyRemaining([String? status]) {
    return switch (status) {
      null => null,
      'paid' => Status.paid,
      'pending' => Status.pending,
      'unknown' => Status.unknown,
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$status}'),
    };
  }

  @override
  Status requiredAnyRemaining([String? status]) {
    return switch (status) {
      null => throw ArgumentError.notNull(
        'The argument $status must not be null.',
      ),
      'paid' => Status.paid,
      'pending' => Status.pending,
      'unknown' => Status.unknown,
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$status}'),
    };
  }

  @override
  Status? nullableAnyUnmapped([String? status]) {
    return switch (status) {
      null => null,
      'paid' => Status.paid,
      'pending' => Status.pending,
      'unknown' => Status.unknown,
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$status}'),
    };
  }

  @override
  Status requiredAnyUnmapped([String? status]) {
    return switch (status) {
      null => throw ArgumentError.notNull(
        'The argument $status must not be null.',
      ),
      'paid' => Status.paid,
      'pending' => Status.pending,
      'unknown' => Status.unknown,
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$status}'),
    };
  }

  @override
  Status? nullableNullValue([String? status]) {
    return switch (status) {
      null => throw ArgumentError.notNull(
        'The argument $status must not be null.',
      ),
      'paid' => Status.paid,
      'pending' => Status.pending,
      'unknown' => Status.unknown,
      // ignore:unreachable_switch_case
      _ => null,
    };
  }

  @override
  Status requiredNullValue([String? status]) {
    return switch (status) {
      null => throw ArgumentError.notNull(
        'The argument $status must not be null.',
      ),
      'paid' => Status.paid,
      'pending' => Status.pending,
      'unknown' => Status.unknown,
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$status}'),
    };
  }
}
''')
@Mapper()
abstract class StringToEnumNullableSourceMapper {
  @ValueMapping(source: 'unknown', target: ValueMapping.throwError)
  Status? nullableSpecific(String? status);

  @ValueMapping(source: 'unknown', target: ValueMapping.throwError)
  Status requiredSpecific(String? status);

  @ValueMapping(source: ValueMapping.anyRemaining, target: ValueMapping.throwError)
  Status? nullableAnyRemaining(String? status);

  @ValueMapping(source: ValueMapping.anyRemaining, target: ValueMapping.throwError)
  Status requiredAnyRemaining(String? status);

  @ValueMapping(source: ValueMapping.anyUnmapped, target: ValueMapping.throwError)
  Status? nullableAnyUnmapped(String? status);

  @ValueMapping(source: ValueMapping.anyUnmapped, target: ValueMapping.throwError)
  Status requiredAnyUnmapped(String? status);

  @ValueMapping(source: ValueMapping.nullValue, target: ValueMapping.throwError)
  Status? nullableNullValue(String? status);

  @ValueMapping(source: ValueMapping.nullValue, target: ValueMapping.throwError)
  Status requiredNullValue(String? status);
}

@ShouldGenerate(r'''
class StringToEnumRequiredSourceMapperImpl
    extends StringToEnumRequiredSourceMapper {
  StringToEnumRequiredSourceMapperImpl();

  @override
  Status? nullableSpecific(String status) {
    return switch (status) {
      'paid' => Status.paid,
      'pending' => Status.pending,
      'unknown' => throw ArgumentError(
        'Unknown value for enum Status: {$status}',
      ),
      // ignore:unreachable_switch_case
      _ => null,
    };
  }

  @override
  Status requiredSpecific(String status) {
    return switch (status) {
      'paid' => Status.paid,
      'pending' => Status.pending,
      'unknown' => throw ArgumentError(
        'Unknown value for enum Status: {$status}',
      ),
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$status}'),
    };
  }

  @override
  Status? nullableAnyRemaining(String status) {
    return switch (status) {
      'paid' => Status.paid,
      'pending' => Status.pending,
      'unknown' => Status.unknown,
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$status}'),
    };
  }

  @override
  Status requiredAnyRemaining(String status) {
    return switch (status) {
      'paid' => Status.paid,
      'pending' => Status.pending,
      'unknown' => Status.unknown,
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$status}'),
    };
  }

  @override
  Status? nullableAnyUnmapped(String status) {
    return switch (status) {
      'paid' => Status.paid,
      'pending' => Status.pending,
      'unknown' => Status.unknown,
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$status}'),
    };
  }

  @override
  Status requiredAnyUnmapped(String status) {
    return switch (status) {
      'paid' => Status.paid,
      'pending' => Status.pending,
      'unknown' => Status.unknown,
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$status}'),
    };
  }
}
''')
@Mapper()
abstract class StringToEnumRequiredSourceMapper {
  @ValueMapping(source: 'unknown', target: ValueMapping.throwError)
  Status? nullableSpecific(String status);

  @ValueMapping(source: 'unknown', target: ValueMapping.throwError)
  Status requiredSpecific(String status);

  @ValueMapping(source: ValueMapping.anyRemaining, target: ValueMapping.throwError)
  Status? nullableAnyRemaining(String status);

  @ValueMapping(source: ValueMapping.anyRemaining, target: ValueMapping.throwError)
  Status requiredAnyRemaining(String status);

  @ValueMapping(source: ValueMapping.anyUnmapped, target: ValueMapping.throwError)
  Status? nullableAnyUnmapped(String status);

  @ValueMapping(source: ValueMapping.anyUnmapped, target: ValueMapping.throwError)
  Status requiredAnyUnmapped(String status);
}

@ShouldGenerate(r'''
class EnumToEnumNullableSourceMapperImpl
    extends EnumToEnumNullableSourceMapper {
  EnumToEnumNullableSourceMapperImpl();

  @override
  TargetStatus? nullableSpecific([Status? status]) {
    return switch (status) {
      null => null,
      Status.paid => TargetStatus.paid,
      Status.pending => TargetStatus.pending,
      Status.unknown => throw ArgumentError(
        'Unknown value for enum TargetStatus: {$status}',
      ),
      // ignore:unreachable_switch_case
      _ => null,
    };
  }

  @override
  TargetStatus requiredSpecific([Status? status]) {
    return switch (status) {
      null => throw ArgumentError.notNull(
        'The argument $status must not be null.',
      ),
      Status.paid => TargetStatus.paid,
      Status.pending => TargetStatus.pending,
      Status.unknown => throw ArgumentError(
        'Unknown value for enum TargetStatus: {$status}',
      ),
      // ignore:unreachable_switch_case
      _ => throw ArgumentError(
        'Unknown value for enum TargetStatus: {$status}',
      ),
    };
  }

  @override
  TargetStatus? nullableAnyRemaining([Status? status]) {
    return switch (status) {
      null => null,
      Status.paid => TargetStatus.paid,
      Status.pending => TargetStatus.pending,
      // ignore:unreachable_switch_case
      _ => throw ArgumentError(
        'Unknown value for enum TargetStatus: {$status}',
      ),
    };
  }

  @override
  TargetStatus requiredAnyRemaining([Status? status]) {
    return switch (status) {
      null => throw ArgumentError.notNull(
        'The argument $status must not be null.',
      ),
      Status.paid => TargetStatus.paid,
      Status.pending => TargetStatus.pending,
      // ignore:unreachable_switch_case
      _ => throw ArgumentError(
        'Unknown value for enum TargetStatus: {$status}',
      ),
    };
  }

  @override
  TargetStatus? nullableAnyUnmapped([Status? status]) {
    return switch (status) {
      null => null,
      Status.paid => TargetStatus.paid,
      Status.pending => TargetStatus.pending,
      // ignore:unreachable_switch_case
      _ => throw ArgumentError(
        'Unknown value for enum TargetStatus: {$status}',
      ),
    };
  }

  @override
  TargetStatus requiredAnyUnmapped([Status? status]) {
    return switch (status) {
      null => throw ArgumentError.notNull(
        'The argument $status must not be null.',
      ),
      Status.paid => TargetStatus.paid,
      Status.pending => TargetStatus.pending,
      // ignore:unreachable_switch_case
      _ => throw ArgumentError(
        'Unknown value for enum TargetStatus: {$status}',
      ),
    };
  }

  @override
  TargetStatus? nullableNullValue([Status? status]) {
    return switch (status) {
      null => throw ArgumentError.notNull(
        'The argument $status must not be null.',
      ),
      Status.paid => TargetStatus.paid,
      Status.pending => TargetStatus.pending,
      Status.unknown => TargetStatus.pending,
      // ignore:unreachable_switch_case
      _ => null,
    };
  }

  @override
  TargetStatus requiredNullValue([Status? status]) {
    return switch (status) {
      null => throw ArgumentError.notNull(
        'The argument $status must not be null.',
      ),
      Status.paid => TargetStatus.paid,
      Status.pending => TargetStatus.pending,
      Status.unknown => TargetStatus.pending,
      // ignore:unreachable_switch_case
      _ => throw ArgumentError(
        'Unknown value for enum TargetStatus: {$status}',
      ),
    };
  }
}
''')
@Mapper()
abstract class EnumToEnumNullableSourceMapper {
  @ValueMapping(source: 'unknown', target: ValueMapping.throwError)
  TargetStatus? nullableSpecific(Status? status);

  @ValueMapping(source: 'unknown', target: ValueMapping.throwError)
  TargetStatus requiredSpecific(Status? status);

  @ValueMapping(source: ValueMapping.anyRemaining, target: ValueMapping.throwError)
  TargetStatus? nullableAnyRemaining(Status? status);

  @ValueMapping(source: ValueMapping.anyRemaining, target: ValueMapping.throwError)
  TargetStatus requiredAnyRemaining(Status? status);

  @ValueMapping(source: ValueMapping.anyUnmapped, target: ValueMapping.throwError)
  TargetStatus? nullableAnyUnmapped(Status? status);

  @ValueMapping(source: ValueMapping.anyUnmapped, target: ValueMapping.throwError)
  TargetStatus requiredAnyUnmapped(Status? status);

  @ValueMapping(source: ValueMapping.nullValue, target: ValueMapping.throwError)
  @ValueMapping(source: 'unknown', target: 'pending')
  TargetStatus? nullableNullValue(Status? status);

  @ValueMapping(source: ValueMapping.nullValue, target: ValueMapping.throwError)
  @ValueMapping(source: 'unknown', target: 'pending')
  TargetStatus requiredNullValue(Status? status);
}

@ShouldGenerate(r'''
class EnumToEnumRequiredSourceMapperImpl
    extends EnumToEnumRequiredSourceMapper {
  EnumToEnumRequiredSourceMapperImpl();

  @override
  TargetStatus? nullableSpecific(Status status) {
    return switch (status) {
      Status.paid => TargetStatus.paid,
      Status.pending => TargetStatus.pending,
      Status.unknown => throw ArgumentError(
        'Unknown value for enum TargetStatus: {$status}',
      ),
      // ignore:unreachable_switch_case
      _ => null,
    };
  }

  @override
  TargetStatus requiredSpecific(Status status) {
    return switch (status) {
      Status.paid => TargetStatus.paid,
      Status.pending => TargetStatus.pending,
      Status.unknown => throw ArgumentError(
        'Unknown value for enum TargetStatus: {$status}',
      ),
      // ignore:unreachable_switch_case
      _ => throw ArgumentError(
        'Unknown value for enum TargetStatus: {$status}',
      ),
    };
  }

  @override
  TargetStatus? nullableAnyRemaining(Status status) {
    return switch (status) {
      Status.paid => TargetStatus.paid,
      Status.pending => TargetStatus.pending,
      // ignore:unreachable_switch_case
      _ => throw ArgumentError(
        'Unknown value for enum TargetStatus: {$status}',
      ),
    };
  }

  @override
  TargetStatus requiredAnyRemaining(Status status) {
    return switch (status) {
      Status.paid => TargetStatus.paid,
      Status.pending => TargetStatus.pending,
      // ignore:unreachable_switch_case
      _ => throw ArgumentError(
        'Unknown value for enum TargetStatus: {$status}',
      ),
    };
  }

  @override
  TargetStatus? nullableAnyUnmapped(Status status) {
    return switch (status) {
      Status.paid => TargetStatus.paid,
      Status.pending => TargetStatus.pending,
      // ignore:unreachable_switch_case
      _ => throw ArgumentError(
        'Unknown value for enum TargetStatus: {$status}',
      ),
    };
  }

  @override
  TargetStatus requiredAnyUnmapped(Status status) {
    return switch (status) {
      Status.paid => TargetStatus.paid,
      Status.pending => TargetStatus.pending,
      // ignore:unreachable_switch_case
      _ => throw ArgumentError(
        'Unknown value for enum TargetStatus: {$status}',
      ),
    };
  }
}
''')
@Mapper()
abstract class EnumToEnumRequiredSourceMapper {
  @ValueMapping(source: 'unknown', target: ValueMapping.throwError)
  TargetStatus? nullableSpecific(Status status);

  @ValueMapping(source: 'unknown', target: ValueMapping.throwError)
  TargetStatus requiredSpecific(Status status);

  @ValueMapping(source: ValueMapping.anyRemaining, target: ValueMapping.throwError)
  TargetStatus? nullableAnyRemaining(Status status);

  @ValueMapping(source: ValueMapping.anyRemaining, target: ValueMapping.throwError)
  TargetStatus requiredAnyRemaining(Status status);

  @ValueMapping(source: ValueMapping.anyUnmapped, target: ValueMapping.throwError)
  TargetStatus? nullableAnyUnmapped(Status status);

  @ValueMapping(source: ValueMapping.anyUnmapped, target: ValueMapping.throwError)
  TargetStatus requiredAnyUnmapped(Status status);
}
