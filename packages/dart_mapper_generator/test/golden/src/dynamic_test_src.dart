import 'package:dart_mapper/dart_mapper.dart';
import 'package:source_gen_test/annotations.dart';

class SourceWithDynamic {
  final String name;
  final dynamic extra;

  SourceWithDynamic(this.name, this.extra);
}

class TargetWithDynamic {
  final String name;
  final dynamic extra;

  TargetWithDynamic(this.name, this.extra);
}

@ShouldGenerate(
  'TargetWithDynamic(source.name, source.extra)',
  contains: true,
)
@Mapper()
abstract class DynamicFieldMapper {
  TargetWithDynamic toTarget(SourceWithDynamic source);
}

class SourceWithObject {
  final Object payload;
  final Map<String, Object> metadata;
  final List<Object> items;

  SourceWithObject(this.payload, this.metadata, this.items);
}

class TargetWithObject {
  final Object payload;
  final Map<String, Object> metadata;
  final List<Object> items;

  TargetWithObject(this.payload, this.metadata, this.items);
}

@ShouldGenerate(
  'source.payload,\n'
  '      source.metadata.map((key, value) => MapEntry(key, value)),\n'
  '      source.items.map((item) => item).toList(growable: true),',
  contains: true,
)
@Mapper()
abstract class ObjectFieldMapper {
  @Mapping(source: 'metadata', target: 'metadata')
  TargetWithObject toTarget(SourceWithObject source);
}

class SourceWithObjectToConvert {
  final Object payload;

  SourceWithObjectToConvert(this.payload);
}

class TargetWithConvertedObject {
  final String payload;

  TargetWithConvertedObject(this.payload);
}

@ShouldGenerate(
  'TargetWithConvertedObject(stringify(source.payload))',
  contains: true,
)
@Mapper()
abstract class ObjectConverterMapper {
  TargetWithConvertedObject toTarget(SourceWithObjectToConvert source);

  String stringify(Object value) => value.toString();
}

@Mapper()
abstract class ObjectStringifier {
  String stringify(Object value);
}

@ShouldGenerate(
  'objectStringifier.stringify(source.payload)',
  contains: true,
)
@Mapper(uses: {ObjectStringifier})
abstract class ObjectExternalConverterMapper {
  TargetWithConvertedObject toTarget(SourceWithObjectToConvert source);
}
