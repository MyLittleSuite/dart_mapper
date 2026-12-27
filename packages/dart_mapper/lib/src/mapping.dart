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

/// A function that converts one or more selected values into a target value.
typedef MappingCallable = Function;

/// Configures one target field or map key on a mapper method.
class Mapping {
  /// A field, parameter or path such as `'address.city'`. Separate multiple
  /// arguments to a function or mapper method with commas.
  final String? source;

  /// The destination field, key or nested path.
  final String target;

  /// Skips this target, for example to keep an optional constructor default.
  final bool ignore;

  /// Asserts that a nullable source value is present. Can fail at runtime.
  final bool forceNonNull;

  /// A top-level function that receives the selected values in [source] order.
  /// If [source] is omitted, the function receives the matching field value.
  final MappingCallable? callable;

  /// Fallback for null or a missing key. For a String field use plain text,
  /// such as `'Guest'`. Otherwise supply Dart code of the target type,
  /// such as `'0'` or `'const [Role.guest]'`.
  final String? defaultValue;

  /// A fixed value independent of the source. Use plain text for String
  /// fields and Dart code for other types. For a new key in a dynamic map,
  /// include quotes for a string literal, as in `constant: "'profile'"`.
  final String? constant;

  /// A Dart expression that supplies the final value. Reference parameters
  /// by their declared names, as in `expression: 'line.price * line.quantity'`.
  /// Cannot be combined with [source], [defaultValue], [constant], [callable],
  /// [qualifiedBy] or `ignore: true`.
  final String? expression;

  /// A raw Dart boolean expression. When true, the field is mapped normally.
  /// When false, falls back to [defaultValue] (if set) or null (if target is nullable).
  /// On a non-nullable target, [defaultValue] must be provided — the generator throws
  /// if [conditionExpression] is used without [defaultValue] on a non-nullable target.
  /// Cannot be combined with constant or callable.
  ///
  /// String interpolation inside this expression is auto-wrapped per token.
  /// Bare `$identifier` chains are captured greedily: `$source.name.length > 5`
  /// wraps `$source.name.length` as a string, producing a string-to-int
  /// comparison. Use `${...}` to control interpolation scope precisely:
  /// `${source.name}.length > 5` wraps only `source.name`.
  final String? conditionExpression;

  /// Selects the mapper method used to convert the source (or, with a
  /// comma-separated [source], to combine the sources into the target).
  ///
  /// Either `'methodName'` or `'MapperClass.methodName'` (a mapper listed in
  /// `uses`, or the mapper itself). The signature of the method is still
  /// checked against the source and target types.
  ///
  /// Useful to pick one converter among several with the same signature.
  /// Cannot be combined with callable, expression, constant, or ignore.
  final String? qualifiedBy;

  const Mapping({
    required this.target,
    this.source,
    this.ignore = false,
    this.forceNonNull = false,
    this.callable,
    this.defaultValue,
    this.constant,
    this.expression,
    this.conditionExpression,
    this.qualifiedBy,
  });
}
