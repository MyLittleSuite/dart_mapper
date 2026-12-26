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

// Golden test source for the types named by the generated code which are not
// visible from the file of the mapper (#31).

import 'package:dart_mapper/dart_mapper.dart';
import 'package:source_gen_test/annotations.dart';

import 'missing_import_models.dart';

@ShouldThrow(
  "The code generated for 'MiNestedMapper' uses types that are not visible from the "
  "file of the mapper 'missing_import_test_src.dart': 'MiInA', 'MiInB'.\n"
  "Fix: Add to 'missing_import_test_src.dart' (and do not hide the types):\n"
  "import 'missing_import_inner.dart';",
)
@Mapper()
abstract class MiNestedMapper {
  MiOutB to(MiOutA a);
}

@ShouldThrow(
  "The code generated for 'MiItemsMapper' uses types that are not visible from the "
  "file of the mapper 'missing_import_test_src.dart': 'MiInA', 'MiInB'.\n"
  "Fix: Add to 'missing_import_test_src.dart' (and do not hide the types):\n"
  "import 'missing_import_inner.dart';",
)
@Mapper()
abstract class MiItemsMapper {
  MiListB to(MiListA a);
}

// The enum is only named by the body of the method.
@ShouldThrow(
  "The code generated for 'MiEnumFromMapMapper' uses types that are not visible from the "
  "file of the mapper 'missing_import_test_src.dart': 'MiRole'.\n"
  "Fix: Add to 'missing_import_test_src.dart' (and do not hide the types):\n"
  "import 'missing_import_inner.dart';",
)
@Mapper()
abstract class MiEnumFromMapMapper {
  MiAccount fromMap(Map<String, dynamic> map);
}

// Nothing to import: the types of the nested objects are not named.
@ShouldGenerate(
  r'''
class MiUnnamedMapperImpl extends MiUnnamedMapper {
  MiUnnamedMapperImpl({required this.miInnerMapper});

  final MiInnerMapper miInnerMapper;

  @override
  MiOutB to(MiOutA a) {
    return MiOutB(miInnerMapper.convert(a.i));
  }
}
''',
)
@Mapper(uses: {MiInnerMapper})
abstract class MiUnnamedMapper {
  MiOutB to(MiOutA a);
}

// The names of the methods and of the parameters are not types.
@ShouldGenerate(
  r'''
class MiSameNamesMapperImpl extends MiSameNamesMapper {
  MiSameNamesMapperImpl({required this.miInnerMapper});

  final MiInnerMapper miInnerMapper;

  @override
  MiOutB MiInA(MiOutA MiInB) {
    return MiOutB(miInnerMapper.convert(MiInB.i));
  }
}
''',
)
@Mapper(uses: {MiInnerMapper})
abstract class MiSameNamesMapper {
  // ignore: non_constant_identifier_names
  MiOutB MiInA(MiOutA MiInB);
}

// The builder is named by the generated code only, not by the models.
@ShouldThrow(
  "The code generated for 'MiBuilderMapper' uses types that are not visible "
  "from the file of the mapper 'missing_import_test_src.dart': 'ListBuilder'.\n"
  "Fix: Add to 'missing_import_test_src.dart' (and do not hide the types):\n"
  "the import of the library of 'package:built_collection' "
  "exporting 'ListBuilder'",
)
@Mapper()
abstract class MiBuilderMapper {
  MiBuiltNumbers to(MiNumbers numbers);
}

// A parameter hides a type in its own method only.
@ShouldThrow(
  "The code generated for 'MiParameterScopeMapper' uses types that are not "
  "visible from the file of the mapper 'missing_import_test_src.dart': "
  "'MiRole'.\n"
  "Fix: Add to 'missing_import_test_src.dart' (and do not hide the types):\n"
  "import 'missing_import_inner.dart';",
)
@Mapper(uses: {MiInnerMapper})
abstract class MiParameterScopeMapper {
  // ignore: non_constant_identifier_names
  MiOutB to(MiOutA MiRole);

  MiAccount fromMap(Map<String, dynamic> map);
}

// In an expression, parameters and local variables are not types.
@ShouldGenerate(
  r'''
class MiLocalNamesMapperImpl extends MiLocalNamesMapper {
  MiLocalNamesMapperImpl({required this.miInnerMapper});

  final MiInnerMapper miInnerMapper;

  @override
  MiInnerValue to(MiOutA a) {
    return MiInnerValue(
      i: miInnerMapper.convert(a.i),
      value: ((MiInA) => MiInA.v)(a.i),
      total: () {
        final MiInA = a.i;
        return MiInA.v;
      }(),
      last: [
        for (final MiInA in [a.i]) MiInA.v,
      ].last,
    );
  }
}
''',
)
@Mapper(uses: {MiInnerMapper})
abstract class MiLocalNamesMapper {
  @Mapping(target: 'value', expression: '((MiInA) => MiInA.v)(a.i)')
  @Mapping(
    target: 'total',
    expression: '() { final MiInA = a.i; return MiInA.v; }()',
  )
  @Mapping(
    target: 'last',
    expression: '[for (final MiInA in [a.i]) MiInA.v].last',
  )
  MiInnerValue to(MiOutA a);
}

// A parameter hides a type in its own closure only.
@ShouldThrow(
  "The code generated for 'MiClosureScopeMapper' uses types that are not "
  "visible from the file of the mapper 'missing_import_test_src.dart': "
  "'MiInA'.\n"
  "Fix: Add to 'missing_import_test_src.dart' (and do not hide the types):\n"
  "import 'missing_import_inner.dart';",
)
@Mapper(uses: {MiInnerMapper})
abstract class MiClosureScopeMapper {
  @Mapping(target: 'value', expression: '((MiInA) => MiInA.v)(a.i)')
  @Mapping(target: 'total', expression: 'MiInA(1).v')
  @Mapping(target: 'last', expression: '0')
  MiInnerValue to(MiOutA a);
}
