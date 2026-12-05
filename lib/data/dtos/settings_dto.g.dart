// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_dto.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetSettingsDtoCollection on Isar {
  IsarCollection<SettingsDto> get settingsDtos => this.collection();
}

const SettingsDtoSchema = CollectionSchema(
  name: r'SettingsDto',
  id: -2943621942359096483,
  properties: {
    r'themeMode': PropertySchema(
      id: 0,
      name: r'themeMode',
      type: IsarType.string,
    ),
    r'userLanguageCode': PropertySchema(
      id: 1,
      name: r'userLanguageCode',
      type: IsarType.string,
    ),
    r'userThemeSeedColorValue': PropertySchema(
      id: 2,
      name: r'userThemeSeedColorValue',
      type: IsarType.long,
    ),
    r'zAutoStartProjector': PropertySchema(
      id: 3,
      name: r'zAutoStartProjector',
      type: IsarType.bool,
    ),
    r'zzQuestionSoundtrackMaxDurationSeconds': PropertySchema(
      id: 4,
      name: r'zzQuestionSoundtrackMaxDurationSeconds',
      type: IsarType.long,
    ),
    r'zzStartSoundtrackMaxDurationSeconds': PropertySchema(
      id: 5,
      name: r'zzStartSoundtrackMaxDurationSeconds',
      type: IsarType.long,
    ),
    r'zzzEndSoundtrackMaxDurationSeconds': PropertySchema(
      id: 6,
      name: r'zzzEndSoundtrackMaxDurationSeconds',
      type: IsarType.long,
    ),
    r'zzzzSoundtrackFadeOutDurationSeconds': PropertySchema(
      id: 7,
      name: r'zzzzSoundtrackFadeOutDurationSeconds',
      type: IsarType.long,
    ),
    r'zzzzzPresentationStyleJson': PropertySchema(
      id: 8,
      name: r'zzzzzPresentationStyleJson',
      type: IsarType.string,
    ),
    r'zzzzzzPresenterShortcutsJson': PropertySchema(
      id: 9,
      name: r'zzzzzzPresenterShortcutsJson',
      type: IsarType.string,
    ),
    r'zzzzzzzPresentationMode': PropertySchema(
      id: 10,
      name: r'zzzzzzzPresentationMode',
      type: IsarType.string,
    ),
  },

  estimateSize: _settingsDtoEstimateSize,
  serialize: _settingsDtoSerialize,
  deserialize: _settingsDtoDeserialize,
  deserializeProp: _settingsDtoDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},

  getId: _settingsDtoGetId,
  getLinks: _settingsDtoGetLinks,
  attach: _settingsDtoAttach,
  version: '3.3.0',
);

int _settingsDtoEstimateSize(
  SettingsDto object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.themeMode.length * 3;
  {
    final value = object.userLanguageCode;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.zzzzzPresentationStyleJson;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.zzzzzzPresenterShortcutsJson;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.zzzzzzzPresentationMode;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _settingsDtoSerialize(
  SettingsDto object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.themeMode);
  writer.writeString(offsets[1], object.userLanguageCode);
  writer.writeLong(offsets[2], object.userThemeSeedColorValue);
  writer.writeBool(offsets[3], object.zAutoStartProjector);
  writer.writeLong(offsets[4], object.zzQuestionSoundtrackMaxDurationSeconds);
  writer.writeLong(offsets[5], object.zzStartSoundtrackMaxDurationSeconds);
  writer.writeLong(offsets[6], object.zzzEndSoundtrackMaxDurationSeconds);
  writer.writeLong(offsets[7], object.zzzzSoundtrackFadeOutDurationSeconds);
  writer.writeString(offsets[8], object.zzzzzPresentationStyleJson);
  writer.writeString(offsets[9], object.zzzzzzPresenterShortcutsJson);
  writer.writeString(offsets[10], object.zzzzzzzPresentationMode);
}

SettingsDto _settingsDtoDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = SettingsDto();
  object.id = id;
  object.themeMode = reader.readString(offsets[0]);
  object.userLanguageCode = reader.readStringOrNull(offsets[1]);
  object.userThemeSeedColorValue = reader.readLongOrNull(offsets[2]);
  object.zAutoStartProjector = reader.readBoolOrNull(offsets[3]);
  object.zzQuestionSoundtrackMaxDurationSeconds = reader.readLongOrNull(
    offsets[4],
  );
  object.zzStartSoundtrackMaxDurationSeconds = reader.readLongOrNull(
    offsets[5],
  );
  object.zzzEndSoundtrackMaxDurationSeconds = reader.readLongOrNull(offsets[6]);
  object.zzzzSoundtrackFadeOutDurationSeconds = reader.readLongOrNull(
    offsets[7],
  );
  object.zzzzzPresentationStyleJson = reader.readStringOrNull(offsets[8]);
  object.zzzzzzPresenterShortcutsJson = reader.readStringOrNull(offsets[9]);
  object.zzzzzzzPresentationMode = reader.readStringOrNull(offsets[10]);
  return object;
}

P _settingsDtoDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readLongOrNull(offset)) as P;
    case 3:
      return (reader.readBoolOrNull(offset)) as P;
    case 4:
      return (reader.readLongOrNull(offset)) as P;
    case 5:
      return (reader.readLongOrNull(offset)) as P;
    case 6:
      return (reader.readLongOrNull(offset)) as P;
    case 7:
      return (reader.readLongOrNull(offset)) as P;
    case 8:
      return (reader.readStringOrNull(offset)) as P;
    case 9:
      return (reader.readStringOrNull(offset)) as P;
    case 10:
      return (reader.readStringOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _settingsDtoGetId(SettingsDto object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _settingsDtoGetLinks(SettingsDto object) {
  return [];
}

void _settingsDtoAttach(
  IsarCollection<dynamic> col,
  Id id,
  SettingsDto object,
) {
  object.id = id;
}

extension SettingsDtoQueryWhereSort
    on QueryBuilder<SettingsDto, SettingsDto, QWhere> {
  QueryBuilder<SettingsDto, SettingsDto, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension SettingsDtoQueryWhere
    on QueryBuilder<SettingsDto, SettingsDto, QWhereClause> {
  QueryBuilder<SettingsDto, SettingsDto, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterWhereClause> idNotEqualTo(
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

  QueryBuilder<SettingsDto, SettingsDto, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterWhereClause> idBetween(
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

extension SettingsDtoQueryFilter
    on QueryBuilder<SettingsDto, SettingsDto, QFilterCondition> {
  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition> idEqualTo(
    Id value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition> idBetween(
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

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  themeModeEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'themeMode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  themeModeGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'themeMode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  themeModeLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'themeMode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  themeModeBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'themeMode',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  themeModeStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'themeMode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  themeModeEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'themeMode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  themeModeContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'themeMode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  themeModeMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'themeMode',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  themeModeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'themeMode', value: ''),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  themeModeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'themeMode', value: ''),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  userLanguageCodeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'userLanguageCode'),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  userLanguageCodeIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'userLanguageCode'),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  userLanguageCodeEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'userLanguageCode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  userLanguageCodeGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'userLanguageCode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  userLanguageCodeLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'userLanguageCode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  userLanguageCodeBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'userLanguageCode',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  userLanguageCodeStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'userLanguageCode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  userLanguageCodeEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'userLanguageCode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  userLanguageCodeContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'userLanguageCode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  userLanguageCodeMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'userLanguageCode',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  userLanguageCodeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'userLanguageCode', value: ''),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  userLanguageCodeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'userLanguageCode', value: ''),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  userThemeSeedColorValueIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'userThemeSeedColorValue'),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  userThemeSeedColorValueIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'userThemeSeedColorValue'),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  userThemeSeedColorValueEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'userThemeSeedColorValue',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  userThemeSeedColorValueGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'userThemeSeedColorValue',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  userThemeSeedColorValueLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'userThemeSeedColorValue',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  userThemeSeedColorValueBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'userThemeSeedColorValue',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zAutoStartProjectorIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'zAutoStartProjector'),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zAutoStartProjectorIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'zAutoStartProjector'),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zAutoStartProjectorEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'zAutoStartProjector', value: value),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzQuestionSoundtrackMaxDurationSecondsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(
          property: r'zzQuestionSoundtrackMaxDurationSeconds',
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzQuestionSoundtrackMaxDurationSecondsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(
          property: r'zzQuestionSoundtrackMaxDurationSeconds',
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzQuestionSoundtrackMaxDurationSecondsEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'zzQuestionSoundtrackMaxDurationSeconds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzQuestionSoundtrackMaxDurationSecondsGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'zzQuestionSoundtrackMaxDurationSeconds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzQuestionSoundtrackMaxDurationSecondsLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'zzQuestionSoundtrackMaxDurationSeconds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzQuestionSoundtrackMaxDurationSecondsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'zzQuestionSoundtrackMaxDurationSeconds',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzStartSoundtrackMaxDurationSecondsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(
          property: r'zzStartSoundtrackMaxDurationSeconds',
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzStartSoundtrackMaxDurationSecondsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(
          property: r'zzStartSoundtrackMaxDurationSeconds',
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzStartSoundtrackMaxDurationSecondsEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'zzStartSoundtrackMaxDurationSeconds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzStartSoundtrackMaxDurationSecondsGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'zzStartSoundtrackMaxDurationSeconds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzStartSoundtrackMaxDurationSecondsLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'zzStartSoundtrackMaxDurationSeconds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzStartSoundtrackMaxDurationSecondsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'zzStartSoundtrackMaxDurationSeconds',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzEndSoundtrackMaxDurationSecondsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(
          property: r'zzzEndSoundtrackMaxDurationSeconds',
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzEndSoundtrackMaxDurationSecondsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(
          property: r'zzzEndSoundtrackMaxDurationSeconds',
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzEndSoundtrackMaxDurationSecondsEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'zzzEndSoundtrackMaxDurationSeconds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzEndSoundtrackMaxDurationSecondsGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'zzzEndSoundtrackMaxDurationSeconds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzEndSoundtrackMaxDurationSecondsLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'zzzEndSoundtrackMaxDurationSeconds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzEndSoundtrackMaxDurationSecondsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'zzzEndSoundtrackMaxDurationSeconds',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzSoundtrackFadeOutDurationSecondsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(
          property: r'zzzzSoundtrackFadeOutDurationSeconds',
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzSoundtrackFadeOutDurationSecondsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(
          property: r'zzzzSoundtrackFadeOutDurationSeconds',
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzSoundtrackFadeOutDurationSecondsEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'zzzzSoundtrackFadeOutDurationSeconds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzSoundtrackFadeOutDurationSecondsGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'zzzzSoundtrackFadeOutDurationSeconds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzSoundtrackFadeOutDurationSecondsLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'zzzzSoundtrackFadeOutDurationSeconds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzSoundtrackFadeOutDurationSecondsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'zzzzSoundtrackFadeOutDurationSeconds',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzPresentationStyleJsonIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'zzzzzPresentationStyleJson'),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzPresentationStyleJsonIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(
          property: r'zzzzzPresentationStyleJson',
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzPresentationStyleJsonEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'zzzzzPresentationStyleJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzPresentationStyleJsonGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'zzzzzPresentationStyleJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzPresentationStyleJsonLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'zzzzzPresentationStyleJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzPresentationStyleJsonBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'zzzzzPresentationStyleJson',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzPresentationStyleJsonStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'zzzzzPresentationStyleJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzPresentationStyleJsonEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'zzzzzPresentationStyleJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzPresentationStyleJsonContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'zzzzzPresentationStyleJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzPresentationStyleJsonMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'zzzzzPresentationStyleJson',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzPresentationStyleJsonIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'zzzzzPresentationStyleJson',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzPresentationStyleJsonIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          property: r'zzzzzPresentationStyleJson',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzzPresenterShortcutsJsonIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'zzzzzzPresenterShortcutsJson'),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzzPresenterShortcutsJsonIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(
          property: r'zzzzzzPresenterShortcutsJson',
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzzPresenterShortcutsJsonEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'zzzzzzPresenterShortcutsJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzzPresenterShortcutsJsonGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'zzzzzzPresenterShortcutsJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzzPresenterShortcutsJsonLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'zzzzzzPresenterShortcutsJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzzPresenterShortcutsJsonBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'zzzzzzPresenterShortcutsJson',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzzPresenterShortcutsJsonStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'zzzzzzPresenterShortcutsJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzzPresenterShortcutsJsonEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'zzzzzzPresenterShortcutsJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzzPresenterShortcutsJsonContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'zzzzzzPresenterShortcutsJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzzPresenterShortcutsJsonMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'zzzzzzPresenterShortcutsJson',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzzPresenterShortcutsJsonIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'zzzzzzPresenterShortcutsJson',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzzPresenterShortcutsJsonIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          property: r'zzzzzzPresenterShortcutsJson',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzzzPresentationModeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'zzzzzzzPresentationMode'),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzzzPresentationModeIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'zzzzzzzPresentationMode'),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzzzPresentationModeEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'zzzzzzzPresentationMode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzzzPresentationModeGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'zzzzzzzPresentationMode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzzzPresentationModeLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'zzzzzzzPresentationMode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzzzPresentationModeBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'zzzzzzzPresentationMode',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzzzPresentationModeStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'zzzzzzzPresentationMode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzzzPresentationModeEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'zzzzzzzPresentationMode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzzzPresentationModeContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'zzzzzzzPresentationMode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzzzPresentationModeMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'zzzzzzzPresentationMode',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzzzPresentationModeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'zzzzzzzPresentationMode',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterFilterCondition>
  zzzzzzzPresentationModeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          property: r'zzzzzzzPresentationMode',
          value: '',
        ),
      );
    });
  }
}

extension SettingsDtoQueryObject
    on QueryBuilder<SettingsDto, SettingsDto, QFilterCondition> {}

extension SettingsDtoQueryLinks
    on QueryBuilder<SettingsDto, SettingsDto, QFilterCondition> {}

extension SettingsDtoQuerySortBy
    on QueryBuilder<SettingsDto, SettingsDto, QSortBy> {
  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy> sortByThemeMode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'themeMode', Sort.asc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy> sortByThemeModeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'themeMode', Sort.desc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  sortByUserLanguageCode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userLanguageCode', Sort.asc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  sortByUserLanguageCodeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userLanguageCode', Sort.desc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  sortByUserThemeSeedColorValue() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userThemeSeedColorValue', Sort.asc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  sortByUserThemeSeedColorValueDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userThemeSeedColorValue', Sort.desc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  sortByZAutoStartProjector() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zAutoStartProjector', Sort.asc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  sortByZAutoStartProjectorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zAutoStartProjector', Sort.desc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  sortByZzQuestionSoundtrackMaxDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        r'zzQuestionSoundtrackMaxDurationSeconds',
        Sort.asc,
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  sortByZzQuestionSoundtrackMaxDurationSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        r'zzQuestionSoundtrackMaxDurationSeconds',
        Sort.desc,
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  sortByZzStartSoundtrackMaxDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zzStartSoundtrackMaxDurationSeconds', Sort.asc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  sortByZzStartSoundtrackMaxDurationSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zzStartSoundtrackMaxDurationSeconds', Sort.desc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  sortByZzzEndSoundtrackMaxDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zzzEndSoundtrackMaxDurationSeconds', Sort.asc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  sortByZzzEndSoundtrackMaxDurationSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zzzEndSoundtrackMaxDurationSeconds', Sort.desc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  sortByZzzzSoundtrackFadeOutDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zzzzSoundtrackFadeOutDurationSeconds', Sort.asc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  sortByZzzzSoundtrackFadeOutDurationSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        r'zzzzSoundtrackFadeOutDurationSeconds',
        Sort.desc,
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  sortByZzzzzPresentationStyleJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zzzzzPresentationStyleJson', Sort.asc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  sortByZzzzzPresentationStyleJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zzzzzPresentationStyleJson', Sort.desc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  sortByZzzzzzPresenterShortcutsJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zzzzzzPresenterShortcutsJson', Sort.asc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  sortByZzzzzzPresenterShortcutsJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zzzzzzPresenterShortcutsJson', Sort.desc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  sortByZzzzzzzPresentationMode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zzzzzzzPresentationMode', Sort.asc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  sortByZzzzzzzPresentationModeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zzzzzzzPresentationMode', Sort.desc);
    });
  }
}

extension SettingsDtoQuerySortThenBy
    on QueryBuilder<SettingsDto, SettingsDto, QSortThenBy> {
  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy> thenByThemeMode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'themeMode', Sort.asc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy> thenByThemeModeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'themeMode', Sort.desc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  thenByUserLanguageCode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userLanguageCode', Sort.asc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  thenByUserLanguageCodeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userLanguageCode', Sort.desc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  thenByUserThemeSeedColorValue() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userThemeSeedColorValue', Sort.asc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  thenByUserThemeSeedColorValueDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userThemeSeedColorValue', Sort.desc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  thenByZAutoStartProjector() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zAutoStartProjector', Sort.asc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  thenByZAutoStartProjectorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zAutoStartProjector', Sort.desc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  thenByZzQuestionSoundtrackMaxDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        r'zzQuestionSoundtrackMaxDurationSeconds',
        Sort.asc,
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  thenByZzQuestionSoundtrackMaxDurationSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        r'zzQuestionSoundtrackMaxDurationSeconds',
        Sort.desc,
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  thenByZzStartSoundtrackMaxDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zzStartSoundtrackMaxDurationSeconds', Sort.asc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  thenByZzStartSoundtrackMaxDurationSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zzStartSoundtrackMaxDurationSeconds', Sort.desc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  thenByZzzEndSoundtrackMaxDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zzzEndSoundtrackMaxDurationSeconds', Sort.asc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  thenByZzzEndSoundtrackMaxDurationSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zzzEndSoundtrackMaxDurationSeconds', Sort.desc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  thenByZzzzSoundtrackFadeOutDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zzzzSoundtrackFadeOutDurationSeconds', Sort.asc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  thenByZzzzSoundtrackFadeOutDurationSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        r'zzzzSoundtrackFadeOutDurationSeconds',
        Sort.desc,
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  thenByZzzzzPresentationStyleJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zzzzzPresentationStyleJson', Sort.asc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  thenByZzzzzPresentationStyleJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zzzzzPresentationStyleJson', Sort.desc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  thenByZzzzzzPresenterShortcutsJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zzzzzzPresenterShortcutsJson', Sort.asc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  thenByZzzzzzPresenterShortcutsJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zzzzzzPresenterShortcutsJson', Sort.desc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  thenByZzzzzzzPresentationMode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zzzzzzzPresentationMode', Sort.asc);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QAfterSortBy>
  thenByZzzzzzzPresentationModeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zzzzzzzPresentationMode', Sort.desc);
    });
  }
}

extension SettingsDtoQueryWhereDistinct
    on QueryBuilder<SettingsDto, SettingsDto, QDistinct> {
  QueryBuilder<SettingsDto, SettingsDto, QDistinct> distinctByThemeMode({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'themeMode', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QDistinct> distinctByUserLanguageCode({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'userLanguageCode',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QDistinct>
  distinctByUserThemeSeedColorValue() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'userThemeSeedColorValue');
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QDistinct>
  distinctByZAutoStartProjector() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'zAutoStartProjector');
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QDistinct>
  distinctByZzQuestionSoundtrackMaxDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'zzQuestionSoundtrackMaxDurationSeconds');
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QDistinct>
  distinctByZzStartSoundtrackMaxDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'zzStartSoundtrackMaxDurationSeconds');
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QDistinct>
  distinctByZzzEndSoundtrackMaxDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'zzzEndSoundtrackMaxDurationSeconds');
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QDistinct>
  distinctByZzzzSoundtrackFadeOutDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'zzzzSoundtrackFadeOutDurationSeconds');
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QDistinct>
  distinctByZzzzzPresentationStyleJson({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'zzzzzPresentationStyleJson',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QDistinct>
  distinctByZzzzzzPresenterShortcutsJson({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'zzzzzzPresenterShortcutsJson',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<SettingsDto, SettingsDto, QDistinct>
  distinctByZzzzzzzPresentationMode({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'zzzzzzzPresentationMode',
        caseSensitive: caseSensitive,
      );
    });
  }
}

extension SettingsDtoQueryProperty
    on QueryBuilder<SettingsDto, SettingsDto, QQueryProperty> {
  QueryBuilder<SettingsDto, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<SettingsDto, String, QQueryOperations> themeModeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'themeMode');
    });
  }

  QueryBuilder<SettingsDto, String?, QQueryOperations>
  userLanguageCodeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'userLanguageCode');
    });
  }

  QueryBuilder<SettingsDto, int?, QQueryOperations>
  userThemeSeedColorValueProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'userThemeSeedColorValue');
    });
  }

  QueryBuilder<SettingsDto, bool?, QQueryOperations>
  zAutoStartProjectorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'zAutoStartProjector');
    });
  }

  QueryBuilder<SettingsDto, int?, QQueryOperations>
  zzQuestionSoundtrackMaxDurationSecondsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'zzQuestionSoundtrackMaxDurationSeconds');
    });
  }

  QueryBuilder<SettingsDto, int?, QQueryOperations>
  zzStartSoundtrackMaxDurationSecondsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'zzStartSoundtrackMaxDurationSeconds');
    });
  }

  QueryBuilder<SettingsDto, int?, QQueryOperations>
  zzzEndSoundtrackMaxDurationSecondsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'zzzEndSoundtrackMaxDurationSeconds');
    });
  }

  QueryBuilder<SettingsDto, int?, QQueryOperations>
  zzzzSoundtrackFadeOutDurationSecondsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'zzzzSoundtrackFadeOutDurationSeconds');
    });
  }

  QueryBuilder<SettingsDto, String?, QQueryOperations>
  zzzzzPresentationStyleJsonProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'zzzzzPresentationStyleJson');
    });
  }

  QueryBuilder<SettingsDto, String?, QQueryOperations>
  zzzzzzPresenterShortcutsJsonProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'zzzzzzPresenterShortcutsJson');
    });
  }

  QueryBuilder<SettingsDto, String?, QQueryOperations>
  zzzzzzzPresentationModeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'zzzzzzzPresentationMode');
    });
  }
}
