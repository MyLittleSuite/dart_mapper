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

// Golden test source for the converters of the items of the collections written
// to a typed map (#152).

// ignore_for_file: depend_on_referenced_packages

import 'package:built_collection/built_collection.dart';
import 'package:dart_mapper/dart_mapper.dart';
import 'package:source_gen_test/annotations.dart';

class IcEvent {
  final List<DateTime> dates;
  const IcEvent({required this.dates});
}

class IcBuilt {
  final BuiltList<DateTime>? dates;
  const IcBuilt({this.dates});
}

class IcNested {
  final Map<String, List<DateTime>> dates;
  const IcNested({required this.dates});
}

class IcChild {
  final int id;
  const IcChild(this.id);
}

class IcParent {
  final List<IcChild> children;
  const IcParent(this.children);
}

class IcSet {
  final Set<DateTime> dates;
  const IcSet(this.dates);
}

@ShouldGenerate(
  r'''
class IcMapperImpl extends IcMapper {
  IcMapperImpl();

  @override
  Map<String, List<String>> list(IcEvent event) {
    return {'dates': event.dates.map((item) => encode(item)).toList()};
  }

  @override
  Map<String, List<String>?> built(IcBuilt event) {
    return {'dates': event.dates?.map((item) => encode(item)).toList()};
  }

  @override
  Map<String, Map<String, List<String>>> nested(IcNested event) {
    return {
      'dates': event.dates.map(
        (key, value) =>
            MapEntry(key, value.map((item1) => encode(item1)).toList()),
      ),
    };
  }

  @override
  Map<String, List<String>> classes(IcParent parent) {
    return {'children': parent.children.map((item) => child(item)).toList()};
  }

  @override
  Map<String, Set<Object>> keptSet(IcSet event) {
    return {'dates': event.dates};
  }

  @override
  Map<String, List<Object>> objects(IcEvent event) {
    return {'dates': event.dates.map((item) => encode(item)).toList()};
  }
}
''',
)
@Mapper()
abstract class IcMapper {
  Map<String, List<String>> list(IcEvent event);
  Map<String, List<String>?> built(IcBuilt event);
  Map<String, Map<String, List<String>>> nested(IcNested event);
  Map<String, List<String>> classes(IcParent parent);
  Map<String, Set<Object>> keptSet(IcSet event);
  Map<String, List<Object>> objects(IcEvent event);
  String encode(DateTime date) => date.toIso8601String();
  String child(IcChild child) => '#${child.id}';
}
