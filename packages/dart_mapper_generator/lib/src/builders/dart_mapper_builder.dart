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

import 'package:build/build.dart';
import 'package:dart_mapper_generator/src/analyzers/binding/built_bindings_analyzer.dart';
import 'package:dart_mapper_generator/src/analyzers/binding/collection_bindings_analyzer.dart';
import 'package:dart_mapper_generator/src/analyzers/binding/enums_mapping_method_analyzer.dart';
import 'package:dart_mapper_generator/src/analyzers/binding/from_map_bindings_analyzer.dart';
import 'package:dart_mapper_generator/src/analyzers/binding/standard_mapping_method_analyzer.dart';
import 'package:dart_mapper_generator/src/analyzers/binding/to_map_bindings_analyzer.dart';
import 'package:dart_mapper_generator/src/analyzers/bindings_analyzer.dart';
import 'package:dart_mapper_generator/src/analyzers/import_aliases_analyzer.dart';
import 'package:dart_mapper_generator/src/analyzers/inherit_configuration_analyzer.dart';
import 'package:dart_mapper_generator/src/analyzers/internal_uses_analyzer.dart';
import 'package:dart_mapper_generator/src/analyzers/mapping_behavior_analyzer.dart';
import 'package:dart_mapper_generator/src/analyzers/mapping_method/extra_mapping_method_analyzer.dart';
import 'package:dart_mapper_generator/src/analyzers/subclass_mapping_analyzer.dart';
import 'package:dart_mapper_generator/src/analyzers/uses_analyzer.dart';
import 'package:dart_mapper_generator/src/dart_mapper_generator.dart';
import 'package:dart_mapper_generator/src/factories/built_expression_factory.dart';
import 'package:dart_mapper_generator/src/factories/default_expression_factory.dart';
import 'package:dart_mapper_generator/src/factories/enum_expression_factory.dart';
import 'package:dart_mapper_generator/src/factories/from_map_expression_factory.dart';
import 'package:dart_mapper_generator/src/factories/to_map_expression_factory.dart';
import 'package:dart_mapper_generator/src/models/mapping_behavior.dart';
import 'package:dart_mapper_generator/src/processors/mapper_processor.dart';
import 'package:dart_mapper_generator/src/processors/mapping_code/built_mapping_code_processor.dart';
import 'package:dart_mapper_generator/src/processors/mapping_code/collection_mapping_code_processor.dart';
import 'package:dart_mapper_generator/src/processors/mapping_code/default_mapping_code_processor.dart';
import 'package:dart_mapper_generator/src/processors/mapping_code/enum_mapping_code_processor.dart';
import 'package:dart_mapper_generator/src/processors/mapping_code/from_map_mapping_code_processor.dart';
import 'package:dart_mapper_generator/src/processors/mapping_code/to_map_mapping_code_processor.dart';
import 'package:dart_mapper_generator/src/processors/mapping_processor.dart';
import 'package:dart_mapper_generator/src/strategies/strategy_dispatcher.dart';
import 'package:source_gen/source_gen.dart';

/// Creates the [Builder] used by `build_runner` to generate dart_mapper implementations.
///
/// Returns a [SharedPartBuilder] that processes `@Mapper`-annotated abstract classes
/// and emits `.dart_mapper.g.part` files, combined into `.g.dart` by
/// `source_gen`'s combining builder.
///
/// Registered automatically via `build.yaml`:
/// ```yaml
/// targets:
///   $default:
///     builders:
///       dart_mapper_generator:dart_mapper_builder:
///         enabled: true
/// ```
///
/// Set `timestamp_doc: true` in builder options to include generation
/// timestamps in generated class doc comments.
Builder dartMapperBuilder([BuilderOptions options = BuilderOptions.empty]) {
  final timestampDoc = options.config['timestamp_doc'] as bool? ?? false;

  final expressionStrategyDispatcher = StrategyDispatcher({
    MappingBehavior.built: BuiltExpressionFactory(
      defaultFactory: DefaultExpressionFactory(),
    ),
    MappingBehavior.enums: EnumExpressionFactory(
      defaultFactory: DefaultExpressionFactory(),
    ),
    MappingBehavior.fromMap: FromMapExpressionFactory(
      defaultFactory: DefaultExpressionFactory(),
    ),
    MappingBehavior.standard: DefaultExpressionFactory(),
    MappingBehavior.toMap: ToMapExpressionFactory(),
  });

  final methodCodeDispatcher = StrategyDispatcher({
    MappingBehavior.built: BuiltMappingCodeProcessor(
      expressionStrategyDispatcher: expressionStrategyDispatcher,
    ),
    MappingBehavior.collection: CollectionMappingCodeProcessor(
      expressionStrategyDispatcher.get(MappingBehavior.standard),
    ),
    MappingBehavior.enums: EnumMappingCodeProcessor(
      expressionStrategyDispatcher: expressionStrategyDispatcher,
    ),
    MappingBehavior.fromMap: FromMapMappingCodeProcessor(
      expressionStrategyDispatcher: expressionStrategyDispatcher,
    ),
    MappingBehavior.standard: DefaultMappingCodeProcessor(
      expressionStrategyDispatcher: expressionStrategyDispatcher,
    ),
    MappingBehavior.toMap: ToMapMappingCodeProcessor(
      expressionStrategyDispatcher: expressionStrategyDispatcher,
    ),
  });

  final mappingMethodDispatcher = StrategyDispatcher({
    MappingBehavior.built: BuiltBindingsAnalyzer(
      extraMappingMethodAnalyzer: ExtraMappingMethodAnalyzer(
        mappingBehaviorAnalyzer: MappingBehaviorAnalyzer(),
      ),
    ),
    MappingBehavior.collection: const CollectionBindingsAnalyzer(),
    MappingBehavior.enums: EnumsMappingMethodAnalyzer(),
    MappingBehavior.fromMap: FromMapBindingsAnalyzer(
      extraMappingMethodAnalyzer: ExtraMappingMethodAnalyzer(
        mappingBehaviorAnalyzer: MappingBehaviorAnalyzer(),
      ),
    ),
    MappingBehavior.toMap: ToMapBindingsAnalyzer(),
    MappingBehavior.standard: StandardBindingsAnalyzer(
      extraMappingMethodAnalyzer: ExtraMappingMethodAnalyzer(
        mappingBehaviorAnalyzer: MappingBehaviorAnalyzer(),
      ),
    ),
  });

  return SharedPartBuilder(
    [
      DartMapperGenerator(
        importAliasesAnalyzer: ImportAliasesAnalyzer(),
        mapperProcessor: MapperProcessor(
          methodProcessor: MappingProcessor(
            methodCodeDispatcher: methodCodeDispatcher,
          ),
          timestampDoc: timestampDoc,
        ),
        analyzer: BindingsAnalyzer(
          mapperUsageAnalyzer: UsesAnalyzer(),
          internalMapperUsageAnalyzer: InternalUsesAnalyzer(),
          inheritConfigurationAnalyzer: InheritConfigurationAnalyzer(),
          inverseInheritConfigurationAnalyzer: InheritConfigurationAnalyzer(
            inverse: true,
          ),
          mappingBehaviorAnalyzer: MappingBehaviorAnalyzer(),
          mappingMethodDispatcher: mappingMethodDispatcher,
          subclassMappingAnalyzer: SubclassMappingAnalyzer(),
        ),
      ),
    ],
    'dart_mapper',
  );
}
