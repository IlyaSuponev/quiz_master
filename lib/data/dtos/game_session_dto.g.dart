// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_session_dto.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetGameSessionDtoCollection on Isar {
  IsarCollection<GameSessionDto> get gameSessionDtos => this.collection();
}

const GameSessionDtoSchema = CollectionSchema(
  name: r'GameSessionDto',
  id: -1026401066377987475,
  properties: {
    r'activeTopicId': PropertySchema(
      id: 0,
      name: r'activeTopicId',
      type: IsarType.long,
    ),
    r'redoHistoryJson': PropertySchema(
      id: 1,
      name: r'redoHistoryJson',
      type: IsarType.string,
    ),
    r'scorePointsForEasy': PropertySchema(
      id: 2,
      name: r'scorePointsForEasy',
      type: IsarType.long,
    ),
    r'scorePointsForHard': PropertySchema(
      id: 3,
      name: r'scorePointsForHard',
      type: IsarType.long,
    ),
    r'status': PropertySchema(id: 4, name: r'status', type: IsarType.string),
    r'teams': PropertySchema(
      id: 5,
      name: r'teams',
      type: IsarType.objectList,

      target: r'TeamDto',
    ),
    r'topicsMetadata': PropertySchema(
      id: 6,
      name: r'topicsMetadata',
      type: IsarType.objectList,

      target: r'TopicMetadataKeyValueDto',
    ),
    r'undoHistoryJson': PropertySchema(
      id: 7,
      name: r'undoHistoryJson',
      type: IsarType.string,
    ),
    r'zQuestionTimerDurationSeconds': PropertySchema(
      id: 8,
      name: r'zQuestionTimerDurationSeconds',
      type: IsarType.long,
    ),
    r'zzQuestionTimerRemainingMilliseconds': PropertySchema(
      id: 9,
      name: r'zzQuestionTimerRemainingMilliseconds',
      type: IsarType.long,
    ),
    r'zzzQuestionTimerDeadlineEpochMilliseconds': PropertySchema(
      id: 10,
      name: r'zzzQuestionTimerDeadlineEpochMilliseconds',
      type: IsarType.long,
    ),
  },

  estimateSize: _gameSessionDtoEstimateSize,
  serialize: _gameSessionDtoSerialize,
  deserialize: _gameSessionDtoDeserialize,
  deserializeProp: _gameSessionDtoDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {
    r'quiz': LinkSchema(
      id: -4186311731051473407,
      name: r'quiz',
      target: r'QuizDto',
      single: true,
    ),
  },
  embeddedSchemas: {
    r'TeamDto': TeamDtoSchema,
    r'TopicMetadataKeyValueDto': TopicMetadataKeyValueDtoSchema,
    r'TopicMetadataDto': TopicMetadataDtoSchema,
  },

  getId: _gameSessionDtoGetId,
  getLinks: _gameSessionDtoGetLinks,
  attach: _gameSessionDtoAttach,
  version: '3.3.0',
);

int _gameSessionDtoEstimateSize(
  GameSessionDto object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.redoHistoryJson;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.status.length * 3;
  bytesCount += 3 + object.teams.length * 3;
  {
    final offsets = allOffsets[TeamDto]!;
    for (var i = 0; i < object.teams.length; i++) {
      final value = object.teams[i];
      bytesCount += TeamDtoSchema.estimateSize(value, offsets, allOffsets);
    }
  }
  bytesCount += 3 + object.topicsMetadata.length * 3;
  {
    final offsets = allOffsets[TopicMetadataKeyValueDto]!;
    for (var i = 0; i < object.topicsMetadata.length; i++) {
      final value = object.topicsMetadata[i];
      bytesCount += TopicMetadataKeyValueDtoSchema.estimateSize(
        value,
        offsets,
        allOffsets,
      );
    }
  }
  {
    final value = object.undoHistoryJson;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _gameSessionDtoSerialize(
  GameSessionDto object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.activeTopicId);
  writer.writeString(offsets[1], object.redoHistoryJson);
  writer.writeLong(offsets[2], object.scorePointsForEasy);
  writer.writeLong(offsets[3], object.scorePointsForHard);
  writer.writeString(offsets[4], object.status);
  writer.writeObjectList<TeamDto>(
    offsets[5],
    allOffsets,
    TeamDtoSchema.serialize,
    object.teams,
  );
  writer.writeObjectList<TopicMetadataKeyValueDto>(
    offsets[6],
    allOffsets,
    TopicMetadataKeyValueDtoSchema.serialize,
    object.topicsMetadata,
  );
  writer.writeString(offsets[7], object.undoHistoryJson);
  writer.writeLong(offsets[8], object.zQuestionTimerDurationSeconds);
  writer.writeLong(offsets[9], object.zzQuestionTimerRemainingMilliseconds);
  writer.writeLong(
    offsets[10],
    object.zzzQuestionTimerDeadlineEpochMilliseconds,
  );
}

GameSessionDto _gameSessionDtoDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = GameSessionDto();
  object.activeTopicId = reader.readLong(offsets[0]);
  object.id = id;
  object.redoHistoryJson = reader.readStringOrNull(offsets[1]);
  object.scorePointsForEasy = reader.readLong(offsets[2]);
  object.scorePointsForHard = reader.readLong(offsets[3]);
  object.status = reader.readString(offsets[4]);
  object.teams =
      reader.readObjectList<TeamDto>(
        offsets[5],
        TeamDtoSchema.deserialize,
        allOffsets,
        TeamDto(),
      ) ??
      [];
  object.topicsMetadata =
      reader.readObjectList<TopicMetadataKeyValueDto>(
        offsets[6],
        TopicMetadataKeyValueDtoSchema.deserialize,
        allOffsets,
        TopicMetadataKeyValueDto(),
      ) ??
      [];
  object.undoHistoryJson = reader.readStringOrNull(offsets[7]);
  object.zQuestionTimerDurationSeconds = reader.readLongOrNull(offsets[8]);
  object.zzQuestionTimerRemainingMilliseconds = reader.readLongOrNull(
    offsets[9],
  );
  object.zzzQuestionTimerDeadlineEpochMilliseconds = reader.readLongOrNull(
    offsets[10],
  );
  return object;
}

P _gameSessionDtoDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readLong(offset)) as P;
    case 4:
      return (reader.readString(offset)) as P;
    case 5:
      return (reader.readObjectList<TeamDto>(
                offset,
                TeamDtoSchema.deserialize,
                allOffsets,
                TeamDto(),
              ) ??
              [])
          as P;
    case 6:
      return (reader.readObjectList<TopicMetadataKeyValueDto>(
                offset,
                TopicMetadataKeyValueDtoSchema.deserialize,
                allOffsets,
                TopicMetadataKeyValueDto(),
              ) ??
              [])
          as P;
    case 7:
      return (reader.readStringOrNull(offset)) as P;
    case 8:
      return (reader.readLongOrNull(offset)) as P;
    case 9:
      return (reader.readLongOrNull(offset)) as P;
    case 10:
      return (reader.readLongOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _gameSessionDtoGetId(GameSessionDto object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _gameSessionDtoGetLinks(GameSessionDto object) {
  return [object.quiz];
}

void _gameSessionDtoAttach(
  IsarCollection<dynamic> col,
  Id id,
  GameSessionDto object,
) {
  object.id = id;
  object.quiz.attach(col, col.isar.collection<QuizDto>(), r'quiz', id);
}

extension GameSessionDtoQueryWhereSort
    on QueryBuilder<GameSessionDto, GameSessionDto, QWhere> {
  QueryBuilder<GameSessionDto, GameSessionDto, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension GameSessionDtoQueryWhere
    on QueryBuilder<GameSessionDto, GameSessionDto, QWhereClause> {
  QueryBuilder<GameSessionDto, GameSessionDto, QAfterWhereClause> idEqualTo(
    Id id,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterWhereClause> idNotEqualTo(
    Id id,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension GameSessionDtoQueryFilter
    on QueryBuilder<GameSessionDto, GameSessionDto, QFilterCondition> {
  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  activeTopicIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'activeTopicId', value: value),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  activeTopicIdGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'activeTopicId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  activeTopicIdLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'activeTopicId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  activeTopicIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'activeTopicId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition> idEqualTo(
    Id value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  idGreaterThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  idLessThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  redoHistoryJsonIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'redoHistoryJson'),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  redoHistoryJsonIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'redoHistoryJson'),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  redoHistoryJsonEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'redoHistoryJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  redoHistoryJsonGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'redoHistoryJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  redoHistoryJsonLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'redoHistoryJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  redoHistoryJsonBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'redoHistoryJson',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  redoHistoryJsonStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'redoHistoryJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  redoHistoryJsonEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'redoHistoryJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  redoHistoryJsonContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'redoHistoryJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  redoHistoryJsonMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'redoHistoryJson',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  redoHistoryJsonIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'redoHistoryJson', value: ''),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  redoHistoryJsonIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'redoHistoryJson', value: ''),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  scorePointsForEasyEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'scorePointsForEasy', value: value),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  scorePointsForEasyGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'scorePointsForEasy',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  scorePointsForEasyLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'scorePointsForEasy',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  scorePointsForEasyBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'scorePointsForEasy',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  scorePointsForHardEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'scorePointsForHard', value: value),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  scorePointsForHardGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'scorePointsForHard',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  scorePointsForHardLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'scorePointsForHard',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  scorePointsForHardBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'scorePointsForHard',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  statusEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'status',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  statusGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'status',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  statusLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'status',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  statusBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'status',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  statusStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'status',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  statusEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'status',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  statusContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'status',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  statusMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'status',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  statusIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'status', value: ''),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  statusIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'status', value: ''),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  teamsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'teams', length, true, length, true);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  teamsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'teams', 0, true, 0, true);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  teamsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'teams', 0, false, 999999, true);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  teamsLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'teams', 0, true, length, include);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  teamsLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'teams', length, include, 999999, true);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  teamsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'teams',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  topicsMetadataLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'topicsMetadata', length, true, length, true);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  topicsMetadataIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'topicsMetadata', 0, true, 0, true);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  topicsMetadataIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'topicsMetadata', 0, false, 999999, true);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  topicsMetadataLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'topicsMetadata', 0, true, length, include);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  topicsMetadataLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'topicsMetadata', length, include, 999999, true);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  topicsMetadataLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'topicsMetadata',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  undoHistoryJsonIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'undoHistoryJson'),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  undoHistoryJsonIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'undoHistoryJson'),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  undoHistoryJsonEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'undoHistoryJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  undoHistoryJsonGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'undoHistoryJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  undoHistoryJsonLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'undoHistoryJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  undoHistoryJsonBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'undoHistoryJson',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  undoHistoryJsonStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'undoHistoryJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  undoHistoryJsonEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'undoHistoryJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  undoHistoryJsonContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'undoHistoryJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  undoHistoryJsonMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'undoHistoryJson',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  undoHistoryJsonIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'undoHistoryJson', value: ''),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  undoHistoryJsonIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'undoHistoryJson', value: ''),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  zQuestionTimerDurationSecondsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(
          property: r'zQuestionTimerDurationSeconds',
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  zQuestionTimerDurationSecondsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(
          property: r'zQuestionTimerDurationSeconds',
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  zQuestionTimerDurationSecondsEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'zQuestionTimerDurationSeconds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  zQuestionTimerDurationSecondsGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'zQuestionTimerDurationSeconds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  zQuestionTimerDurationSecondsLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'zQuestionTimerDurationSeconds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  zQuestionTimerDurationSecondsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'zQuestionTimerDurationSeconds',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  zzQuestionTimerRemainingMillisecondsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(
          property: r'zzQuestionTimerRemainingMilliseconds',
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  zzQuestionTimerRemainingMillisecondsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(
          property: r'zzQuestionTimerRemainingMilliseconds',
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  zzQuestionTimerRemainingMillisecondsEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'zzQuestionTimerRemainingMilliseconds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  zzQuestionTimerRemainingMillisecondsGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'zzQuestionTimerRemainingMilliseconds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  zzQuestionTimerRemainingMillisecondsLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'zzQuestionTimerRemainingMilliseconds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  zzQuestionTimerRemainingMillisecondsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'zzQuestionTimerRemainingMilliseconds',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  zzzQuestionTimerDeadlineEpochMillisecondsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(
          property: r'zzzQuestionTimerDeadlineEpochMilliseconds',
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  zzzQuestionTimerDeadlineEpochMillisecondsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(
          property: r'zzzQuestionTimerDeadlineEpochMilliseconds',
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  zzzQuestionTimerDeadlineEpochMillisecondsEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'zzzQuestionTimerDeadlineEpochMilliseconds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  zzzQuestionTimerDeadlineEpochMillisecondsGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'zzzQuestionTimerDeadlineEpochMilliseconds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  zzzQuestionTimerDeadlineEpochMillisecondsLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'zzzQuestionTimerDeadlineEpochMilliseconds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  zzzQuestionTimerDeadlineEpochMillisecondsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'zzzQuestionTimerDeadlineEpochMilliseconds',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension GameSessionDtoQueryObject
    on QueryBuilder<GameSessionDto, GameSessionDto, QFilterCondition> {
  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  teamsElement(FilterQuery<TeamDto> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'teams');
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  topicsMetadataElement(FilterQuery<TopicMetadataKeyValueDto> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'topicsMetadata');
    });
  }
}

extension GameSessionDtoQueryLinks
    on QueryBuilder<GameSessionDto, GameSessionDto, QFilterCondition> {
  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition> quiz(
    FilterQuery<QuizDto> q,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.link(q, r'quiz');
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterFilterCondition>
  quizIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'quiz', 0, true, 0, true);
    });
  }
}

extension GameSessionDtoQuerySortBy
    on QueryBuilder<GameSessionDto, GameSessionDto, QSortBy> {
  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  sortByActiveTopicId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activeTopicId', Sort.asc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  sortByActiveTopicIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activeTopicId', Sort.desc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  sortByRedoHistoryJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'redoHistoryJson', Sort.asc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  sortByRedoHistoryJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'redoHistoryJson', Sort.desc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  sortByScorePointsForEasy() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'scorePointsForEasy', Sort.asc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  sortByScorePointsForEasyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'scorePointsForEasy', Sort.desc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  sortByScorePointsForHard() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'scorePointsForHard', Sort.asc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  sortByScorePointsForHardDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'scorePointsForHard', Sort.desc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy> sortByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  sortByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  sortByUndoHistoryJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'undoHistoryJson', Sort.asc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  sortByUndoHistoryJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'undoHistoryJson', Sort.desc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  sortByZQuestionTimerDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zQuestionTimerDurationSeconds', Sort.asc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  sortByZQuestionTimerDurationSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zQuestionTimerDurationSeconds', Sort.desc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  sortByZzQuestionTimerRemainingMilliseconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zzQuestionTimerRemainingMilliseconds', Sort.asc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  sortByZzQuestionTimerRemainingMillisecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        r'zzQuestionTimerRemainingMilliseconds',
        Sort.desc,
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  sortByZzzQuestionTimerDeadlineEpochMilliseconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        r'zzzQuestionTimerDeadlineEpochMilliseconds',
        Sort.asc,
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  sortByZzzQuestionTimerDeadlineEpochMillisecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        r'zzzQuestionTimerDeadlineEpochMilliseconds',
        Sort.desc,
      );
    });
  }
}

extension GameSessionDtoQuerySortThenBy
    on QueryBuilder<GameSessionDto, GameSessionDto, QSortThenBy> {
  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  thenByActiveTopicId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activeTopicId', Sort.asc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  thenByActiveTopicIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activeTopicId', Sort.desc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  thenByRedoHistoryJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'redoHistoryJson', Sort.asc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  thenByRedoHistoryJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'redoHistoryJson', Sort.desc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  thenByScorePointsForEasy() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'scorePointsForEasy', Sort.asc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  thenByScorePointsForEasyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'scorePointsForEasy', Sort.desc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  thenByScorePointsForHard() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'scorePointsForHard', Sort.asc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  thenByScorePointsForHardDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'scorePointsForHard', Sort.desc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy> thenByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  thenByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  thenByUndoHistoryJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'undoHistoryJson', Sort.asc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  thenByUndoHistoryJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'undoHistoryJson', Sort.desc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  thenByZQuestionTimerDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zQuestionTimerDurationSeconds', Sort.asc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  thenByZQuestionTimerDurationSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zQuestionTimerDurationSeconds', Sort.desc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  thenByZzQuestionTimerRemainingMilliseconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zzQuestionTimerRemainingMilliseconds', Sort.asc);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  thenByZzQuestionTimerRemainingMillisecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        r'zzQuestionTimerRemainingMilliseconds',
        Sort.desc,
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  thenByZzzQuestionTimerDeadlineEpochMilliseconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        r'zzzQuestionTimerDeadlineEpochMilliseconds',
        Sort.asc,
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QAfterSortBy>
  thenByZzzQuestionTimerDeadlineEpochMillisecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        r'zzzQuestionTimerDeadlineEpochMilliseconds',
        Sort.desc,
      );
    });
  }
}

extension GameSessionDtoQueryWhereDistinct
    on QueryBuilder<GameSessionDto, GameSessionDto, QDistinct> {
  QueryBuilder<GameSessionDto, GameSessionDto, QDistinct>
  distinctByActiveTopicId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'activeTopicId');
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QDistinct>
  distinctByRedoHistoryJson({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'redoHistoryJson',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QDistinct>
  distinctByScorePointsForEasy() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'scorePointsForEasy');
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QDistinct>
  distinctByScorePointsForHard() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'scorePointsForHard');
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QDistinct> distinctByStatus({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'status', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QDistinct>
  distinctByUndoHistoryJson({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'undoHistoryJson',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QDistinct>
  distinctByZQuestionTimerDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'zQuestionTimerDurationSeconds');
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QDistinct>
  distinctByZzQuestionTimerRemainingMilliseconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'zzQuestionTimerRemainingMilliseconds');
    });
  }

  QueryBuilder<GameSessionDto, GameSessionDto, QDistinct>
  distinctByZzzQuestionTimerDeadlineEpochMilliseconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'zzzQuestionTimerDeadlineEpochMilliseconds');
    });
  }
}

extension GameSessionDtoQueryProperty
    on QueryBuilder<GameSessionDto, GameSessionDto, QQueryProperty> {
  QueryBuilder<GameSessionDto, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<GameSessionDto, int, QQueryOperations> activeTopicIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'activeTopicId');
    });
  }

  QueryBuilder<GameSessionDto, String?, QQueryOperations>
  redoHistoryJsonProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'redoHistoryJson');
    });
  }

  QueryBuilder<GameSessionDto, int, QQueryOperations>
  scorePointsForEasyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'scorePointsForEasy');
    });
  }

  QueryBuilder<GameSessionDto, int, QQueryOperations>
  scorePointsForHardProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'scorePointsForHard');
    });
  }

  QueryBuilder<GameSessionDto, String, QQueryOperations> statusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'status');
    });
  }

  QueryBuilder<GameSessionDto, List<TeamDto>, QQueryOperations>
  teamsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'teams');
    });
  }

  QueryBuilder<GameSessionDto, List<TopicMetadataKeyValueDto>, QQueryOperations>
  topicsMetadataProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'topicsMetadata');
    });
  }

  QueryBuilder<GameSessionDto, String?, QQueryOperations>
  undoHistoryJsonProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'undoHistoryJson');
    });
  }

  QueryBuilder<GameSessionDto, int?, QQueryOperations>
  zQuestionTimerDurationSecondsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'zQuestionTimerDurationSeconds');
    });
  }

  QueryBuilder<GameSessionDto, int?, QQueryOperations>
  zzQuestionTimerRemainingMillisecondsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'zzQuestionTimerRemainingMilliseconds');
    });
  }

  QueryBuilder<GameSessionDto, int?, QQueryOperations>
  zzzQuestionTimerDeadlineEpochMillisecondsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(
        r'zzzQuestionTimerDeadlineEpochMilliseconds',
      );
    });
  }
}

// **************************************************************************
// IsarEmbeddedGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

const TopicMetadataKeyValueDtoSchema = Schema(
  name: r'TopicMetadataKeyValueDto',
  id: 7152103599618080665,
  properties: {
    r'topicId': PropertySchema(id: 0, name: r'topicId', type: IsarType.long),
    r'topicMetadataDto': PropertySchema(
      id: 1,
      name: r'topicMetadataDto',
      type: IsarType.object,

      target: r'TopicMetadataDto',
    ),
  },

  estimateSize: _topicMetadataKeyValueDtoEstimateSize,
  serialize: _topicMetadataKeyValueDtoSerialize,
  deserialize: _topicMetadataKeyValueDtoDeserialize,
  deserializeProp: _topicMetadataKeyValueDtoDeserializeProp,
);

int _topicMetadataKeyValueDtoEstimateSize(
  TopicMetadataKeyValueDto object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount +=
      3 +
      TopicMetadataDtoSchema.estimateSize(
        object.topicMetadataDto,
        allOffsets[TopicMetadataDto]!,
        allOffsets,
      );
  return bytesCount;
}

void _topicMetadataKeyValueDtoSerialize(
  TopicMetadataKeyValueDto object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.topicId);
  writer.writeObject<TopicMetadataDto>(
    offsets[1],
    allOffsets,
    TopicMetadataDtoSchema.serialize,
    object.topicMetadataDto,
  );
}

TopicMetadataKeyValueDto _topicMetadataKeyValueDtoDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = TopicMetadataKeyValueDto();
  object.topicId = reader.readLong(offsets[0]);
  object.topicMetadataDto =
      reader.readObjectOrNull<TopicMetadataDto>(
        offsets[1],
        TopicMetadataDtoSchema.deserialize,
        allOffsets,
      ) ??
      TopicMetadataDto();
  return object;
}

P _topicMetadataKeyValueDtoDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (reader.readObjectOrNull<TopicMetadataDto>(
                offset,
                TopicMetadataDtoSchema.deserialize,
                allOffsets,
              ) ??
              TopicMetadataDto())
          as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension TopicMetadataKeyValueDtoQueryFilter
    on
        QueryBuilder<
          TopicMetadataKeyValueDto,
          TopicMetadataKeyValueDto,
          QFilterCondition
        > {
  QueryBuilder<
    TopicMetadataKeyValueDto,
    TopicMetadataKeyValueDto,
    QAfterFilterCondition
  >
  topicIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'topicId', value: value),
      );
    });
  }

  QueryBuilder<
    TopicMetadataKeyValueDto,
    TopicMetadataKeyValueDto,
    QAfterFilterCondition
  >
  topicIdGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'topicId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    TopicMetadataKeyValueDto,
    TopicMetadataKeyValueDto,
    QAfterFilterCondition
  >
  topicIdLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'topicId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    TopicMetadataKeyValueDto,
    TopicMetadataKeyValueDto,
    QAfterFilterCondition
  >
  topicIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'topicId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension TopicMetadataKeyValueDtoQueryObject
    on
        QueryBuilder<
          TopicMetadataKeyValueDto,
          TopicMetadataKeyValueDto,
          QFilterCondition
        > {
  QueryBuilder<
    TopicMetadataKeyValueDto,
    TopicMetadataKeyValueDto,
    QAfterFilterCondition
  >
  topicMetadataDto(FilterQuery<TopicMetadataDto> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'topicMetadataDto');
    });
  }
}
