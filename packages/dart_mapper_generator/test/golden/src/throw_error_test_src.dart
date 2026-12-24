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

// Golden test source for ValueMapping.throwError: errorMessage, raw types other
// than String, escaping, import aliases, @InheritConfiguration, and explicit
// sources next to the auto-populated ones.

import 'package:dart_mapper/dart_mapper.dart';
import 'package:source_gen_test/annotations.dart';

import 'alias_inner.dart' as inner;

enum Status { paid, pending, unknown }

enum TargetStatus { paid, pending }

// A custom errorMessage, for every kind of source.
@ShouldGenerate(r'''
class ErrorMessageMapperImpl extends ErrorMessageMapper {
  ErrorMessageMapperImpl();

  @override
  String? toRaw([Status? status]) {
    return switch (status) {
      null => throw ArgumentError('Status is missing'),
      Status.paid => 'paid',
      Status.pending => 'pending',
      Status.unknown => throw ArgumentError(
        'Status unknown cannot be serialized',
      ),
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Status not handled'),
    };
  }

  @override
  Status fromRaw(String raw) {
    return switch (raw) {
      'paid' => Status.paid,
      'pending' => Status.pending,
      'unknown' => throw ArgumentError('unknown is reserved'),
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Not a status'),
    };
  }

  @override
  TargetStatus toTarget(Status status) {
    return switch (status) {
      Status.paid => TargetStatus.paid,
      Status.pending => TargetStatus.pending,
      Status.unknown => throw ArgumentError('No target for unknown'),
      // ignore:unreachable_switch_case
      _ => throw ArgumentError(
        'Unknown value for enum TargetStatus: {$status}',
      ),
    };
  }
}
''')
@Mapper()
abstract class ErrorMessageMapper {
  @ValueMapping(
    source: 'unknown',
    target: ValueMapping.throwError,
    errorMessage: 'Status unknown cannot be serialized',
  )
  @ValueMapping(
    source: ValueMapping.nullValue,
    target: ValueMapping.throwError,
    errorMessage: 'Status is missing',
  )
  @ValueMapping(
    source: ValueMapping.anyRemaining,
    target: ValueMapping.throwError,
    errorMessage: 'Status not handled',
  )
  String? toRaw(Status? status);

  @ValueMapping(
    source: 'unknown',
    target: ValueMapping.throwError,
    errorMessage: 'unknown is reserved',
  )
  @ValueMapping(
    source: ValueMapping.anyUnmapped,
    target: ValueMapping.throwError,
    errorMessage: 'Not a status',
  )
  Status fromRaw(String raw);

  @ValueMapping(
    source: 'unknown',
    target: ValueMapping.throwError,
    errorMessage: 'No target for unknown',
  )
  TargetStatus toTarget(Status status);
}

// The message is a literal: `$`, quotes, backslashes and line breaks are
// escaped, nothing is interpolated.
@ShouldGenerate(r'''
class EscapedErrorMessageMapperImpl extends EscapedErrorMessageMapper {
  EscapedErrorMessageMapperImpl();

  @override
  String? toRaw(Status status) {
    return switch (status) {
      Status.paid => 'paid',
      Status.pending => 'pending',
      Status.unknown => throw ArgumentError(
        'It\'s \$status, \${status.name}, C:\\new\r\n"done"',
      ),
      // ignore:unreachable_switch_case
      _ => null,
    };
  }
}
''')
@Mapper()
abstract class EscapedErrorMessageMapper {
  @ValueMapping(
    source: 'unknown',
    target: ValueMapping.throwError,
    errorMessage: 'It\'s \$status, \${status.name}, C:\\new\r\n"done"',
  )
  String? toRaw(Status status);
}

enum $Dollar { value, $unknown }

enum DollarTarget { value }

// `$` in the enum, value and parameter names.
@ShouldGenerate(r'''
class DollarNamesMapperImpl extends DollarNamesMapper {
  DollarNamesMapperImpl();

  @override
  String? toRaw([$Dollar? $value]) {
    return switch ($value) {
      null => throw ArgumentError.notNull(
        'The argument ${$value} must not be null.',
      ),
      $Dollar.value => 'value',
      $Dollar.$unknown => throw ArgumentError(
        'Unknown value for enum \$Dollar: {${$value}}',
      ),
      // ignore:unreachable_switch_case
      _ => null,
    };
  }

  @override
  $Dollar fromRaw(String $value) {
    return switch ($value) {
      'value' => $Dollar.value,
      '\$unknown' => throw ArgumentError(
        'Unknown value for enum \$Dollar: {${$value}}',
      ),
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum \$Dollar: {${$value}}'),
    };
  }

  @override
  DollarTarget toTarget($Dollar value) {
    return switch (value) {
      $Dollar.value => DollarTarget.value,
      $Dollar.$unknown => throw ArgumentError(
        'Unknown value for enum DollarTarget: {$value}',
      ),
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum DollarTarget: {$value}'),
    };
  }
}
''')
@Mapper()
abstract class DollarNamesMapper {
  @ValueMapping(source: r'$unknown', target: ValueMapping.throwError)
  @ValueMapping(source: ValueMapping.nullValue, target: ValueMapping.throwError)
  String? toRaw($Dollar? $value);

  @ValueMapping(source: r'$unknown', target: ValueMapping.throwError)
  $Dollar fromRaw(String $value);

  @ValueMapping(source: r'$unknown', target: ValueMapping.throwError)
  DollarTarget toTarget($Dollar value);
}

// Raw types other than String.
@ShouldGenerate(r'''
class RawTypesMapperImpl extends RawTypesMapper {
  RawTypesMapperImpl();

  @override
  int? toInt(Status status) {
    return switch (status) {
      Status.paid => int.tryParse('1'),
      Status.pending => int.tryParse('2'),
      Status.unknown => throw ArgumentError(
        'Unknown value for enum Status: {$status}',
      ),
      // ignore:unreachable_switch_case
      _ => null,
    };
  }

  @override
  int? remainingToInt(Status status) {
    return switch (status) {
      Status.paid => int.tryParse('1'),
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$status}'),
    };
  }

  @override
  Status? fromInt(int code) {
    return switch (code) {
      1 => Status.paid,
      2 => Status.pending,
      99 => throw ArgumentError('Unknown value for enum Status: {$code}'),
      // ignore:unreachable_switch_case
      _ => null,
    };
  }
}
''')
@Mapper()
abstract class RawTypesMapper {
  @ValueMapping(source: 'paid', target: '1')
  @ValueMapping(source: 'pending', target: '2')
  @ValueMapping(source: 'unknown', target: ValueMapping.throwError)
  int? toInt(Status status);

  // No name matching for int: `pending` and `unknown` are remaining values.
  @ValueMapping(source: 'paid', target: '1')
  @ValueMapping(source: ValueMapping.anyRemaining, target: ValueMapping.throwError)
  int? remainingToInt(Status status);

  @ValueMapping(source: '1', target: 'paid')
  @ValueMapping(source: '2', target: 'pending')
  @ValueMapping(source: '99', target: ValueMapping.throwError)
  Status? fromInt(int code);
}

// Import aliases.
@ShouldGenerate(r'''
class AliasMapperImpl extends AliasMapper {
  AliasMapperImpl();

  @override
  String? toRaw(inner.InnerEnum value) {
    return switch (value) {
      inner.InnerEnum.alpha => 'alpha',
      inner.InnerEnum.beta => throw ArgumentError(
        'Unknown value for enum InnerEnum: {$value}',
      ),
      // ignore:unreachable_switch_case
      _ => null,
    };
  }

  @override
  inner.InnerEnum? fromRaw(String raw) {
    return switch (raw) {
      'alpha' => inner.InnerEnum.alpha,
      'beta' => throw ArgumentError('Unknown value for enum InnerEnum: {$raw}'),
      // ignore:unreachable_switch_case
      _ => null,
    };
  }
}
''')
@Mapper()
abstract class AliasMapper {
  @ValueMapping(source: 'beta', target: ValueMapping.throwError)
  String? toRaw(inner.InnerEnum value);

  @ValueMapping(source: 'beta', target: ValueMapping.throwError)
  inner.InnerEnum? fromRaw(String raw);
}

class Order {
  final Status state;

  const Order({required this.state});
}

class OrderDto {
  final String? status;

  const OrderDto({required this.status});
}

// @InheritConfiguration copies @Mapping, not @ValueMapping: the inheriting
// class method still converts through the declared enum method, while an enum
// method declares its own throwError.
@ShouldGenerate(r'''
class InheritedOrderMapperImpl extends InheritedOrderMapper {
  InheritedOrderMapperImpl();

  @override
  OrderDto toDto(Order order) {
    return OrderDto(status: toRaw(order.state));
  }

  @override
  OrderDto toDtoAgain(Order order) {
    return OrderDto(status: toRaw(order.state));
  }

  @override
  String? toRaw(Status status) {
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
  String? toRawAgain(Status status) {
    return switch (status) {
      Status.paid => 'paid',
      Status.pending => 'pending',
      Status.unknown => 'unknown',
      // ignore:unreachable_switch_case
      _ => null,
    };
  }
}
''')
@Mapper()
abstract class InheritedOrderMapper {
  @Mapping(source: 'state', target: 'status')
  OrderDto toDto(Order order);

  @InheritConfiguration()
  OrderDto toDtoAgain(Order order);

  @ValueMapping(source: 'unknown', target: ValueMapping.throwError)
  String? toRaw(Status status);

  @InheritConfiguration()
  String? toRawAgain(Status status);
}

// An explicit source wins over the value of the same name.
@ShouldGenerate(r'''
class ExplicitSourceWinsMapperImpl extends ExplicitSourceWinsMapper {
  ExplicitSourceWinsMapperImpl();

  @override
  Status fromRaw(String raw) {
    return switch (raw) {
      'paid' => Status.pending,
      'unknown' => Status.unknown,
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$raw}'),
    };
  }
}
''')
@Mapper()
abstract class ExplicitSourceWinsMapper {
  @ValueMapping(source: 'paid', target: 'pending')
  Status fromRaw(String raw);
}

// The sentinels are not matched as raw strings, and do not disable the name
// matching of their target.
@ShouldGenerate(r'''
class NullSourceStringToEnumMapperImpl extends NullSourceStringToEnumMapper {
  NullSourceStringToEnumMapperImpl();

  @override
  Status fromRaw([String? raw]) {
    return switch (raw) {
      null => Status.unknown,
      'paid' => Status.paid,
      'pending' => Status.pending,
      'unknown' => Status.unknown,
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$raw}'),
    };
  }
}
''')
@Mapper()
abstract class NullSourceStringToEnumMapper {
  @ValueMapping(source: ValueMapping.nullValue, target: 'unknown')
  Status fromRaw(String? raw);
}

// A numeric-looking String is matched and returned as a String.
@ShouldGenerate(r'''
class NumericStringMapperImpl extends NumericStringMapper {
  NumericStringMapperImpl();

  @override
  Status? fromRaw(String raw) {
    return switch (raw) {
      '2' => Status.paid,
      'pending' => Status.pending,
      'unknown' => Status.unknown,
      '1' => throw ArgumentError('Unknown value for enum Status: {$raw}'),
      // ignore:unreachable_switch_case
      _ => null,
    };
  }

  @override
  String toRaw(Status status) {
    return switch (status) {
      Status.paid => '2',
      Status.pending => 'pending',
      Status.unknown => throw ArgumentError(
        'Unknown value for enum Status: {$status}',
      ),
      // ignore:unreachable_switch_case
      _ => throw ArgumentError('Unknown value for enum Status: {$status}'),
    };
  }
}
''')
@Mapper()
abstract class NumericStringMapper {
  @ValueMapping(source: '2', target: 'paid')
  @ValueMapping(source: '1', target: ValueMapping.throwError)
  Status? fromRaw(String raw);

  @ValueMapping(source: 'paid', target: '2')
  @ValueMapping(source: 'unknown', target: ValueMapping.throwError)
  String toRaw(Status status);
}

enum AliasedStatus {
  paid,
  unknown;

  static const fallback = AliasedStatus.unknown;
}

// A static alias is not a value to map.
@ShouldGenerate(r'''
class StaticAliasMapperImpl extends StaticAliasMapper {
  StaticAliasMapperImpl();

  @override
  int toCode(AliasedStatus status) {
    return switch (status) {
      AliasedStatus.paid => int.parse('1'),
      AliasedStatus.unknown => throw ArgumentError(
        'Unknown value for enum AliasedStatus: {$status}',
      ),
      // ignore:unreachable_switch_case
      _ => throw ArgumentError(
        'Unknown value for enum AliasedStatus: {$status}',
      ),
    };
  }
}
''')
@Mapper()
abstract class StaticAliasMapper {
  @ValueMapping(source: 'paid', target: '1')
  @ValueMapping(source: 'unknown', target: ValueMapping.throwError)
  int toCode(AliasedStatus status);
}
