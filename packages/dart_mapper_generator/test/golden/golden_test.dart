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
import 'package:source_gen_test/source_gen_test.dart';

import '../helpers/generator_factory.dart';

void main() async {
  final generator = createTestGenerator();
  initializeBuildLogTracking();

  // Group: Basic mapping
  final basicReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'basic_test_src.dart',
  );
  testAnnotatedElements<Mapper>(basicReader, generator);

  // Group: Collections
  final collectionsReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'collections_test_src.dart',
  );
  testAnnotatedElements<Mapper>(collectionsReader, generator);

  // Group: Nested object mapping
  final nestedReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'nested_test_src.dart',
  );
  testAnnotatedElements<Mapper>(nestedReader, generator);

  // Group: Nullability
  final nullabilityReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'nullability_test_src.dart',
  );
  testAnnotatedElements<Mapper>(nullabilityReader, generator);

  // Group: Force non-null
  final forceNonNullReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'force_non_null_test_src.dart',
  );
  testAnnotatedElements<Mapper>(forceNonNullReader, generator);

  // Group: Callable
  final callableReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'callable_test_src.dart',
  );
  testAnnotatedElements<Mapper>(callableReader, generator);

  // Group: Transformation (field renaming)
  final transformationReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'transformation_test_src.dart',
  );
  testAnnotatedElements<Mapper>(transformationReader, generator);

  // Group: Recursion
  final recursionReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'recursion_test_src.dart',
  );
  testAnnotatedElements<Mapper>(recursionReader, generator);

  // Group: Multiple init
  final multipleInitReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'multiple_init_test_src.dart',
  );
  testAnnotatedElements<Mapper>(multipleInitReader, generator);

  // Group: Target dot notation (nested target objects)
  final nestedTargetReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'nested_target_test_src.dart',
  );
  testAnnotatedElements<Mapper>(nestedTargetReader, generator);

  // Group: Constructor selection (issue #117)
  final constructorSelectionReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'constructor_selection_test_src.dart',
  );
  testAnnotatedElements<Mapper>(constructorSelectionReader, generator);

  // Group: Mixed
  final mixedReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'mixed_test_src.dart',
  );
  testAnnotatedElements<Mapper>(mixedReader, generator);

  // Group: Import aliases (QA-05)
  final aliasReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'alias_test_src.dart',
  );
  testAnnotatedElements<Mapper>(aliasReader, generator);

  // Group: Enum mapping
  final enumsReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'enums_test_src.dart',
  );
  testAnnotatedElements<Mapper>(enumsReader, generator);

  // Group: Freezed-like mapping
  final freezedReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'freezed_test_src.dart',
  );
  testAnnotatedElements<Mapper>(freezedReader, generator);

  // Group: BuiltValue-like mapping
  final builtValueReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'built_value_test_src.dart',
  );
  testAnnotatedElements<Mapper>(builtValueReader, generator);

  // Group: Enum error (ENUM-03)
  final enumErrorReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'enum_error_test_src.dart',
  );
  testAnnotatedElements<Mapper>(enumErrorReader, generator);

  // Group: Enum defaults (ENUM-01, ENUM-02)
  final enumDefaultsReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'enum_defaults_test_src.dart',
  );
  testAnnotatedElements<Mapper>(enumDefaultsReader, generator);

  // Group: Map field mapping (COLL-01)
  final mapReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'map_test_src.dart',
  );
  testAnnotatedElements<Mapper>(mapReader, generator);

  // Group: Dynamic field mapping (COLL-03)
  final dynamicReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'dynamic_test_src.dart',
  );
  testAnnotatedElements<Mapper>(dynamicReader, generator);

  // Group: Generic type resolution (COLL-04)
  final genericsReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'generics_test_src.dart',
  );
  testAnnotatedElements<Mapper>(genericsReader, generator);

  // Group: Multi-source mapping (SRC-01, SRC-02)
  final multiSourceReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'multi_source_test_src.dart',
  );
  testAnnotatedElements<Mapper>(multiSourceReader, generator);

  // Group: Dot notation (SRC-03, SRC-04)
  final dotNotationReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'dot_notation_test_src.dart',
  );
  testAnnotatedElements<Mapper>(dotNotationReader, generator);

  // Group: Default/constant values (DEF-01, DEF-02)
  final defaultsReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'defaults_test_src.dart',
  );
  testAnnotatedElements<Mapper>(defaultsReader, generator);

  // Group: Multi-source error (D-02)
  final multiSourceErrorReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'multi_source_error_test_src.dart',
  );
  testAnnotatedElements<Mapper>(multiSourceErrorReader, generator);

  // Group: Defaults error (D-13)
  final defaultsErrorReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'defaults_error_test_src.dart',
  );
  testAnnotatedElements<Mapper>(defaultsErrorReader, generator);

  // Group: Multi-arg callable binding (Phase 3.6)
  final multiArgCallableReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'multi_arg_callable_test_src.dart',
  );
  testAnnotatedElements<Mapper>(multiArgCallableReader, generator);

  // Group: Expression mapping (EXPR-01, EXPR-02)
  final expressionReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'expression_test_src.dart',
  );
  testAnnotatedElements<Mapper>(expressionReader, generator);

  // Group: Expression mapping errors (D-04 mutual exclusion)
  final expressionErrorReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'expression_error_test_src.dart',
  );
  testAnnotatedElements<Mapper>(expressionErrorReader, generator);

  // Group: Condition expression (EXPR-03, EXPR-04)
  final conditionExpressionReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'condition_expression_test_src.dart',
  );
  testAnnotatedElements<Mapper>(conditionExpressionReader, generator);

  // Group: Condition expression errors (D-07)
  final conditionExpressionErrorReader =
      await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'condition_expression_error_test_src.dart',
  );
  testAnnotatedElements<Mapper>(conditionExpressionErrorReader, generator);

  // Group: String→Enum auto-population (COLL-05)
  final stringToEnumReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'string_to_enum_test_src.dart',
  );
  testAnnotatedElements<Mapper>(stringToEnumReader, generator);

  // Group: Subclass mapping — ADV-01, ADV-02
  final subclassMappingReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'subclass_mapping_test_src.dart',
  );
  testAnnotatedElements<Mapper>(subclassMappingReader, generator);

  // Group: Subclass mapping errors — D-06
  final subclassMappingErrorReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'subclass_mapping_error_test_src.dart',
  );
  testAnnotatedElements<Mapper>(subclassMappingErrorReader, generator);

  // Group: Discriminator-based subclass mapping (Map <-> class hierarchy)
  final discriminatorReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'discriminator_test_src.dart',
  );
  testAnnotatedElements<Mapper>(discriminatorReader, generator);

  // Group: Discriminator-based subclass mapping errors
  final discriminatorErrorReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'discriminator_error_test_src.dart',
  );
  testAnnotatedElements<Mapper>(discriminatorErrorReader, generator);

  // Group: InheritConfiguration / InheritInverseConfiguration
  final inheritConfigReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'inherit_config_test_src.dart',
  );
  testAnnotatedElements<Mapper>(inheritConfigReader, generator);

  // Group: External mapper injection (@Mapper(uses: {...}))
  final usesReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'uses_test_src.dart',
  );
  testAnnotatedElements<Mapper>(usesReader, generator);

  // Group: Custom implementation name (@Mapper(implementationName: '...'))
  final implementationNameReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'implementation_name_test_src.dart',
  );
  testAnnotatedElements<Mapper>(implementationNameReader, generator);

  // Group: @InheritConfiguration inheriting ignore flag
  final inheritIgnoreReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'inherit_configuration_ignore_test_src.dart',
  );
  testAnnotatedElements<Mapper>(inheritIgnoreReader, generator);

  // Group: Auto-generated enum helper switch cases (enum-in-class mapping)
  final enumAutoMappingReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'enum_auto_mapping_test_src.dart',
  );
  testAnnotatedElements<Mapper>(enumAutoMappingReader, generator);

  // Group: nullValue as source in enum mapping
  final nullValueSourceReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'null_value_source_test_src.dart',
  );
  testAnnotatedElements<Mapper>(nullValueSourceReader, generator);

  // Group: Timestamp doc comment enabled by builder config
  final timestampDocReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'timestamp_doc_test_src.dart',
  );
  testAnnotatedElements<Mapper>(
    timestampDocReader,
    createTestGenerator(timestampDoc: true),
  );

  // Group: nullValue as target in enum-to-raw mapping (VALUE-MAPPING-NULL-SENTINEL)
  final enumNullTargetReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'enum_null_target_test_src.dart',
  );
  testAnnotatedElements<Mapper>(enumNullTargetReader, generator);

  // Group: Sentinel handling in String→Enum and $ escaping (SENTINEL-01..04)
  final stringToEnumSentinelReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'string_to_enum_sentinel_test_src.dart',
  );
  testAnnotatedElements<Mapper>(stringToEnumSentinelReader, generator);

  // Group: Map -> class mapping (MappingBehavior.fromMap)
  final fromMapReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'from_map_test_src.dart',
  );
  testAnnotatedElements<Mapper>(fromMapReader, generator);

  // Group: Map -> class mapping errors
  final fromMapErrorReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'from_map_error_test_src.dart',
  );
  testAnnotatedElements<Mapper>(fromMapErrorReader, generator);
  // Group: class -> Map mapping (MappingBehavior.toMap)
  final toMapReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'to_map_test_src.dart',
  );
  testAnnotatedElements<Mapper>(toMapReader, generator);

  // Group: class -> Map mapping of built_value sources
  final toMapBuiltReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'to_map_built_value_test_src.dart',
  );
  testAnnotatedElements<Mapper>(toMapBuiltReader, generator);

  // Group: class -> Map mapping errors
  final toMapErrorReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'to_map_error_test_src.dart',
  );
  testAnnotatedElements<Mapper>(toMapErrorReader, generator);

  // Group: class <-> Map mapping combined (cross-direction inheritance)
  final mapRoundTripReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'map_round_trip_test_src.dart',
  );
  testAnnotatedElements<Mapper>(mapRoundTripReader, generator);

  // Group: additional class <-> Map coverage
  final mapCoverageReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'map_coverage_test_src.dart',
  );
  testAnnotatedElements<Mapper>(mapCoverageReader, generator);

  // Group: fixes of the class <-> Map review
  final mapReviewFixesReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'map_review_fixes_test_src.dart',
  );
  testAnnotatedElements<Mapper>(mapReviewFixesReader, generator);

  // Group: Map -> Map detection errors of the class <-> Map review
  final mapReviewFixesErrorReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'map_review_fixes_error_test_src.dart',
  );
  testAnnotatedElements<Mapper>(mapReviewFixesErrorReader, generator);

  // Group: CodeRabbit review findings of the Map -> class side
  final fromMapCodeRabbitReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'from_map_coderabbit_test_src.dart',
  );
  testAnnotatedElements<Mapper>(fromMapCodeRabbitReader, generator);

  final fromMapCodeRabbitErrorReader =
      await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'from_map_coderabbit_error_test_src.dart',
  );
  testAnnotatedElements<Mapper>(fromMapCodeRabbitErrorReader, generator);
  // Group: findings of the CodeRabbit review of the class -> Map mapping
  final toMapCodeRabbitReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'to_map_coderabbit_test_src.dart',
  );
  testAnnotatedElements<Mapper>(toMapCodeRabbitReader, generator);

  // Group: findings of the CodeRabbit review reported as errors
  final toMapCodeRabbitErrorReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'to_map_coderabbit_error_test_src.dart',
  );
  testAnnotatedElements<Mapper>(toMapCodeRabbitErrorReader, generator);

  // Group: validation of qualifiedBy and of comma-separated method sources
  final qualifiedByValidationReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'qualified_by_validation_test_src.dart',
  );
  testAnnotatedElements<Mapper>(qualifiedByValidationReader, generator);

  // Group: comma-separated sources resolved through mapper methods
  final multiSourceMethodReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'multi_source_method_test_src.dart',
  );
  testAnnotatedElements<Mapper>(multiSourceMethodReader, generator);

  // Group: comma-separated sources and qualifiedBy on built_value targets
  final builtMultiSourceReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'built_multi_source_test_src.dart',
  );
  testAnnotatedElements<Mapper>(builtMultiSourceReader, generator);

  // Group: comma-separated sources resolved by a mapper method and qualifiedBy
  // in Map -> class and class -> Map mappings
  final mapMultiSourceMethodReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'map_multi_source_method_test_src.dart',
  );
  testAnnotatedElements<Mapper>(mapMultiSourceMethodReader, generator);

  // Group: method parameters used as sources
  final parameterSourceReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'parameter_source_test_src.dart',
  );
  testAnnotatedElements<Mapper>(parameterSourceReader, generator);

  // Group: qualifiedBy
  final qualifiedByReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'qualified_by_test_src.dart',
  );
  testAnnotatedElements<Mapper>(qualifiedByReader, generator);

  // Group: mapper methods with @SubclassMapping dispatch methods
  final discriminatorMapperMethodsReader =
      await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'discriminator_mapper_methods_test_src.dart',
  );
  testAnnotatedElements<Mapper>(discriminatorMapperMethodsReader, generator);

  // Group: ValueMapping.throwError, every direction and nullability
  final throwErrorMatrixReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'throw_error_matrix_test_src.dart',
  );
  testAnnotatedElements<Mapper>(throwErrorMatrixReader, generator);

  // Group: ValueMapping.throwError, errorMessage and special cases
  final throwErrorReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'throw_error_test_src.dart',
  );
  testAnnotatedElements<Mapper>(throwErrorReader, generator);

  // Group: @ValueMapping validation errors, every direction
  final enumValidationErrorReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'enum_validation_error_test_src.dart',
  );
  testAnnotatedElements<Mapper>(enumValidationErrorReader, generator);

  // Group: collections of fast_immutable_collections imported with a prefix
  final ficAliasReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'fast_immutable_collections_alias_test_src.dart',
  );
  testAnnotatedElements<Mapper>(ficAliasReader, generator);

  // Group: conditional defaults of built collections (#149)
  final builtConditionDefaultReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'built_condition_default_test_src.dart',
  );
  testAnnotatedElements<Mapper>(builtConditionDefaultReader, generator);

  // Keep the fixture importing both built_collection and FIC last so older
  // analyzer versions can resolve both libraries during lazy evaluation.
  // Group: collections of fast_immutable_collections (#93)
  final ficReader = await initializeLibraryReaderForDirectory(
    'test/golden/src',
    'fast_immutable_collections_test_src.dart',
  );
  testAnnotatedElements<Mapper>(ficReader, generator);
}
