// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'topic_metadata_dto.dart';

// **************************************************************************
// IsarEmbeddedGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

const TopicMetadataDtoSchema = Schema(
  name: r'TopicMetadataDto',
  id: 3438325469321112505,
  properties: {
    r'easyQuestionMetadata': PropertySchema(
      id: 0,
      name: r'easyQuestionMetadata',
      type: IsarType.string,
    ),
    r'hardQuestionMetadata': PropertySchema(
      id: 1,
      name: r'hardQuestionMetadata',
      type: IsarType.string,
    ),
  },

  estimateSize: _topicMetadataDtoEstimateSize,
  serialize: _topicMetadataDtoSerialize,
  deserialize: _topicMetadataDtoDeserialize,
  deserializeProp: _topicMetadataDtoDeserializeProp,
);

int _topicMetadataDtoEstimateSize(
  TopicMetadataDto object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.easyQuestionMetadata.length * 3;
  bytesCount += 3 + object.hardQuestionMetadata.length * 3;
  return bytesCount;
}

void _topicMetadataDtoSerialize(
  TopicMetadataDto object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.easyQuestionMetadata);
  writer.writeString(offsets[1], object.hardQuestionMetadata);
}

TopicMetadataDto _topicMetadataDtoDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = TopicMetadataDto();
  object.easyQuestionMetadata = reader.readString(offsets[0]);
  object.hardQuestionMetadata = reader.readString(offsets[1]);
  return object;
}

P _topicMetadataDtoDeserializeProp<P>(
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
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension TopicMetadataDtoQueryFilter
    on QueryBuilder<TopicMetadataDto, TopicMetadataDto, QFilterCondition> {
  QueryBuilder<TopicMetadataDto, TopicMetadataDto, QAfterFilterCondition>
  easyQuestionMetadataEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'easyQuestionMetadata',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TopicMetadataDto, TopicMetadataDto, QAfterFilterCondition>
  easyQuestionMetadataGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'easyQuestionMetadata',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TopicMetadataDto, TopicMetadataDto, QAfterFilterCondition>
  easyQuestionMetadataLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'easyQuestionMetadata',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TopicMetadataDto, TopicMetadataDto, QAfterFilterCondition>
  easyQuestionMetadataBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'easyQuestionMetadata',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TopicMetadataDto, TopicMetadataDto, QAfterFilterCondition>
  easyQuestionMetadataStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'easyQuestionMetadata',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TopicMetadataDto, TopicMetadataDto, QAfterFilterCondition>
  easyQuestionMetadataEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'easyQuestionMetadata',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TopicMetadataDto, TopicMetadataDto, QAfterFilterCondition>
  easyQuestionMetadataContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'easyQuestionMetadata',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TopicMetadataDto, TopicMetadataDto, QAfterFilterCondition>
  easyQuestionMetadataMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'easyQuestionMetadata',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TopicMetadataDto, TopicMetadataDto, QAfterFilterCondition>
  easyQuestionMetadataIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'easyQuestionMetadata', value: ''),
      );
    });
  }

  QueryBuilder<TopicMetadataDto, TopicMetadataDto, QAfterFilterCondition>
  easyQuestionMetadataIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          property: r'easyQuestionMetadata',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<TopicMetadataDto, TopicMetadataDto, QAfterFilterCondition>
  hardQuestionMetadataEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'hardQuestionMetadata',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TopicMetadataDto, TopicMetadataDto, QAfterFilterCondition>
  hardQuestionMetadataGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'hardQuestionMetadata',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TopicMetadataDto, TopicMetadataDto, QAfterFilterCondition>
  hardQuestionMetadataLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'hardQuestionMetadata',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TopicMetadataDto, TopicMetadataDto, QAfterFilterCondition>
  hardQuestionMetadataBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'hardQuestionMetadata',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TopicMetadataDto, TopicMetadataDto, QAfterFilterCondition>
  hardQuestionMetadataStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'hardQuestionMetadata',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TopicMetadataDto, TopicMetadataDto, QAfterFilterCondition>
  hardQuestionMetadataEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'hardQuestionMetadata',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TopicMetadataDto, TopicMetadataDto, QAfterFilterCondition>
  hardQuestionMetadataContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'hardQuestionMetadata',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TopicMetadataDto, TopicMetadataDto, QAfterFilterCondition>
  hardQuestionMetadataMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'hardQuestionMetadata',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<TopicMetadataDto, TopicMetadataDto, QAfterFilterCondition>
  hardQuestionMetadataIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'hardQuestionMetadata', value: ''),
      );
    });
  }

  QueryBuilder<TopicMetadataDto, TopicMetadataDto, QAfterFilterCondition>
  hardQuestionMetadataIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          property: r'hardQuestionMetadata',
          value: '',
        ),
      );
    });
  }
}

extension TopicMetadataDtoQueryObject
    on QueryBuilder<TopicMetadataDto, TopicMetadataDto, QFilterCondition> {}
