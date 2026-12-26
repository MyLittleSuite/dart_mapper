import 'package:dart_mapper/dart_mapper.dart';
import 'package:source_gen_test/annotations.dart';

class CollSource {
  final List<int> numbers;
  final Set<String> tags;

  CollSource({required this.numbers, required this.tags});
}

class CollTarget {
  final List<int> numbers;
  final Set<String> tags;

  CollTarget({required this.numbers, required this.tags});
}

@ShouldGenerate(
  r'''class CollMapperImpl extends CollMapper {
  CollMapperImpl();

  @override
  CollTarget toTarget(CollSource source) {
    return CollTarget(
      numbers: source.numbers.map((item) => item).toList(growable: true),
      tags: source.tags.map((item) => item).toSet(),
    );
  }
}''',
  contains: true,
)
@Mapper()
abstract class CollMapper {
  CollTarget toTarget(CollSource source);
}

class CollectionCoercionSource {
  final List<int> numbers;
  final Set<String> tags;

  CollectionCoercionSource({
    required this.numbers,
    required this.tags,
  });
}

class CollectionCoercionTarget {
  final Set<int> numbers;
  final List<String> tags;

  CollectionCoercionTarget({
    required this.numbers,
    required this.tags,
  });
}

@ShouldGenerate(
  r'''class CollectionCoercionMapperImpl extends CollectionCoercionMapper {
  CollectionCoercionMapperImpl();

  @override
  CollectionCoercionTarget toTarget(CollectionCoercionSource source) {
    return CollectionCoercionTarget(
      numbers: source.numbers.map((item) => item).toSet(),
      tags: source.tags.map((item) => item).toList(growable: true),
    );
  }
}''',
  contains: true,
)
@Mapper()
abstract class CollectionCoercionMapper {
  CollectionCoercionTarget toTarget(CollectionCoercionSource source);
}

class Event {
  final List<DateTime> dates;
  final Map<String, DateTime> times;
  final List<int> codes;
  Event({required this.dates, required this.times, required this.codes});
}

class EventDto {
  final List<String> dates;
  final Map<String, String> times;
  final List<int> codes;
  EventDto({required this.dates, required this.times, required this.codes});
}

@ShouldGenerate('dates: event.dates.map((item) => encode(item))',
    contains: true)
@ShouldGenerate('MapEntry(key, encode(value))', contains: true)
@ShouldGenerate('dates: dto.dates.map((item) => decode(item))', contains: true)
@ShouldGenerate('MapEntry(key, decode(value))', contains: true)
@ShouldGenerate('codes: const [7],', contains: true)
@Mapper()
abstract class EventMapper {
  @Mapping(target: 'codes', expression: 'const [7]')
  EventDto toDto(Event event);
  Event fromDto(EventDto dto);
  String encode(DateTime value) => value.toIso8601String();
  DateTime decode(String value) => DateTime.parse(value);
}

class Groups {
  final List<List<CollSource>> groups;
  final Map<String, List<int>?> scores;
  final List<List<int>> rows;
  Groups(this.groups, this.scores, this.rows);
}

class GroupsDto {
  final List<List<CollTarget>> groups;
  final Map<String, Set<int>?> scores;
  final List<List<String>> rows;
  GroupsDto({required this.groups, required this.scores, required this.rows});
}

@ShouldGenerate('_mapCollSourceToCollTarget(item)', contains: true)
@ShouldGenerate('value?.map((item) => item).toSet()', contains: true)
@ShouldGenerate('map((item) => row(item))', contains: true)
@Mapper()
abstract class GroupsMapper {
  GroupsDto convert(Groups groups);
  List<String> row(List<int> values) => ['row'];
  String encode(int value) => value.toString();
}

class Readings {
  final List<int?> values;
  final List<List<Object>> objects;
  Readings(this.values, this.objects);
}

class ReadingLabels {
  final List<String?> values;
  final List<List<String>> objects;
  ReadingLabels({required this.values, required this.objects});
}

@ShouldGenerate('map((item) => stringify(item))', contains: true)
@ShouldGenerate('item != null ? label(item) : null', contains: true)
@Mapper()
abstract class ReadingsMapper {
  ReadingLabels convert(Readings source);
  String label(int value) => '#$value';
  String stringify(Object value) => value.toString();
}

@Mapper()
abstract class TagFormatter {
  String trim(String tag) => tag.trim();
}

@ShouldGenerate(
    'tags: source.tags.map((item) => tagFormatter.trim(item)).toSet()',
    contains: true)
@ShouldGenerate('numbers: const [7],', contains: true)
@Mapper(uses: {TagFormatter})
abstract class TagMapper {
  @Mapping(target: 'numbers', expression: 'const [7]')
  CollTarget convert(CollSource source);
}

@ShouldGenerate('dates: event.dates.map((item) => encode(item))',
    contains: true)
@ShouldGenerate('MapEntry(key, encode(value))', contains: true)
@Mapper()
abstract class NullableDateMapper {
  EventDto toDto(Event event);

  String named({DateTime? value}) => '';
  String? unsafe(DateTime? value) => value?.toIso8601String();
  String encode(DateTime? value) => value?.toIso8601String() ?? '';
}

@ShouldGenerate('map((item) => exact(item))', contains: true)
@Mapper()
abstract class ExactDateMapper {
  EventDto toDto(Event event);

  String fallback(DateTime? value) => value?.toIso8601String() ?? '';
  String exact(DateTime value) => value.toIso8601String();
}
