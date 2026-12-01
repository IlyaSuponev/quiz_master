// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quiz_dto.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetQuizDtoCollection on Isar {
  IsarCollection<QuizDto> get quizDtos => this.collection();
}

const QuizDtoSchema = CollectionSchema(
  name: r'QuizDto',
  id: 5375732844122531720,
  properties: {
    r'description': PropertySchema(
      id: 0,
      name: r'description',
      type: IsarType.string,
    ),
    r'title': PropertySchema(id: 1, name: r'title', type: IsarType.string),
    r'trackQuestionSoundtrackFileId': PropertySchema(
      id: 2,
      name: r'trackQuestionSoundtrackFileId',
      type: IsarType.string,
    ),
    r'trackQuestionSoundtrackFileName': PropertySchema(
      id: 3,
      name: r'trackQuestionSoundtrackFileName',
      type: IsarType.string,
    ),
    r'trackStartSoundtrackFileId': PropertySchema(
      id: 4,
      name: r'trackStartSoundtrackFileId',
      type: IsarType.string,
    ),
    r'trackStartSoundtrackFileName': PropertySchema(
      id: 5,
      name: r'trackStartSoundtrackFileName',
      type: IsarType.string,
    ),
  },

  estimateSize: _quizDtoEstimateSize,
  serialize: _quizDtoSerialize,
  deserialize: _quizDtoDeserialize,
  deserializeProp: _quizDtoDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {
    r'topics': LinkSchema(
      id: -3249620813967544026,
      name: r'topics',
      target: r'TopicDto',
      single: false,
    ),
  },
  embeddedSchemas: {},

  getId: _quizDtoGetId,
  getLinks: _quizDtoGetLinks,
  attach: _quizDtoAttach,
  version: '3.3.0',
);

int _quizDtoEstimateSize(
  QuizDto object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.description.length * 3;
  bytesCount += 3 + object.title.length * 3;
  {
    final value = object.trackQuestionSoundtrackFileId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.trackQuestionSoundtrackFileName;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.trackStartSoundtrackFileId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.trackStartSoundtrackFileName;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _quizDtoSerialize(
  QuizDto object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.description);
  writer.writeString(offsets[1], object.title);
  writer.writeString(offsets[2], object.trackQuestionSoundtrackFileId);
  writer.writeString(offsets[3], object.trackQuestionSoundtrackFileName);
  writer.writeString(offsets[4], object.trackStartSoundtrackFileId);
  writer.writeString(offsets[5], object.trackStartSoundtrackFileName);
}

QuizDto _quizDtoDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = QuizDto();
  object.description = reader.readString(offsets[0]);
  object.id = id;
  object.title = reader.readString(offsets[1]);
  object.trackQuestionSoundtrackFileId = reader.readStringOrNull(offsets[2]);
  object.trackQuestionSoundtrackFileName = reader.readStringOrNull(offsets[3]);
  object.trackStartSoundtrackFileId = reader.readStringOrNull(offsets[4]);
  object.trackStartSoundtrackFileName = reader.readStringOrNull(offsets[5]);
  return object;
}

P _quizDtoDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readStringOrNull(offset)) as P;
    case 5:
      return (reader.readStringOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _quizDtoGetId(QuizDto object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _quizDtoGetLinks(QuizDto object) {
  return [object.topics];
}

void _quizDtoAttach(IsarCollection<dynamic> col, Id id, QuizDto object) {
  object.id = id;
  object.topics.attach(col, col.isar.collection<TopicDto>(), r'topics', id);
}

extension QuizDtoQueryWhereSort on QueryBuilder<QuizDto, QuizDto, QWhere> {
  QueryBuilder<QuizDto, QuizDto, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension QuizDtoQueryWhere on QueryBuilder<QuizDto, QuizDto, QWhereClause> {
  QueryBuilder<QuizDto, QuizDto, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<QuizDto, QuizDto, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterWhereClause> idBetween(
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

extension QuizDtoQueryFilter
    on QueryBuilder<QuizDto, QuizDto, QFilterCondition> {
  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> descriptionEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'description',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> descriptionGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'description',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> descriptionLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'description',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> descriptionBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'description',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> descriptionStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'description',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> descriptionEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'description',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> descriptionContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'description',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> descriptionMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'description',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> descriptionIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'description', value: ''),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  descriptionIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'description', value: ''),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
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

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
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

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> idBetween(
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

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> titleEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> titleGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> titleLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> titleBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'title',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> titleStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> titleEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> titleContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> titleMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'title',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> titleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'title', value: ''),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> titleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'title', value: ''),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackQuestionSoundtrackFileIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(
          property: r'trackQuestionSoundtrackFileId',
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackQuestionSoundtrackFileIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(
          property: r'trackQuestionSoundtrackFileId',
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackQuestionSoundtrackFileIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'trackQuestionSoundtrackFileId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackQuestionSoundtrackFileIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'trackQuestionSoundtrackFileId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackQuestionSoundtrackFileIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'trackQuestionSoundtrackFileId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackQuestionSoundtrackFileIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'trackQuestionSoundtrackFileId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackQuestionSoundtrackFileIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'trackQuestionSoundtrackFileId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackQuestionSoundtrackFileIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'trackQuestionSoundtrackFileId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackQuestionSoundtrackFileIdContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'trackQuestionSoundtrackFileId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackQuestionSoundtrackFileIdMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'trackQuestionSoundtrackFileId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackQuestionSoundtrackFileIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'trackQuestionSoundtrackFileId',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackQuestionSoundtrackFileIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          property: r'trackQuestionSoundtrackFileId',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackQuestionSoundtrackFileNameIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(
          property: r'trackQuestionSoundtrackFileName',
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackQuestionSoundtrackFileNameIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(
          property: r'trackQuestionSoundtrackFileName',
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackQuestionSoundtrackFileNameEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'trackQuestionSoundtrackFileName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackQuestionSoundtrackFileNameGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'trackQuestionSoundtrackFileName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackQuestionSoundtrackFileNameLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'trackQuestionSoundtrackFileName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackQuestionSoundtrackFileNameBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'trackQuestionSoundtrackFileName',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackQuestionSoundtrackFileNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'trackQuestionSoundtrackFileName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackQuestionSoundtrackFileNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'trackQuestionSoundtrackFileName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackQuestionSoundtrackFileNameContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'trackQuestionSoundtrackFileName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackQuestionSoundtrackFileNameMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'trackQuestionSoundtrackFileName',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackQuestionSoundtrackFileNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'trackQuestionSoundtrackFileName',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackQuestionSoundtrackFileNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          property: r'trackQuestionSoundtrackFileName',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackStartSoundtrackFileIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'trackStartSoundtrackFileId'),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackStartSoundtrackFileIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(
          property: r'trackStartSoundtrackFileId',
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackStartSoundtrackFileIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'trackStartSoundtrackFileId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackStartSoundtrackFileIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'trackStartSoundtrackFileId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackStartSoundtrackFileIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'trackStartSoundtrackFileId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackStartSoundtrackFileIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'trackStartSoundtrackFileId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackStartSoundtrackFileIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'trackStartSoundtrackFileId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackStartSoundtrackFileIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'trackStartSoundtrackFileId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackStartSoundtrackFileIdContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'trackStartSoundtrackFileId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackStartSoundtrackFileIdMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'trackStartSoundtrackFileId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackStartSoundtrackFileIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'trackStartSoundtrackFileId',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackStartSoundtrackFileIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          property: r'trackStartSoundtrackFileId',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackStartSoundtrackFileNameIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'trackStartSoundtrackFileName'),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackStartSoundtrackFileNameIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(
          property: r'trackStartSoundtrackFileName',
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackStartSoundtrackFileNameEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'trackStartSoundtrackFileName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackStartSoundtrackFileNameGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'trackStartSoundtrackFileName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackStartSoundtrackFileNameLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'trackStartSoundtrackFileName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackStartSoundtrackFileNameBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'trackStartSoundtrackFileName',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackStartSoundtrackFileNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'trackStartSoundtrackFileName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackStartSoundtrackFileNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'trackStartSoundtrackFileName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackStartSoundtrackFileNameContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'trackStartSoundtrackFileName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackStartSoundtrackFileNameMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'trackStartSoundtrackFileName',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackStartSoundtrackFileNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'trackStartSoundtrackFileName',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition>
  trackStartSoundtrackFileNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          property: r'trackStartSoundtrackFileName',
          value: '',
        ),
      );
    });
  }
}

extension QuizDtoQueryObject
    on QueryBuilder<QuizDto, QuizDto, QFilterCondition> {}

extension QuizDtoQueryLinks
    on QueryBuilder<QuizDto, QuizDto, QFilterCondition> {
  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> topics(
    FilterQuery<TopicDto> q,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.link(q, r'topics');
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> topicsLengthEqualTo(
    int length,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'topics', length, true, length, true);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> topicsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'topics', 0, true, 0, true);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> topicsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'topics', 0, false, 999999, true);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> topicsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'topics', 0, true, length, include);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> topicsLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'topics', length, include, 999999, true);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterFilterCondition> topicsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(
        r'topics',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }
}

extension QuizDtoQuerySortBy on QueryBuilder<QuizDto, QuizDto, QSortBy> {
  QueryBuilder<QuizDto, QuizDto, QAfterSortBy> sortByDescription() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'description', Sort.asc);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterSortBy> sortByDescriptionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'description', Sort.desc);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterSortBy> sortByTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.asc);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterSortBy> sortByTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.desc);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterSortBy>
  sortByTrackQuestionSoundtrackFileId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'trackQuestionSoundtrackFileId', Sort.asc);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterSortBy>
  sortByTrackQuestionSoundtrackFileIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'trackQuestionSoundtrackFileId', Sort.desc);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterSortBy>
  sortByTrackQuestionSoundtrackFileName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'trackQuestionSoundtrackFileName', Sort.asc);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterSortBy>
  sortByTrackQuestionSoundtrackFileNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'trackQuestionSoundtrackFileName', Sort.desc);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterSortBy>
  sortByTrackStartSoundtrackFileId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'trackStartSoundtrackFileId', Sort.asc);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterSortBy>
  sortByTrackStartSoundtrackFileIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'trackStartSoundtrackFileId', Sort.desc);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterSortBy>
  sortByTrackStartSoundtrackFileName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'trackStartSoundtrackFileName', Sort.asc);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterSortBy>
  sortByTrackStartSoundtrackFileNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'trackStartSoundtrackFileName', Sort.desc);
    });
  }
}

extension QuizDtoQuerySortThenBy
    on QueryBuilder<QuizDto, QuizDto, QSortThenBy> {
  QueryBuilder<QuizDto, QuizDto, QAfterSortBy> thenByDescription() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'description', Sort.asc);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterSortBy> thenByDescriptionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'description', Sort.desc);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterSortBy> thenByTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.asc);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterSortBy> thenByTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.desc);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterSortBy>
  thenByTrackQuestionSoundtrackFileId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'trackQuestionSoundtrackFileId', Sort.asc);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterSortBy>
  thenByTrackQuestionSoundtrackFileIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'trackQuestionSoundtrackFileId', Sort.desc);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterSortBy>
  thenByTrackQuestionSoundtrackFileName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'trackQuestionSoundtrackFileName', Sort.asc);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterSortBy>
  thenByTrackQuestionSoundtrackFileNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'trackQuestionSoundtrackFileName', Sort.desc);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterSortBy>
  thenByTrackStartSoundtrackFileId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'trackStartSoundtrackFileId', Sort.asc);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterSortBy>
  thenByTrackStartSoundtrackFileIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'trackStartSoundtrackFileId', Sort.desc);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterSortBy>
  thenByTrackStartSoundtrackFileName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'trackStartSoundtrackFileName', Sort.asc);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QAfterSortBy>
  thenByTrackStartSoundtrackFileNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'trackStartSoundtrackFileName', Sort.desc);
    });
  }
}

extension QuizDtoQueryWhereDistinct
    on QueryBuilder<QuizDto, QuizDto, QDistinct> {
  QueryBuilder<QuizDto, QuizDto, QDistinct> distinctByDescription({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'description', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QDistinct> distinctByTitle({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'title', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<QuizDto, QuizDto, QDistinct>
  distinctByTrackQuestionSoundtrackFileId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'trackQuestionSoundtrackFileId',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QDistinct>
  distinctByTrackQuestionSoundtrackFileName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'trackQuestionSoundtrackFileName',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QDistinct>
  distinctByTrackStartSoundtrackFileId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'trackStartSoundtrackFileId',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<QuizDto, QuizDto, QDistinct>
  distinctByTrackStartSoundtrackFileName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'trackStartSoundtrackFileName',
        caseSensitive: caseSensitive,
      );
    });
  }
}

extension QuizDtoQueryProperty
    on QueryBuilder<QuizDto, QuizDto, QQueryProperty> {
  QueryBuilder<QuizDto, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<QuizDto, String, QQueryOperations> descriptionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'description');
    });
  }

  QueryBuilder<QuizDto, String, QQueryOperations> titleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'title');
    });
  }

  QueryBuilder<QuizDto, String?, QQueryOperations>
  trackQuestionSoundtrackFileIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'trackQuestionSoundtrackFileId');
    });
  }

  QueryBuilder<QuizDto, String?, QQueryOperations>
  trackQuestionSoundtrackFileNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'trackQuestionSoundtrackFileName');
    });
  }

  QueryBuilder<QuizDto, String?, QQueryOperations>
  trackStartSoundtrackFileIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'trackStartSoundtrackFileId');
    });
  }

  QueryBuilder<QuizDto, String?, QQueryOperations>
  trackStartSoundtrackFileNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'trackStartSoundtrackFileName');
    });
  }
}
