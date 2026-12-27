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

import 'package:dart_mapper_generator/src/analyzers/analyzer.dart';
import 'package:dart_mapper_generator/src/analyzers/contexts/analyzer_context.dart';
import 'package:dart_mapper_generator/src/analyzers/contexts/bindings_analyzer_context.dart';
import 'package:dart_mapper_generator/src/analyzers/contexts/method_analyzer_context.dart';
import 'package:dart_mapper_generator/src/analyzers/subclass_mapping_analyzer.dart';
import 'package:dart_mapper_generator/src/extensions/dart_type.dart';
import 'package:dart_mapper_generator/src/extensions/element.dart';
import 'package:dart_mapper_generator/src/models/annotations/resolved_mapping.dart';
import 'package:dart_mapper_generator/src/models/binding.dart';
import 'package:dart_mapper_generator/src/models/bindings.dart';
import 'package:dart_mapper_generator/src/models/field/field.dart';
import 'package:dart_mapper_generator/src/models/mapper/constructor/mapper_constructor.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapper_class.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapper_instance_field.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapping/mapping_parameter.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapping/method/bases/mapping_method.dart';
import 'package:dart_mapper_generator/src/models/mapper/mapping/method/defined_mapping_method.dart';
import 'package:dart_mapper_generator/src/models/mapper_usage.dart';
import 'package:dart_mapper_generator/src/models/mapping_behavior.dart';
import 'package:dart_mapper_generator/src/strategies/strategy_dispatcher.dart';

class BindingsAnalyzer extends Analyzer<Bindings> {
  final Analyzer<Set<MapperUsage>> mapperUsageAnalyzer;
  final Analyzer<Set<MapperUsage>> internalMapperUsageAnalyzer;
  final Analyzer<Iterable<ResolvedMapping>?> inheritConfigurationAnalyzer;
  final Analyzer<Iterable<ResolvedMapping>?>
      inverseInheritConfigurationAnalyzer;
  final Analyzer<MappingBehavior> mappingBehaviorAnalyzer;
  final StrategyDispatcher<MappingBehavior, Analyzer<List<Binding>>>
      mappingMethodDispatcher;
  final SubclassMappingAnalyzer subclassMappingAnalyzer;

  const BindingsAnalyzer({
    required this.mapperUsageAnalyzer,
    required this.internalMapperUsageAnalyzer,
    required this.inheritConfigurationAnalyzer,
    required this.inverseInheritConfigurationAnalyzer,
    required this.mappingBehaviorAnalyzer,
    required this.mappingMethodDispatcher,
    required this.subclassMappingAnalyzer,
  });

  @override
  Bindings analyze(AnalyzerContext context) {
    final mapperUsages = mapperUsageAnalyzer.analyze(context);
    final internalMapperUsages = internalMapperUsageAnalyzer.analyze(context);

    // Analyze @SubclassMapping annotations before the field-binding fold.
    // SubclassMapping methods are handled by SubclassMappingCodeProcessor,
    // not by the standard field-binding pipeline.
    final subclassMethods = subclassMappingAnalyzer.analyze(context);
    final subclassBaseMethodNames = subclassMethods.map((m) => m.name).toSet();

    final mappingMethods = context.mappingMethods.fold(
      <MappingMethod>[],
      (accumulator, method) {
        // Skip methods handled by SubclassMappingCodeProcessor — no field-binding
        // analysis needed, and analyzers may throw on stub methods.
        if (method.name != null &&
            subclassBaseMethodNames.contains(method.name)) {
          return accumulator;
        }

        final inheritContext = MethodAnalyzerContext(
          mapperAnnotation: context.mapperAnnotation,
          mapperUsages: mapperUsages,
          internalMapperUsages: internalMapperUsages,
          mapperClass: context.mapperClass,
          importAliases: context.importAliases,
          method: method,
        );

        final inheritedRenamingMap =
            inheritConfigurationAnalyzer.analyze(inheritContext);
        final inheritedRenamingMapReversed =
            inverseInheritConfigurationAnalyzer.analyze(inheritContext);

        final mappingBehavior = mappingBehaviorAnalyzer.analyze(
          MethodAnalyzerContext(
            mapperAnnotation: context.mapperAnnotation,
            mapperClass: context.mapperClass,
            importAliases: context.importAliases,
            mapperUsages: mapperUsages,
            internalMapperUsages: internalMapperUsages,
            method: method,
          ),
        );

        final bindingsContext = BindingsAnalyzerContext(
          mapperAnnotation: context.mapperAnnotation,
          mapperClass: context.mapperClass,
          importAliases: context.importAliases,
          mapperUsages: mapperUsages,
          internalMapperUsages: internalMapperUsages,
          inheritedRenaming: inheritedRenamingMap,
          inheritedRenamingReversed: inheritedRenamingMapReversed,
          method: method,
        );

        final bindings = mappingMethodDispatcher
            .get(mappingBehavior)
            .analyze(bindingsContext);

        if (method.name != null) {
          accumulator.add(
            DefinedMappingMethod(
              name: method.name!,
              isOverride: true,
              returnType: method.returnType,
              optionalReturn: method.returnType.isNullable,
              // A collection parameter stays required even when nullable.
              // Its binding also carries the collision-free parameter name.
              parameters: mappingBehavior == MappingBehavior.collection
                  ? [
                      MappingParameter(
                          field: bindings.single.source, isNullable: false)
                    ]
                  : method.formalParameters
                      .where((param) => param.name != null)
                      .map(
                        (param) => MappingParameter(
                          field: Field.from(
                            name: param.name!,
                            type: param.type,
                            nullable: param.isNullable,
                          ),
                          isNullable: param.isNullable,
                        ),
                      )
                      .toList(growable: false),
              bindings: bindings,
              behavior: mappingBehavior,
              anyRemainingTarget: bindingsContext.anyRemainingTarget,
              anyUnmappedTarget: bindingsContext.anyUnmappedTarget,
              nullSourceTarget: bindingsContext.nullSourceTarget,
              valueErrorMessages: bindingsContext.valueErrorMessages,
            ),
          );
        }

        return accumulator;
      },
    );

    // Append SubclassMappingMethod instances after the field-binding fold.
    final allMethods = [...mappingMethods, ...subclassMethods];

    return Bindings(
      mapperClass: MapperClass(
        name: context.mapperClass.name!, //TODO: null safety
        instanceFields: _createInstanceFields(context),
        constructors: _createMapperConstructors(context),
        mappingMethods: allMethods,
      ),
    );
  }

  List<MapperInstanceField> _createInstanceFields(AnalyzerContext context) =>
      context.mapperAnnotation.uses
          ?.map((field) => MapperInstanceField.fromUse(field))
          .toList(growable: false) ??
      [];

  List<MapperConstructor> _createMapperConstructors(AnalyzerContext context) {
    final parentConstructors = context.mapperClass.constructors
        .where((constructor) => constructor.name != null)
        .map((constructor) => MapperConstructor.fromConstructor(constructor))
        .toList(growable: false);

    final uses = context.mapperAnnotation.uses;
    if (uses != null && uses.isNotEmpty && context.mapperClass.name != null) {
      return [
        MapperConstructor.fromUses(
          context.mapperClass.name!,
          uses,
          isConst: parentConstructors.any((constructor) => constructor.isConst),
        ),
      ];
    }

    return parentConstructors;
  }
}
