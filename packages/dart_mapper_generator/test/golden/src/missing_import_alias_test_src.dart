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

// Golden test source for types hidden by the imports of their libraries.

import 'package:dart_mapper/dart_mapper.dart';
import 'package:source_gen_test/annotations.dart';

import 'missing_import_inner.dart' as inner show MiInA;
import 'missing_import_models.dart'
    show MiBuiltNumbers, MiNumbers, MiOutA, MiOutB;

@ShouldThrow(
  "The code generated for 'MiAliasMapper' uses types that are not visible from "
  "the file of the mapper 'missing_import_alias_test_src.dart': 'MiInB'.\n"
  "Fix: Add to 'missing_import_alias_test_src.dart' (and do not hide the types):\n"
  "import 'missing_import_inner.dart' as inner;",
)
@Mapper()
abstract class MiAliasMapper {
  MiOutB to(MiOutA a);

  int read(inner.MiInA a) => a.v;
}

/// Not the builder of [MiBuiltNumbers], which the generated code does not use.
class MiBuiltNumbersBuilder {
  final int count;

  const MiBuiltNumbersBuilder(this.count);
}

@ShouldGenerate(
  r'''
class MiUnusedBuilderMapperImpl extends MiUnusedBuilderMapper {
  MiUnusedBuilderMapperImpl();

  @override
  Map<String, dynamic> numbersToMap(MiBuiltNumbers numbers) {
    return {'values': numbers.values.toList()};
  }

  @override
  Map<String, dynamic> builderToMap(MiBuiltNumbersBuilder builder) {
    return {'count': builder.count};
  }
}
''',
)
@Mapper()
abstract class MiUnusedBuilderMapper {
  Map<String, dynamic> numbersToMap(MiBuiltNumbers numbers);

  Map<String, dynamic> builderToMap(MiBuiltNumbersBuilder builder);
}

/// Not the builder of a `BuiltList`, which the generated code creates.
class ListBuilder {}

@ShouldThrow(
  "The code generated for 'MiShadowedBuilderMapper' uses types that are not "
  "visible from the file of the mapper 'missing_import_alias_test_src.dart': "
  "'ListBuilder'.\n"
  "Fix: Add to 'missing_import_alias_test_src.dart' (and do not hide the types):\n"
  "the import of the library of 'package:built_collection' "
  "exporting 'ListBuilder'",
)
@Mapper()
abstract class MiShadowedBuilderMapper {
  MiBuiltNumbers to(MiNumbers numbers);
}
