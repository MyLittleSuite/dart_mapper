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

// Golden test source for the collections of fast_immutable_collections
// (IList, ISet, IMap, IMapOfSets, ListSet, ListMap) held by plain,
// freezed-like and built_value classes.
//
// The built_value classes are not generated here: the generator only needs
// their `Built<T, TBuilder>` shape.

// ignore_for_file: depend_on_referenced_packages

import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:dart_mapper/dart_mapper.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:source_gen_test/annotations.dart';

// --- Plain classes holding dart:core collections ---

class FicTrackDto {
  final String id;

  const FicTrackDto({required this.id});
}

class FicPlaylistDto {
  final List<FicTrackDto> tracks;
  final Set<String> tags;
  final Map<String, int> plays;
  final Map<String, FicTrackDto> featured;
  final List<String>? notes;

  const FicPlaylistDto({
    required this.tracks,
    required this.tags,
    required this.plays,
    required this.featured,
    this.notes,
  });
}

// --- Plain classes holding immutable collections ---

class FicTrack {
  final String id;

  const FicTrack({required this.id});
}

class FicPlaylist {
  final IList<FicTrack> tracks;
  final ISet<String> tags;
  final IMap<String, int> plays;
  final IMap<String, FicTrack> featured;
  final IList<String>? notes;

  const FicPlaylist({
    required this.tracks,
    required this.tags,
    required this.plays,
    required this.featured,
    this.notes,
  });
}

// --- Freezed-like classes holding immutable collections ---

class FicFreezedLikeTrack {
  final String id;

  const FicFreezedLikeTrack({required this.id});
}

class FicFreezedLikePlaylist {
  final IList<FicFreezedLikeTrack> tracks;
  final ISet<String> tags;
  final IMap<String, int> plays;
  final IMap<String, FicFreezedLikeTrack> featured;
  final IList<String>? notes;

  const FicFreezedLikePlaylist({
    required this.tracks,
    required this.tags,
    required this.plays,
    required this.featured,
    this.notes,
  });
}

// --- built_value classes ---

abstract class FicBuiltTrack
    implements Built<FicBuiltTrack, FicBuiltTrackBuilder> {
  String get id;

  factory FicBuiltTrack([void Function(FicBuiltTrackBuilder)? updates]) =>
      throw UnimplementedError();
}

abstract class FicBuiltTrackBuilder
    implements Builder<FicBuiltTrack, FicBuiltTrackBuilder> {
  String? id;

  factory FicBuiltTrackBuilder() => throw UnimplementedError();
}

/// Holds the collections of built_collection.
abstract class FicBuiltPlaylist
    implements Built<FicBuiltPlaylist, FicBuiltPlaylistBuilder> {
  BuiltList<FicBuiltTrack> get tracks;

  BuiltSet<String> get tags;

  BuiltMap<String, int> get plays;

  BuiltMap<String, FicBuiltTrack> get featured;

  BuiltList<String>? get notes;

  factory FicBuiltPlaylist([void Function(FicBuiltPlaylistBuilder)? updates]) =>
      throw UnimplementedError();
}

abstract class FicBuiltPlaylistBuilder
    implements Builder<FicBuiltPlaylist, FicBuiltPlaylistBuilder> {
  ListBuilder<FicBuiltTrack>? tracks;
  SetBuilder<String>? tags;
  MapBuilder<String, int>? plays;
  MapBuilder<String, FicBuiltTrack>? featured;
  ListBuilder<String>? notes;

  factory FicBuiltPlaylistBuilder() => throw UnimplementedError();
}

/// Holds the collections of fast_immutable_collections.
abstract class FicBuiltImmutablePlaylist
    implements
        Built<FicBuiltImmutablePlaylist, FicBuiltImmutablePlaylistBuilder> {
  IList<FicBuiltTrack> get tracks;

  ISet<String> get tags;

  IMap<String, int> get plays;

  IMap<String, FicBuiltTrack> get featured;

  IList<String>? get notes;

  factory FicBuiltImmutablePlaylist([
    void Function(FicBuiltImmutablePlaylistBuilder)? updates,
  ]) =>
      throw UnimplementedError();
}

abstract class FicBuiltImmutablePlaylistBuilder
    implements
        Builder<FicBuiltImmutablePlaylist, FicBuiltImmutablePlaylistBuilder> {
  IList<FicBuiltTrack>? tracks;
  ISet<String>? tags;
  IMap<String, int>? plays;
  IMap<String, FicBuiltTrack>? featured;
  IList<String>? notes;

  factory FicBuiltImmutablePlaylistBuilder() => throw UnimplementedError();
}

// --- ListSet, ListMap and IMapOfSets ---

class FicLibraryDto {
  final List<FicTrackDto> queue;
  final Map<String, int> ratings;
  final IMapOfSets<String, FicTrackDto> tracksByGenre;
  final Map<String, Set<String>> genresByArtist;
  final List<String>? history;

  const FicLibraryDto({
    required this.queue,
    required this.ratings,
    required this.tracksByGenre,
    required this.genresByArtist,
    this.history,
  });
}

class FicLibrary {
  final ListSet<FicTrack> queue;
  final ListMap<String, int> ratings;
  final IMapOfSets<String, FicTrack> tracksByGenre;
  final IMapOfSets<String, String> genresByArtist;
  final ListSet<String>? history;

  const FicLibrary({
    required this.queue,
    required this.ratings,
    required this.tracksByGenre,
    required this.genresByArtist,
    this.history,
  });
}

// --- Mappers ---

@ShouldGenerate(
  r'''class FicPlainMapperImpl extends FicPlainMapper {
  FicPlainMapperImpl();

  @override
  FicPlaylist toPlaylist(FicPlaylistDto dto) {
    return FicPlaylist(
      tracks: dto.tracks
          .map((item) => _mapFicTrackDtoToFicTrack(item))
          .toIList(),
      tags: dto.tags.toISet(),
      plays: dto.plays.toIMap(),
      featured: dto.featured
          .map((key, value) => MapEntry(key, _mapFicTrackDtoToFicTrack(value)))
          .toIMap(),
      notes: dto.notes?.toIList(),
    );
  }

  @override
  FicPlaylistDto toDto(FicPlaylist playlist) {
    return FicPlaylistDto(
      tracks: playlist.tracks
          .map((item) => _mapFicTrackToFicTrackDto(item))
          .toList(growable: true),
      tags: playlist.tags.map((item) => item).toSet(),
      plays: playlist.plays.unlock,
      featured: playlist.featured
          .map((key, value) => MapEntry(key, _mapFicTrackToFicTrackDto(value)))
          .unlock,
      notes: playlist.notes?.map((item) => item).toList(growable: true),
    );
  }

  FicTrack _mapFicTrackDtoToFicTrack(FicTrackDto ficTrackDto) {
    return FicTrack(id: ficTrackDto.id);
  }

  FicTrackDto _mapFicTrackToFicTrackDto(FicTrack ficTrack) {
    return FicTrackDto(id: ficTrack.id);
  }
}''',
  contains: true,
)
@Mapper()
abstract class FicPlainMapper {
  FicPlaylist toPlaylist(FicPlaylistDto dto);

  FicPlaylistDto toDto(FicPlaylist playlist);
}

@ShouldGenerate(
  r'''class FicFreezedLikeMapperImpl extends FicFreezedLikeMapper {
  FicFreezedLikeMapperImpl();

  @override
  FicFreezedLikePlaylist fromPlaylist(FicPlaylist playlist) {
    return FicFreezedLikePlaylist(
      tracks: playlist.tracks
          .map((item) => _mapFicTrackToFicFreezedLikeTrack(item))
          .toIList(),
      tags: playlist.tags,
      plays: playlist.plays,
      featured: playlist.featured.map(
        (key, value) => MapEntry(key, _mapFicTrackToFicFreezedLikeTrack(value)),
      ),
      notes: playlist.notes,
    );
  }

  @override
  FicFreezedLikePlaylist fromDto(FicPlaylistDto dto) {
    return FicFreezedLikePlaylist(
      tracks: dto.tracks
          .map((item) => _mapFicTrackDtoToFicFreezedLikeTrack(item))
          .toIList(),
      tags: dto.tags.toISet(),
      plays: dto.plays.toIMap(),
      featured: dto.featured
          .map(
            (key, value) =>
                MapEntry(key, _mapFicTrackDtoToFicFreezedLikeTrack(value)),
          )
          .toIMap(),
      notes: dto.notes?.toIList(),
    );
  }

  FicFreezedLikeTrack _mapFicTrackToFicFreezedLikeTrack(FicTrack ficTrack) {
    return FicFreezedLikeTrack(id: ficTrack.id);
  }

  FicFreezedLikeTrack _mapFicTrackDtoToFicFreezedLikeTrack(
    FicTrackDto ficTrackDto,
  ) {
    return FicFreezedLikeTrack(id: ficTrackDto.id);
  }
}''',
  contains: true,
)
@Mapper()
abstract class FicFreezedLikeMapper {
  FicFreezedLikePlaylist fromPlaylist(FicPlaylist playlist);

  FicFreezedLikePlaylist fromDto(FicPlaylistDto dto);
}

@ShouldGenerate(
  r'''class FicBuiltMapperImpl extends FicBuiltMapper {
  FicBuiltMapperImpl();

  @override
  FicBuiltPlaylist toBuilt(FicPlaylist playlist) {
    return FicBuiltPlaylist(
      (b) => b
        ..tracks = ListBuilder(
          playlist.tracks
              .map((item) => _mapFicTrackToFicBuiltTrack(item).build())
              .toList(growable: true),
        )
        ..tags = SetBuilder(playlist.tags.map((item) => item).toSet())
        ..plays = MapBuilder(playlist.plays.unlockView)
        ..featured = MapBuilder(
          playlist.featured
              .map(
                (key, value) =>
                    MapEntry(key, _mapFicTrackToFicBuiltTrack(value).build()),
              )
              .unlockView,
        )
        ..notes = playlist.notes != null
            ? ListBuilder(
                playlist.notes?.map((item) => item).toList(growable: true) ??
                    [],
              )
            : null,
    );
  }

  @override
  FicPlaylist fromBuilt(FicBuiltPlaylist playlist) {
    return FicPlaylist(
      tracks: playlist.tracks
          .map((item) => _mapFicBuiltTrackToFicTrack(item))
          .toIList(),
      tags: playlist.tags.toISet(),
      plays: playlist.plays.asMap().toIMap(),
      featured: playlist.featured
          .map(
            (key, value) => MapEntry(key, _mapFicBuiltTrackToFicTrack(value)),
          )
          .asMap()
          .toIMap(),
      notes: playlist.notes?.toIList(),
    );
  }

  @override
  FicBuiltImmutablePlaylist toBuiltImmutable(FicPlaylistDto dto) {
    return FicBuiltImmutablePlaylist(
      (b) => b
        ..tracks = dto.tracks
            .map((item) => _mapFicTrackDtoToFicBuiltTrack(item).build())
            .toIList()
        ..tags = dto.tags.toISet()
        ..plays = dto.plays.toIMap()
        ..featured = dto.featured
            .map(
              (key, value) =>
                  MapEntry(key, _mapFicTrackDtoToFicBuiltTrack(value).build()),
            )
            .toIMap()
        ..notes = dto.notes?.toIList(),
    );
  }

  @override
  FicPlaylistDto fromBuiltImmutable(FicBuiltImmutablePlaylist playlist) {
    return FicPlaylistDto(
      tracks: playlist.tracks
          .map((item) => _mapFicBuiltTrackToFicTrackDto(item))
          .toList(growable: true),
      tags: playlist.tags.map((item) => item).toSet(),
      plays: playlist.plays.unlock,
      featured: playlist.featured
          .map(
            (key, value) =>
                MapEntry(key, _mapFicBuiltTrackToFicTrackDto(value)),
          )
          .unlock,
      notes: playlist.notes?.map((item) => item).toList(growable: true),
    );
  }

  FicBuiltTrackBuilder _mapFicTrackToFicBuiltTrack(FicTrack ficTrack) {
    return FicBuiltTrackBuilder()
      ..replace(FicBuiltTrack((b) => b..id = ficTrack.id));
  }

  FicTrack _mapFicBuiltTrackToFicTrack(FicBuiltTrack ficBuiltTrack) {
    return FicTrack(id: ficBuiltTrack.id);
  }

  FicBuiltTrackBuilder _mapFicTrackDtoToFicBuiltTrack(FicTrackDto ficTrackDto) {
    return FicBuiltTrackBuilder()
      ..replace(FicBuiltTrack((b) => b..id = ficTrackDto.id));
  }

  FicTrackDto _mapFicBuiltTrackToFicTrackDto(FicBuiltTrack ficBuiltTrack) {
    return FicTrackDto(id: ficBuiltTrack.id);
  }
}''',
  contains: true,
)
@Mapper()
abstract class FicBuiltMapper {
  FicBuiltPlaylist toBuilt(FicPlaylist playlist);

  FicPlaylist fromBuilt(FicBuiltPlaylist playlist);

  FicBuiltImmutablePlaylist toBuiltImmutable(FicPlaylistDto dto);

  FicPlaylistDto fromBuiltImmutable(FicBuiltImmutablePlaylist playlist);
}

@ShouldGenerate(
  r'''class FicLibraryMapperImpl extends FicLibraryMapper {
  FicLibraryMapperImpl();

  @override
  FicLibrary toLibrary(FicLibraryDto dto) {
    return FicLibrary(
      queue: ListSet.of(
        dto.queue.map((item) => _mapFicTrackDtoToFicTrack(item)),
      ),
      ratings: ListMap.of(dto.ratings),
      tracksByGenre: dto.tracksByGenre.map(
        (key, value) => MapEntry(
          key,
          value.map((item) => _mapFicTrackDtoToFicTrack(item)).toISet(),
        ),
      ),
      genresByArtist: IMapOfSets(dto.genresByArtist),
      history: dto.history != null ? ListSet.of(dto.history!) : null,
    );
  }

  @override
  FicLibraryDto toDto(FicLibrary library) {
    return FicLibraryDto(
      queue: library.queue
          .map((item) => _mapFicTrackToFicTrackDto(item))
          .toList(growable: true),
      ratings: library.ratings.map((key, value) => MapEntry(key, value)),
      tracksByGenre: library.tracksByGenre.map(
        (key, value) => MapEntry(
          key,
          value.map((item) => _mapFicTrackToFicTrackDto(item)).toISet(),
        ),
      ),
      genresByArtist: library.genresByArtist.unlock,
      history: library.history?.map((item) => item).toList(growable: true),
    );
  }

  FicTrack _mapFicTrackDtoToFicTrack(FicTrackDto ficTrackDto) {
    return FicTrack(id: ficTrackDto.id);
  }

  FicTrackDto _mapFicTrackToFicTrackDto(FicTrack ficTrack) {
    return FicTrackDto(id: ficTrack.id);
  }
}''',
  contains: true,
)
@Mapper()
abstract class FicLibraryMapper {
  FicLibrary toLibrary(FicLibraryDto dto);

  FicLibraryDto toDto(FicLibrary library);
}

@ShouldGenerate(
  r'''class FicMapMapperImpl extends FicMapMapper {
  FicMapMapperImpl();

  @override
  Map<String, dynamic> toMap(FicPlaylist playlist) {
    return {
      'tracks': playlist.tracks.map((item) => _mapFicTrackToMap(item)).toList(),
      'tags': playlist.tags.toSet(),
      'plays': playlist.plays.unlock,
      'featured': playlist.featured.unlock.map(
        (key, value) => MapEntry(key, _mapFicTrackToMap(value)),
      ),
      'notes': playlist.notes?.toList(),
    };
  }

  @override
  FicPlaylist fromMap(Map<String, dynamic> map) {
    return FicPlaylist(
      tracks: (map['tracks'] as Iterable)
          .map<FicTrack>(
            (e) => _mapMapToFicTrack(Map<String, dynamic>.from(e as Map)),
          )
          .toIList(),
      tags: List<String>.from(map['tags'] as Iterable).toISet(),
      plays: Map<String, int>.from(map['plays'] as Map).toIMap(),
      featured: (map['featured'] as Map)
          .map<String, FicTrack>(
            (key, value) => MapEntry(
              key as String,
              _mapMapToFicTrack(Map<String, dynamic>.from(value as Map)),
            ),
          )
          .toIMap(),
      notes: map['notes'] != null
          ? List<String>.from(map['notes'] as Iterable).toIList()
          : null,
    );
  }

  Map<String, dynamic> _mapFicTrackToMap(FicTrack ficTrack) {
    return {'id': ficTrack.id};
  }

  FicTrack _mapMapToFicTrack(Map<String, dynamic> map) {
    return FicTrack(id: map['id'] as String);
  }
}''',
  contains: true,
)
@Mapper()
abstract class FicMapMapper {
  Map<String, dynamic> toMap(FicPlaylist playlist);

  FicPlaylist fromMap(Map<String, dynamic> map);
}

IList<FicTrack> _toTracks(List<FicTrackDto> tracks) =>
    tracks.map((track) => FicTrack(id: track.id)).toIList();

@ShouldGenerate(
  r'''class FicCallableMapperImpl extends FicCallableMapper {
  FicCallableMapperImpl();

  @override
  FicPlaylist toPlaylist(FicPlaylistDto dto) {
    return FicPlaylist(
      tracks: _toTracks(dto.tracks),
      tags: dto.tags.toISet(),
      plays: dto.plays.toIMap(),
      featured: dto.featured
          .map((key, value) => MapEntry(key, _mapFicTrackDtoToFicTrack(value)))
          .toIMap(),
      notes: dto.notes?.toIList(),
    );
  }

  FicTrack _mapFicTrackDtoToFicTrack(FicTrackDto ficTrackDto) {
    return FicTrack(id: ficTrackDto.id);
  }
}''',
  contains: true,
)
@Mapper()
abstract class FicCallableMapper {
  @Mapping(target: 'tracks', callable: _toTracks)
  FicPlaylist toPlaylist(FicPlaylistDto dto);
}

/// Hand-written methods converting a whole collection are called as they are.
@ShouldGenerate(
  r'''class FicWholeCollectionMapperImpl extends FicWholeCollectionMapper {
  FicWholeCollectionMapperImpl();

  @override
  FicPlaylist toPlaylist(FicPlaylistDto dto) {
    return FicPlaylist(
      tracks: toTracks(dto.tracks),
      tags: dto.tags.toISet(),
      plays: dto.plays.toIMap(),
      featured: toFeatured(dto.featured),
      notes: dto.notes?.toIList(),
    );
  }
}''',
  contains: true,
)
@Mapper()
abstract class FicWholeCollectionMapper {
  FicPlaylist toPlaylist(FicPlaylistDto dto);

  IList<FicTrack> toTracks(List<FicTrackDto> tracks) =>
      tracks.map((track) => FicTrack(id: track.id)).toIList();

  IMap<String, FicTrack> toFeatured(Map<String, FicTrackDto> featured) =>
      featured
          .map((key, value) => MapEntry(key, FicTrack(id: value.id)))
          .toIMap();
}

// --- IMapOfSets items converted across the boundary ---

class FicSetsDto {
  final IMapOfSets<String, FicTrackDto> byGenre;
  final Map<String, Set<FicTrackDto>> byArtist;
  final IMapOfSets<String, int> counts;

  const FicSetsDto({
    required this.byGenre,
    required this.byArtist,
    required this.counts,
  });
}

class FicSets {
  final Map<String, Set<FicTrack>> byGenre;
  final IMapOfSets<String, FicTrack> byArtist;
  final ListMap<String, Set<int>> counts;

  const FicSets({
    required this.byGenre,
    required this.byArtist,
    required this.counts,
  });
}

@ShouldGenerate(
  r'''class FicSetsMapperImpl extends FicSetsMapper {
  FicSetsMapperImpl();

  @override
  FicSets toSets(FicSetsDto dto) {
    return FicSets(
      byGenre: dto.byGenre.unlock.map(
        (key, value) => MapEntry(
          key,
          value.map((item) => _mapFicTrackDtoToFicTrack(item)).toSet(),
        ),
      ),
      byArtist: IMapOfSets(
        dto.byArtist.map(
          (key, value) => MapEntry(
            key,
            value.map((item) => _mapFicTrackDtoToFicTrack(item)),
          ),
        ),
      ),
      counts: ListMap.of(dto.counts.unlock),
    );
  }

  @override
  FicSetsDto toDto(FicSets sets) {
    return FicSetsDto(
      byGenre: IMapOfSets(
        sets.byGenre.map(
          (key, value) => MapEntry(
            key,
            value.map((item) => _mapFicTrackToFicTrackDto(item)),
          ),
        ),
      ),
      byArtist: sets.byArtist.unlock.map(
        (key, value) => MapEntry(
          key,
          value.map((item) => _mapFicTrackToFicTrackDto(item)).toSet(),
        ),
      ),
      counts: IMapOfSets(sets.counts),
    );
  }

  FicTrack _mapFicTrackDtoToFicTrack(FicTrackDto ficTrackDto) {
    return FicTrack(id: ficTrackDto.id);
  }

  FicTrackDto _mapFicTrackToFicTrackDto(FicTrack ficTrack) {
    return FicTrackDto(id: ficTrack.id);
  }
}''',
  contains: true,
)
@Mapper()
abstract class FicSetsMapper {
  FicSets toSets(FicSetsDto dto);

  FicSetsDto toDto(FicSets sets);
}

// --- built_collection fields of plain classes ---

class FicBuiltHolder {
  final BuiltList<int> ids;
  final BuiltSet<FicTrack> tracks;
  final BuiltMap<String, int> plays;
  final BuiltList<String>? notes;

  const FicBuiltHolder({
    required this.ids,
    required this.tracks,
    required this.plays,
    this.notes,
  });
}

class FicImmutableHolder {
  final IList<int> ids;
  final ISet<FicTrackDto> tracks;
  final IMap<String, int> plays;
  final IList<String>? notes;

  const FicImmutableHolder({
    required this.ids,
    required this.tracks,
    required this.plays,
    this.notes,
  });
}

@ShouldGenerate(
  r'''class FicBuiltHolderMapperImpl extends FicBuiltHolderMapper {
  FicBuiltHolderMapperImpl();

  @override
  FicBuiltHolder toHolder(FicImmutableHolder holder) {
    return FicBuiltHolder(
      ids: BuiltList.of(holder.ids),
      tracks: BuiltSet.of(
        holder.tracks.map((item) => _mapFicTrackDtoToFicTrack(item)),
      ),
      plays: BuiltMap.of(holder.plays.unlockView),
      notes: holder.notes != null ? BuiltList.of(holder.notes!) : null,
    );
  }

  FicTrack _mapFicTrackDtoToFicTrack(FicTrackDto ficTrackDto) {
    return FicTrack(id: ficTrackDto.id);
  }
}''',
  contains: true,
)
@Mapper()
abstract class FicBuiltHolderMapper {
  FicBuiltHolder toHolder(FicImmutableHolder holder);
}

@ShouldGenerate('notes: null,', contains: true)
@Mapper()
abstract class FicIgnoredNotesMapper {
  @Mapping(target: 'notes', source: 'ids,tracks', ignore: true)
  FicBuiltHolder toHolder(FicImmutableHolder holder);
}

// --- Defaults of an IMap read out of a Map ---

class FicDefaultsHolder {
  final IMap<String, int> plays;
  final IMap<String, FicTrack>? featured;

  const FicDefaultsHolder({required this.plays, this.featured});
}

@ShouldGenerate(
  r'''class FicDefaultsMapperImpl extends FicDefaultsMapper {
  FicDefaultsMapperImpl();

  @override
  FicDefaultsHolder fromMap(Map<String, dynamic> map) {
    return FicDefaultsHolder(
      plays: map['plays'] != null
          ? Map<String, int>.from(map['plays'] as Map).toIMap()
          : const IMap<String, int>.empty(),
      featured: map['featured'] != null
          ? (map['featured'] as Map)
                .map<String, FicTrack>(
                  (key, value) => MapEntry(
                    key as String,
                    _mapMapToFicTrack(Map<String, dynamic>.from(value as Map)),
                  ),
                )
                .toIMap()
          : const IMap<String, FicTrack>.empty(),
    );
  }

  FicTrack _mapMapToFicTrack(Map<String, dynamic> map) {
    return FicTrack(id: map['id'] as String);
  }
}''',
  contains: true,
)
@Mapper()
abstract class FicDefaultsMapper {
  @Mapping(
    target: 'plays',
    defaultValue: 'const IMap<String, int>.empty()',
  )
  @Mapping(
    target: 'featured',
    defaultValue: 'const IMap<String, FicTrack>.empty()',
  )
  FicDefaultsHolder fromMap(Map<String, dynamic> map);
}

// --- IMapOfSets with the sets of another representation ---

class FicSetsSourceDto {
  final IMapOfSets<String, int> immutable;
  final IMapOfSets<String, int> plain;
  final IMapOfSets<String, int> widened;
  final IMapOfSets<String, int> listMap;

  final IMapOfSets<String, int> lists;
  final IMapOfSets<String, int> immutableLists;
  final IMapOfSets<String, int> builtLists;

  const FicSetsSourceDto({
    required this.immutable,
    required this.plain,
    required this.widened,
    required this.listMap,
    required this.lists,
    required this.immutableLists,
    required this.builtLists,
  });
}

class FicSetsTargetDto {
  final IMap<String, Set<int>> immutable;
  final Map<String, ISet<int>> plain;
  final Map<String, Iterable<int>> widened;
  final ListMap<String, Iterable<int>> listMap;

  final Map<String, List<int>> lists;
  final IMap<String, IList<int>> immutableLists;
  final BuiltMap<String, BuiltList<int>> builtLists;

  const FicSetsTargetDto({
    required this.immutable,
    required this.plain,
    required this.widened,
    required this.listMap,
    required this.lists,
    required this.immutableLists,
    required this.builtLists,
  });
}

@ShouldGenerate(
  r'''class FicSetsRepresentationMapperImpl extends FicSetsRepresentationMapper {
  FicSetsRepresentationMapperImpl();

  @override
  FicSetsTargetDto toTarget(FicSetsSourceDto dto) {
    return FicSetsTargetDto(
      immutable: dto.immutable.asIMap().map(
        (key, value) => MapEntry(key, value.toSet()),
      ),
      plain: dto.plain.unlock.map(
        (key, value) => MapEntry(key, value.toISet()),
      ),
      widened: dto.widened.unlock,
      listMap: ListMap.of(dto.listMap.unlock),
      lists: dto.lists.unlock.map(
        (key, value) => MapEntry(key, value.toList()),
      ),
      immutableLists: dto.immutableLists.asIMap().map(
        (key, value) => MapEntry(key, value.toIList()),
      ),
      builtLists: BuiltMap.of(
        dto.builtLists.unlock.map(
          (key, value) => MapEntry(key, BuiltList.of(value)),
        ),
      ),
    );
  }

  @override
  FicSetsSourceDto toSource(FicSetsTargetDto dto) {
    return FicSetsSourceDto(
      immutable: IMapOfSets(dto.immutable.unlockView),
      plain: IMapOfSets(dto.plain),
      widened: IMapOfSets(dto.widened),
      listMap: IMapOfSets(dto.listMap),
      lists: IMapOfSets(dto.lists),
      immutableLists: IMapOfSets(dto.immutableLists.unlockView),
      builtLists: IMapOfSets(dto.builtLists.asMap()),
    );
  }
}''',
  contains: true,
)
@Mapper()
abstract class FicSetsRepresentationMapper {
  FicSetsTargetDto toTarget(FicSetsSourceDto dto);
  FicSetsSourceDto toSource(FicSetsTargetDto dto);
}

class FicNullableMaps {
  final Map<String, int>? plain;
  final BuiltMap<String, int>? built;
  final IMap<String, int>? shared;

  const FicNullableMaps(this.plain, this.built, this.shared);
}

class FicRequiredMaps {
  final IMap<String, int> plain;
  final IMap<String, int> built;
  final IMap<String, int> shared;

  const FicRequiredMaps({
    required this.plain,
    required this.built,
    required this.shared,
  });
}

@ShouldGenerate(
  r'''class FicMapFallbackMapperImpl extends FicMapFallbackMapper {
  FicMapFallbackMapperImpl();

  @override
  FicRequiredMaps convert(FicNullableMaps dto) {
    return FicRequiredMaps(
      plain: (dto.plain?.toIMap()) ?? const IMap<String, int>.empty(),
      built: (dto.built?.asMap().toIMap()) ?? const IMap<String, int>.empty(),
      shared: (dto.shared) ?? const IMap<String, int>.empty(),
    );
  }
}''',
  contains: true,
)
@Mapper()
abstract class FicMapFallbackMapper {
  @Mapping(target: 'plain', defaultValue: 'const IMap<String, int>.empty()')
  @Mapping(target: 'built', defaultValue: 'const IMap<String, int>.empty()')
  @Mapping(target: 'shared', defaultValue: 'const IMap<String, int>.empty()')
  FicRequiredMaps convert(FicNullableMaps dto);
}

enum FicKey { first }

class FicMapInput {
  final IMap<String, int>? plain;
  final Map<String, String>? converted;

  const FicMapInput(this.plain, this.converted);
}

class FicMapOutput {
  final Map<String, int> plain;
  final IMap<String, int> converted;

  const FicMapOutput({required this.plain, required this.converted});
}

class FicKeyed {
  final IMap<FicKey?, int> items;

  const FicKeyed({required this.items});
}

@ShouldGenerate(
  r'''class FicConversionMapperImpl extends FicConversionMapper {
  FicConversionMapperImpl();

  @override
  FicMapOutput convert(FicMapInput dto) {
    return FicMapOutput(
      plain: (dto.plain?.unlock) ?? const <String, int>{},
      converted:
          (dto.converted != null ? parse(dto.converted!) : null) ??
          const IMap<String, int>.empty(),
    );
  }

  @override
  FicKeyed fromMap(Map<String, dynamic> map) {
    return FicKeyed(
      items: (map['items'] as Map)
          .map<FicKey?, int>(
            (key, value) => MapEntry(
              key != null ? FicKey.values.byName(key as String) : null,
              value as int,
            ),
          )
          .toIMap(),
    );
  }

  @override
  Map<String, dynamic> toMap(FicKeyed model) {
    return {
      'items': model.items.unlock.map(
        (key, value) => MapEntry(key?.name, value),
      ),
    };
  }
}''',
  contains: true,
)
@Mapper()
abstract class FicConversionMapper {
  @Mapping(target: 'plain', defaultValue: 'const <String, int>{}')
  @Mapping(target: 'converted', defaultValue: 'const IMap<String, int>.empty()')
  FicMapOutput convert(FicMapInput dto);

  IMap<String, int>? parse(Map<String, String> values) => values.isEmpty
      ? null
      : values.map((k, v) => MapEntry(k, int.parse(v))).toIMap();

  FicKeyed fromMap(Map<String, dynamic> map);
  Map<String, dynamic> toMap(FicKeyed model);
}

// --- Defaults, forceNonNull and nullable chains of collections ---

class FicFallbackDto {
  final List<FicTrackDto>? tracks;
  final List<int>? queue;
  final IList<int>? plain;
  final List<int>? forced;
  final Map<String, int>? forcedMap;

  const FicFallbackDto(
    this.tracks,
    this.queue,
    this.plain,
    this.forced,
    this.forcedMap,
  );
}

class FicFallback {
  final IList<FicTrack> tracks;
  final ListSet<int> queue;
  final List<int> plain;
  final IList<int> forced;
  final IMap<String, int> forcedMap;

  const FicFallback({
    required this.tracks,
    required this.queue,
    required this.plain,
    required this.forced,
    required this.forcedMap,
  });
}

class FicChainDto {
  final FicFallbackDto? inner;

  const FicChainDto(this.inner);
}

class FicChain {
  final ListSet<int>? queue;
  final IList<int> forced;

  const FicChain({required this.queue, required this.forced});
}

@ShouldGenerate(
  r'''class FicFallbackMapperImpl extends FicFallbackMapper {
  FicFallbackMapperImpl();

  @override
  FicFallback convert(FicFallbackDto dto) {
    return FicFallback(
      tracks:
          (dto.tracks
              ?.map((item) => _mapFicTrackDtoToFicTrack(item))
              .toIList()) ??
          const IList.empty(),
      queue:
          (dto.queue != null ? ListSet.of(dto.queue!) : null) ??
          ListSet.empty(),
      plain:
          (dto.plain?.map((item) => item).toList(growable: true)) ?? const [],
      forced: dto.forced!.toIList(),
      forcedMap: dto.forcedMap!.toIMap(),
    );
  }

  @override
  FicChain chain(FicChainDto dto) {
    return FicChain(
      queue: dto.inner?.queue != null ? ListSet.of((dto.inner?.queue)!) : null,
      forced: (dto.inner?.forced)!.toIList(),
    );
  }

  FicTrack _mapFicTrackDtoToFicTrack(FicTrackDto ficTrackDto) {
    return FicTrack(id: ficTrackDto.id);
  }
}''',
  contains: true,
)
@Mapper()
abstract class FicFallbackMapper {
  @Mapping(target: 'tracks', defaultValue: 'const IList.empty()')
  @Mapping(target: 'queue', defaultValue: 'ListSet.empty()')
  @Mapping(target: 'plain', defaultValue: 'const []')
  @Mapping(target: 'forced', forceNonNull: true)
  @Mapping(target: 'forcedMap', forceNonNull: true)
  FicFallback convert(FicFallbackDto dto);

  @Mapping(target: 'queue', source: 'inner.queue')
  @Mapping(target: 'forced', source: 'inner.forced', forceNonNull: true)
  FicChain chain(FicChainDto dto);
}

class FicKeys {
  final IList<FicKey> items;

  const FicKeys({required this.items});
}

@ShouldGenerate(
  r'''class FicMapDefaultMapperImpl extends FicMapDefaultMapper {
  FicMapDefaultMapperImpl();

  @override
  FicKeys fromMap(Map<String, dynamic> map) {
    return FicKeys(
      items: map['items'] != null
          ? (map['items'] as Iterable)
                .map<FicKey>((e) => FicKey.values.byName(e as String))
                .toIList()
          : const IListConst([FicKey.first]),
    );
  }
}''',
  contains: true,
)
@Mapper()
abstract class FicMapDefaultMapper {
  @Mapping(target: 'items', defaultValue: 'const IListConst([FicKey.first])')
  FicKeys fromMap(Map<String, dynamic> map);
}

class FicNullableNotesDto {
  final IList<String>? notes;

  const FicNullableNotesDto(this.notes);
}

abstract class FicBuiltNotes
    implements Built<FicBuiltNotes, FicBuiltNotesBuilder> {
  BuiltList<String> get notes;

  factory FicBuiltNotes([void Function(FicBuiltNotesBuilder)? updates]) =>
      throw UnimplementedError();
}

abstract class FicBuiltNotesBuilder
    implements Builder<FicBuiltNotes, FicBuiltNotesBuilder> {
  ListBuilder<String>? notes;

  factory FicBuiltNotesBuilder() => throw UnimplementedError();
}

@ShouldGenerate(
  r'''class FicBuiltFallbackMapperImpl extends FicBuiltFallbackMapper {
  FicBuiltFallbackMapperImpl();

  @override
  FicBuiltNotes withDefault(FicNullableNotesDto dto) {
    return FicBuiltNotes(
      (b) => b
        ..notes = ListBuilder(
          (dto.notes?.map((item) => item).toList(growable: true)) ??
              BuiltList(),
        ),
    );
  }

  @override
  FicBuiltNotes forced(FicNullableNotesDto dto) {
    return FicBuiltNotes(
      (b) => b
        ..notes = ListBuilder(
          dto.notes!.map((item) => item).toList(growable: true),
        ),
    );
  }
}''',
  contains: true,
)
@Mapper()
abstract class FicBuiltFallbackMapper {
  @Mapping(target: 'notes', defaultValue: 'BuiltList()')
  FicBuiltNotes withDefault(FicNullableNotesDto dto);

  @Mapping(target: 'notes', forceNonNull: true)
  FicBuiltNotes forced(FicNullableNotesDto dto);
}

class FicNullablePlaysDto {
  final IMap<String, int>? plays;

  const FicNullablePlaysDto(this.plays);
}

abstract class FicBuiltPlays
    implements Built<FicBuiltPlays, FicBuiltPlaysBuilder> {
  BuiltMap<String, int>? get plays;

  factory FicBuiltPlays([void Function(FicBuiltPlaysBuilder)? updates]) =>
      throw UnimplementedError();
}

abstract class FicBuiltPlaysBuilder
    implements Builder<FicBuiltPlays, FicBuiltPlaysBuilder> {
  MapBuilder<String, int>? plays;

  factory FicBuiltPlaysBuilder() => throw UnimplementedError();
}

/// A literal `null` default is the same as no default.
@ShouldGenerate(
  r'''..plays = dto.plays != null ? MapBuilder(dto.plays?.unlockView) : null,''',
  contains: true,
)
@Mapper()
abstract class FicNullDefaultMapper {
  @Mapping(target: 'plays', defaultValue: 'null')
  FicBuiltPlays convert(FicNullablePlaysDto dto);
}

/// Methods converting a whole collection that can return `null`.
@ShouldGenerate(
  r'''class FicNullableConverterMapperImpl extends FicNullableConverterMapper {
  FicNullableConverterMapperImpl();

  @override
  FicBuiltNotes notes(FicNotesDto dto) {
    return FicBuiltNotes(
      (b) => b..notes = ListBuilder(toNotes(dto.notes) ?? []),
    );
  }

  @override
  FicBuiltNotes forced(FicNullableIntsDto dto) {
    return FicBuiltNotes(
      (b) => b..notes = ListBuilder(toNotes(dto.notes!) ?? []),
    );
  }

  @override
  FicBuiltPlays plays(FicNullableRawPlaysDto dto) {
    return FicBuiltPlays(
      (b) => b
        ..plays = dto.plays != null
            ? MapBuilder((dto.plays != null ? toPlays(dto.plays!) : null) ?? {})
            : null,
    );
  }
}''',
  contains: true,
)
@Mapper()
abstract class FicNullableConverterMapper {
  FicBuiltNotes notes(FicNotesDto dto);

  @Mapping(target: 'notes', forceNonNull: true)
  FicBuiltNotes forced(FicNullableIntsDto dto);

  FicBuiltPlays plays(FicNullableRawPlaysDto dto);

  BuiltList<String>? toNotes(IList<int> values) => null;

  BuiltMap<String, int>? toPlays(IMap<String, String> values) => null;
}

class FicNotesDto {
  final IList<int> notes;

  const FicNotesDto(this.notes);
}

class FicNullableIntsDto {
  final IList<int>? notes;

  const FicNullableIntsDto(this.notes);
}

class FicNullableRawPlaysDto {
  final IMap<String, String>? plays;

  const FicNullableRawPlaysDto(this.plays);
}

class FicScores {
  final IMap<String, int> scores;

  const FicScores({required this.scores});
}

/// Maps whose value type is the immutable collection itself.
@ShouldGenerate(
  r'''class FicTypedMapMapperImpl extends FicTypedMapMapper {
  FicTypedMapMapperImpl();

  @override
  Map<String, IMap<String, int>> toMap(FicScores model) {
    return {'scores': model.scores};
  }

  @override
  FicScores fromMap(Map<String, IMap<String, int>> map) {
    return FicScores(scores: map['scores'] as IMap<String, int>);
  }
}''',
  contains: true,
)
@Mapper()
abstract class FicTypedMapMapper {
  Map<String, IMap<String, int>> toMap(FicScores model);

  FicScores fromMap(Map<String, IMap<String, int>> map);
}

class FicSettings {
  final IMap<String, int> limits;
  final IList<int>? order;
  final List<IList<int>> groups;

  const FicSettings({
    required this.limits,
    required this.order,
    required this.groups,
  });
}

class FicEncodedSettings {
  final String limits;
  final FicEncoded? order;
  final List<FicEncoded> groups;

  const FicEncodedSettings({
    required this.limits,
    required this.order,
    required this.groups,
  });
}

class FicEncoded {
  final String value;

  const FicEncoded(this.value);
}

/// Hand-written methods converting whole immutable collections to and from
/// values which are not collections.
@ShouldGenerate(
  r'''class FicWholeConverterMapperImpl extends FicWholeConverterMapper {
  FicWholeConverterMapperImpl();

  @override
  FicEncodedSettings encode(FicSettings settings) {
    return FicEncodedSettings(
      limits: limitsToString(settings.limits),
      order: settings.order != null ? orderToEncoded(settings.order!) : null,
      groups: settings.groups
          .map((item) => orderToEncoded(item))
          .toList(growable: true),
    );
  }

  @override
  FicSettings decode(FicEncodedSettings settings) {
    return FicSettings(
      limits: limitsFromString(settings.limits),
      order: settings.order != null ? orderFromEncoded(settings.order!) : null,
      groups: settings.groups
          .map((item) => orderFromEncoded(item))
          .toList(growable: true),
    );
  }
}''',
  contains: true,
)
@Mapper()
abstract class FicWholeConverterMapper {
  FicEncodedSettings encode(FicSettings settings);

  FicSettings decode(FicEncodedSettings settings);

  String limitsToString(IMap<String, int> limits) => '';

  IMap<String, int> limitsFromString(String limits) => const IMapConst({});

  FicEncoded orderToEncoded(IList<int> order) => const FicEncoded('');

  IList<int> orderFromEncoded(FicEncoded order) => const IListConst([]);
}

/// In Map mappings, the local method returning an object which makes no sense
/// in a map does not hide the one returning a `String`.
@ShouldGenerate(
  r'''class FicWholeMapConverterMapperImpl extends FicWholeMapConverterMapper {
  FicWholeMapConverterMapperImpl();

  @override
  Map<String, dynamic> toMap(FicSettings settings) {
    return {
      'limits': limitsToString(settings.limits),
      'order': settings.order != null ? orderToString(settings.order!) : null,
      'groups': settings.groups.map((item) => orderToString(item)).toList(),
    };
  }

  @override
  FicSettings fromMap(Map<String, dynamic> map) {
    return FicSettings(
      limits: limitsFromString(map['limits'] as String),
      order: map['order'] != null
          ? orderFromString(map['order'] as String)
          : null,
      groups: (map['groups'] as Iterable)
          .map<IList<int>>((e) => orderFromString(e as String))
          .toList(),
    );
  }
}''',
  contains: true,
)
@Mapper()
abstract class FicWholeMapConverterMapper {
  Map<String, dynamic> toMap(FicSettings settings);

  FicSettings fromMap(Map<String, dynamic> map);

  String limitsToString(IMap<String, int> limits) => '';

  IMap<String, int> limitsFromString(String limits) => const IMapConst({});

  String orderToString(IList<int> order) => '';

  FicEncoded orderToEncoded(IList<int> order) => const FicEncoded('');

  IList<int> orderFromString(String order) => const IListConst([]);
}

class FicCounts {
  final List<int> counts;

  const FicCounts(this.counts);
}

class FicLabels {
  final List<String> counts;

  const FicLabels({required this.counts});
}

/// The nullability of the type arguments is ignored when looking for a method:
/// the whole list is given to it.
@ShouldGenerate(
  r'''class FicNullableArgumentMapperImpl extends FicNullableArgumentMapper {
  FicNullableArgumentMapperImpl();

  @override
  FicLabels labels(FicCounts counts) {
    return FicLabels(counts: toLabels(counts.counts));
  }
}''',
  contains: true,
)
@Mapper()
abstract class FicNullableArgumentMapper {
  FicLabels labels(FicCounts counts);

  List<String> toLabels(List<int?> values) => const [];
}

enum FicLevel { low, high }

class FicLevels {
  final IMap<FicLevel, int> levels;

  const FicLevels({required this.levels});
}

/// Enum keys are read by name: a map which already has them is rejected.
@ShouldThrow(
  "Field 'levels' of type 'IMap<FicLevel, int>' is not compatible with the map value type 'Map<FicLevel, int>'.\n"
  "Fix: Declare the source map as Map<String, dynamic> (or Map<String, Object?>) or use callable.",
)
@Mapper()
abstract class FicEnumKeysTypedMapMapper {
  FicLevels fromMap(Map<String, Map<FicLevel, int>> map);
}

/// `qualifiedBy` picks a method converting the whole collection, whose types
/// can be wider than the ones of the field.
@ShouldGenerate(
  r'''class FicQualifiedMapperImpl extends FicQualifiedMapper {
  FicQualifiedMapperImpl();

  @override
  Map<String, dynamic> toMap(FicSettings settings) {
    return {
      'limits': encodeLimits(settings.limits),
      'order': settings.order != null ? join(settings.order!) : null,
      'groups': settings.groups.map((item) => join(item)).toList(),
    };
  }

  @override
  FicSettings fromMap(Map<String, dynamic> map) {
    return FicSettings(
      limits: decodeLimits(map['limits'] as String),
      order: map['order'] != null ? split(map['order'] as String) : null,
      groups: (map['groups'] as Iterable)
          .map<IList<int>>((e) => split(e as String))
          .toList(),
    );
  }

  @override
  FicLabels labels(FicCounts counts) {
    return FicLabels(counts: toLabels(counts.counts));
  }
}''',
  contains: true,
)
@Mapper()
abstract class FicQualifiedMapper {
  @Mapping(target: 'limits', qualifiedBy: 'encodeLimits')
  @Mapping(target: 'order', qualifiedBy: 'join')
  @Mapping(target: 'groups', qualifiedBy: 'join')
  Map<String, dynamic> toMap(FicSettings settings);

  @Mapping(target: 'limits', qualifiedBy: 'decodeLimits')
  @Mapping(target: 'order', qualifiedBy: 'split')
  @Mapping(target: 'groups', qualifiedBy: 'split')
  FicSettings fromMap(Map<String, dynamic> map);

  @Mapping(target: 'counts', qualifiedBy: 'toLabels')
  FicLabels labels(FicCounts counts);

  String encodeLimits(IMap<String, int> limits) => '';

  IMap<String, int> decodeLimits(String limits) => const IMapConst({});

  String join(Iterable<int> values) => '';

  IList<int> split(String values) => const IListConst([]);

  List<String> toLabels(Iterable<int> values) => const [];
}

class FicNote {
  final String notes;

  const FicNote({required this.notes});
}

/// The default of a `String` is its text, `'null'` included.
@ShouldGenerate(
  r'''class FicNullTextDefaultMapperImpl extends FicNullTextDefaultMapper {
  FicNullTextDefaultMapperImpl();

  @override
  FicNote note(FicNullableIntsDto dto) {
    return FicNote(
      notes: (dto.notes != null ? join(dto.notes!) : null) ?? 'null',
    );
  }
}''',
  contains: true,
)
@Mapper()
abstract class FicNullTextDefaultMapper {
  @Mapping(target: 'notes', defaultValue: 'null')
  FicNote note(FicNullableIntsDto dto);

  String join(IList<int> values) => '';
}

class FicQueue {
  final ListSet<int> queue;

  const FicQueue({required this.queue});
}

/// An expression is used as it is, without copying its value.
@ShouldGenerate(
  r'''class FicExpressionMapperImpl extends FicExpressionMapper {
  FicExpressionMapperImpl();

  @override
  FicQueue queue(FicCounts counts) {
    return FicQueue(queue: ListSet.of(counts.counts.reversed));
  }
}''',
  contains: true,
)
@Mapper()
abstract class FicExpressionMapper {
  @Mapping(
    target: 'queue',
    expression: 'ListSet.of(counts.counts.reversed)',
  )
  FicQueue queue(FicCounts counts);
}

class FicNumber {
  final int value;

  const FicNumber(this.value);
}

class FicText {
  final String value;

  const FicText({required this.value});
}

class FicNumbers {
  final IList<FicNumber> items;

  const FicNumbers(this.items);
}

class FicTexts {
  final IList<FicText> items;

  const FicTexts({required this.items});
}

class FicTextConverter {
  const FicTextConverter();

  FicText toText(FicNumber number) => FicText(value: '${number.value}');
}

/// The method converting the whole collection wins over the one converting its
/// items, even if the latter comes from `uses`.
@ShouldGenerate(
  r'''  @override
  FicTexts texts(FicNumbers numbers) {
    return FicTexts(items: toTexts(numbers.items));
  }''',
  contains: true,
)
@Mapper(uses: {FicTextConverter})
abstract class FicWholeOverItemMapper {
  FicTexts texts(FicNumbers numbers);

  IList<FicText> toTexts(IList<FicNumber> numbers) => const IListConst([]);
}

class FicAnything {
  final Object notes;

  const FicAnything({required this.notes});
}

abstract class FicBuiltAnything
    implements Built<FicBuiltAnything, FicBuiltAnythingBuilder> {
  Object get notes;

  factory FicBuiltAnything([void Function(FicBuiltAnythingBuilder)? updates]) =>
      throw UnimplementedError();
}

abstract class FicBuiltAnythingBuilder
    implements Builder<FicBuiltAnything, FicBuiltAnythingBuilder> {
  Object? notes;

  factory FicBuiltAnythingBuilder() => throw UnimplementedError();
}

/// A collection is assigned as it is to a target which is not a collection.
@ShouldGenerate(
  r'''class FicAnythingMapperImpl extends FicAnythingMapper {
  FicAnythingMapperImpl();

  @override
  FicAnything anything(FicNotesDto dto) {
    return FicAnything(notes: dto.notes);
  }

  @override
  FicBuiltAnything builtAnything(FicNotesDto dto) {
    return FicBuiltAnything((b) => b..notes = dto.notes);
  }
}''',
  contains: true,
)
@Mapper()
abstract class FicAnythingMapper {
  FicAnything anything(FicNotesDto dto);

  FicBuiltAnything builtAnything(FicNotesDto dto);
}

class FicLevelNames {
  final IMap<String, FicLevel> levels;

  const FicLevelNames({required this.levels});
}

/// Enum values are read by name: a map which already has them is rejected.
@ShouldThrow(
  "Field 'levels' of type 'IMap<String, FicLevel>' is not compatible with the map value type 'Map<String, FicLevel>'.\n"
  "Fix: Declare the source map as Map<String, dynamic> (or Map<String, Object?>), declare a converter method from 'FicLevel' to 'FicLevel', or use callable.",
)
@Mapper()
abstract class FicEnumValuesTypedMapMapper {
  FicLevelNames fromMap(Map<String, Map<String, FicLevel>> map);
}

class FicRawTexts {
  final IList<String> names;
  final ISet<String>? tags;
  final IMap<String, String> labels;
  final ListSet<String> queue;
  final ListMap<String, int> scores;
  final Set<String> keys;

  const FicRawTexts({
    required this.names,
    required this.tags,
    required this.labels,
    required this.queue,
    required this.scores,
    required this.keys,
  });
}

/// The method picked by `qualifiedBy` converts the items even when it returns
/// their own type, or takes a supertype of it.
@ShouldGenerate(
  r'''class FicNormalizedItemsMapperImpl extends FicNormalizedItemsMapper {
  FicNormalizedItemsMapperImpl();

  @override
  Map<String, dynamic> toMap(FicRawTexts texts) {
    return {
      'names': texts.names.map((item) => normalize(item)).toList(),
      'tags': texts.tags?.map((item) => normalize(item)).toSet(),
      'labels': texts.labels.unlock.map(
        (key, value) => MapEntry(key, normalize(value)),
      ),
      'queue': texts.queue.map((item) => normalize(item)).toSet(),
      'scores': texts.scores.map((key, value) => MapEntry(key, round(value))),
      'keys': texts.keys.map((item) => normalize(item)).toSet(),
    };
  }
}
''',
)
@Mapper()
abstract class FicNormalizedItemsMapper {
  @Mapping(target: 'names', qualifiedBy: 'normalize')
  @Mapping(target: 'tags', qualifiedBy: 'normalize')
  @Mapping(target: 'labels', qualifiedBy: 'normalize')
  @Mapping(target: 'queue', qualifiedBy: 'normalize')
  @Mapping(target: 'scores', qualifiedBy: 'round')
  @Mapping(target: 'keys', qualifiedBy: 'normalize')
  Map<String, dynamic> toMap(FicRawTexts texts);

  String normalize(String value) => value.trim();

  int round(num value) => value.round();
}

class FicTags {
  final ISet<String> tags;

  const FicTags({required this.tags});
}

/// Items which become nullable are stored in a list, as any converted item.
@ShouldGenerate(
  r'''class FicNullableItemsMapperImpl extends FicNullableItemsMapper {
  FicNullableItemsMapperImpl();

  @override
  Map<String, List<String?>> toMap(FicTags tags) {
    return {'tags': tags.tags.map((item) => blankToNull(item)).toList()};
  }
}
''',
)
@Mapper()
abstract class FicNullableItemsMapper {
  @Mapping(target: 'tags', qualifiedBy: 'blankToNull')
  Map<String, List<String?>> toMap(FicTags tags);

  String? blankToNull(String value) => value.isEmpty ? null : value;
}

abstract class FicBuiltRounds
    implements Built<FicBuiltRounds, FicBuiltRoundsBuilder> {
  IMap<String, BuiltList<int>> get rounds;

  BuiltList<int> get totals;

  factory FicBuiltRounds([void Function(FicBuiltRoundsBuilder)? updates]) =>
      throw UnimplementedError();
}

abstract class FicBuiltRoundsBuilder
    implements Builder<FicBuiltRounds, FicBuiltRoundsBuilder> {
  IMap<String, BuiltList<int>>? rounds;

  late ListBuilder<int> totals;

  factory FicBuiltRoundsBuilder() => throw UnimplementedError();
}

/// Only the collection assigned to the setter of the builder is a builder, the
/// ones held by another collection are built.
@ShouldGenerate(
  r'''class FicBuiltRoundsMapperImpl extends FicBuiltRoundsMapper {
  FicBuiltRoundsMapperImpl();

  @override
  FicBuiltRounds fromMap(Map<String, dynamic> map) {
    return FicBuiltRounds(
      (b) => b
        ..rounds = (map['rounds'] as Map)
            .map<String, BuiltList<int>>(
              (key, value) => MapEntry(
                key as String,
                BuiltList.of(List<int>.from(value as Iterable)),
              ),
            )
            .toIMap()
        ..totals = ListBuilder(List<int>.from(map['totals'] as Iterable)),
    );
  }
}
''',
)
@Mapper()
abstract class FicBuiltRoundsMapper {
  FicBuiltRounds fromMap(Map<String, dynamic> map);
}

class FicUnlockedScores {
  final Map<String, int> scores;

  const FicUnlockedScores({required this.scores});
}

/// An `IMap` is not a `Map`: it cannot be read as another map.
@ShouldThrow(
  "Field 'scores' of type 'Map<String, int>' is not compatible with the map value type 'IMap<String, int>'.\n"
  "Fix: Declare the source map as Map<String, dynamic> (or Map<String, Object?>) or use callable.",
)
@Mapper()
abstract class FicIncompatibleTypedMapMapper {
  FicUnlockedScores fromMap(Map<String, IMap<String, int>> map);
}

class FicEncodedScores {
  final IMap<String, FicEncoded> scores;

  const FicEncodedScores({required this.scores});
}

/// The values of an `IMap` cannot be converted while reading a typed map.
@ShouldThrow(
  "Field 'scores' of type 'IMap<String, FicEncoded>' is not compatible with the map value type 'IMap<String, FicEncoded>'.\n"
  "Fix: Declare the source map as Map<String, dynamic> (or Map<String, Object?>), declare a converter method from 'FicEncoded' to 'FicEncoded', or use callable.",
)
@Mapper()
abstract class FicConvertedTypedMapMapper {
  FicEncodedScores fromMap(Map<String, IMap<String, FicEncoded>> map);

  FicEncoded decode(Object value) => value as FicEncoded;
}

class FicRows {
  final List<List<int>> rows;
  final int quantity;
  final List<List<int>> counts;
  final List<List<int>?> optionalRows;
  FicRows(this.rows, this.quantity, this.counts, this.optionalRows);
}

class FicTable {
  final IList<IList<String>> rows;
  final IList<IList<int>> counts;
  final List<BuiltSet<String>?> optionalRows;
  const FicTable(
      {required this.rows, required this.counts, required this.optionalRows});
}

abstract class BuiltTable implements Built<BuiltTable, BuiltTableBuilder> {
  BuiltList<BuiltList<String>> get rows;
  int get quantity;
  int get total;
  BuiltList<int> get codes;

  factory BuiltTable([void Function(BuiltTableBuilder)? updates]) =>
      throw UnimplementedError();
}

abstract class BuiltTableBuilder
    implements Builder<BuiltTable, BuiltTableBuilder> {}

@ShouldGenerate('source.counts.map((item) => item.toIList()).toIList()',
    contains: true)
@ShouldGenerate('BuiltSet.of(item.map((item) => encode(item)))', contains: true)
@ShouldGenerate('item.map((item) => encode(item)).toIList()', contains: true)
@ShouldGenerate('BuiltList.of(item.map((item) => encode(item)))',
    contains: true)
@ShouldGenerate('..quantity = source.quantity * 100', contains: true)
@ShouldGenerate('..total = source.quantity * 2', contains: true)
@ShouldGenerate('..codes = (BuiltList<int>([7])).toBuilder()', contains: true)
@Mapper()
abstract class FicRowsMapper {
  FicTable immutable(FicRows source);

  @Mapping(target: 'quantity', expression: 'source.quantity * 100')
  @Mapping(target: 'total', expression: 'source.quantity * 2')
  @Mapping(target: 'codes', expression: 'BuiltList<int>([7])')
  BuiltTable built(FicRows source);

  String encode(int value) => value.toString();
}

@ShouldGenerate('BuiltList.of(values.map((item) => encode(item)))',
    contains: true)
@ShouldGenerate('values.map((item) => encode(item)).toISet()', contains: true)
@ShouldGenerate('values.map((item) => encode(item)).toIList()', contains: true)
@Mapper()
abstract class FicBatchMapper {
  BuiltList<String>? built(List<int>? values);
  ISet<String> unique(BuiltList<int> values);
  IList<String> immutable(Iterable<int> values);
  String encode(int value) => value.toString();
}
