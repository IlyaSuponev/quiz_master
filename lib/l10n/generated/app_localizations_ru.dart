// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'QuizMaster';

  @override
  String get about => 'О программе';

  @override
  String get aboutDeveloper => 'Разработчик: Илья Супонев';

  @override
  String get appCopyright => '© 2026 Илья Супонев';

  @override
  String get presentationAppearance => 'Оформление презентации';

  @override
  String get presentationAppearanceDescription =>
      'Общие параметры внешнего вида окна проектора. Изменения применятся при следующем запуске проектора.';

  @override
  String get presentationPresets => 'Пресеты';

  @override
  String get applyPresentationPreset => 'Применить пресет';

  @override
  String get presentationPresetDefault => 'По умолчанию';

  @override
  String get presentationPresetClassic => 'Классический';

  @override
  String get presentationPresetHighContrast => 'Высокая контрастность';

  @override
  String get presentationColors => 'Цвета';

  @override
  String get presentationBackgroundColor => 'Фон проектора';

  @override
  String get presentationCardColor => 'Фон карточек';

  @override
  String get presentationCardTextColor => 'Текст карточек';

  @override
  String get presentationCardBorderColor => 'Граница карточек';

  @override
  String get presentationTextColor => 'Основной текст';

  @override
  String get presentationSecondaryTextColor => 'Вторичный текст';

  @override
  String get presentationAccentColor => 'Акцентный цвет';

  @override
  String get presentationEasyStatusColor => 'Цвет простого вопроса';

  @override
  String get presentationHardStatusColor => 'Цвет сложного вопроса';

  @override
  String get presentationCompletedStatusColor => 'Цвет отвеченного вопроса';

  @override
  String get presentationSeedColor => 'Основной цвет палитры';

  @override
  String get presentationTypography => 'Типографика';

  @override
  String get presentationFontFamily => 'Семейство шрифта';

  @override
  String get presentationFontSystem => 'Системный';

  @override
  String get presentationFontSerif => 'С засечками';

  @override
  String get presentationFontMonospace => 'Моноширинный';

  @override
  String get presentationTitleScale => 'Размер названия викторины';

  @override
  String get presentationTopicTitleScale => 'Размер названия темы и статуса';

  @override
  String get presentationQuestionScale => 'Размер текста вопроса';

  @override
  String get presentationScoreScale => 'Размер счёта и подписей';

  @override
  String get presentationCardsAndLayout => 'Карточки и раскладка';

  @override
  String get presentationCardCornerRadius => 'Скругление углов карточек';

  @override
  String get presentationCardElevation => 'Тень карточек';

  @override
  String get presentationCardPadding => 'Внутренние отступы карточек';

  @override
  String get presentationLayoutSpacing => 'Интервалы раскладки';

  @override
  String get presentationStylePreview => 'Предпросмотр';

  @override
  String get presentationPreviewTopics => 'Темы';

  @override
  String get presentationPreviewQuestion => 'Вопрос';

  @override
  String get presentationPreviewWinners => 'Результат';

  @override
  String get presentationPreviewQuizTitle => 'Пример викторины';

  @override
  String get presentationPreviewTopicTitle => 'Наука и открытия';

  @override
  String get presentationPreviewQuestionText => 'Почему Луна светится ночью?';

  @override
  String get presentationPreviewTeam => 'Комета';

  @override
  String get presentationRestoreColor => 'Вернуть цвет темы по умолчанию';

  @override
  String get settings => 'Настройки';

  @override
  String get appearance => 'Внешний вид';

  @override
  String get systemDefault => 'Как в системе';

  @override
  String get followDeviceAppearance => 'Использовать тему устройства';

  @override
  String get lightTheme => 'Светлая';

  @override
  String get darkTheme => 'Тёмная';

  @override
  String get language => 'Язык';

  @override
  String get themeSeedColor => 'Цвет-семя темы';

  @override
  String get autoStartProjector => 'Автоматически запускать презентацию';

  @override
  String get autoStartProjectorDescription =>
      'Открывать выбранный тип презентации при запуске игры';

  @override
  String get systemSettings => 'Системные настройки';

  @override
  String get gameSettings => 'Игровые настройки';

  @override
  String get presentationModeLabel => 'Тип презентации';

  @override
  String get presentationModeSeparateWindow => 'Отдельное окно';

  @override
  String get presentationModeWebsite => 'Сайт с подключением по ссылке';

  @override
  String get websitePresentationTitle => 'Презентация на сайте';

  @override
  String get websiteServerFailed => 'Не удалось запустить сайт презентации';

  @override
  String get websiteLinkReady => 'Сайт презентации запущен';

  @override
  String get websitePresentationInstructions =>
      'Скопируйте ссылку и отправьте её игрокам. Откройте её в браузере телефона или компьютера.';

  @override
  String get websiteNoAddress =>
      'Не удалось найти адрес локальной сети. Проверьте подключение к сети и попробуйте снова.';

  @override
  String get websiteCopyLink => 'Копировать ссылку';

  @override
  String get websiteQrInstruction =>
      'Или отсканируйте QR-код рядом с нужной ссылкой, чтобы открыть сайт на телефоне.';

  @override
  String get websiteQrCodeLabel => 'QR-код ссылки на презентацию';

  @override
  String get websiteLinkCopied => 'Ссылка скопирована';

  @override
  String get websiteSameNetworkHint =>
      'Устройства должны быть подключены к одной сети. Гостевой Wi-Fi или настройки роутера могут запрещать связь между устройствами.';

  @override
  String get presentationLinkOn => 'Сайт запущен';

  @override
  String get presentationLinkOff => 'Запустить сайт';

  @override
  String get startSoundtrackMaxDuration => 'Максимальное время звука начала';

  @override
  String get questionSoundtrackMaxDuration =>
      'Максимальное время звука выбора вопроса';

  @override
  String get endSoundtrackMaxDuration =>
      'Максимальная длительность финального звука';

  @override
  String get soundtrackFadeOutDuration => 'Длительность затухания треков';

  @override
  String get noFade => 'Без затухания';

  @override
  String get noDurationLimit => 'Без ограничений';

  @override
  String soundtrackDurationSeconds(int seconds) {
    return '$seconds сек.';
  }

  @override
  String get chooseThemeSeedColor => 'Выберите цвет-семя темы';

  @override
  String get systemLanguage => 'Как в системе';

  @override
  String get englishLanguage => 'Английский';

  @override
  String get russianLanguage => 'Русский';

  @override
  String couldNotSaveSettings(Object error) {
    return 'Не удалось сохранить настройки: $error';
  }

  @override
  String get quizList => 'Список викторин';

  @override
  String get search => 'Поиск по названию, тексту или ответу';

  @override
  String get clearSearch => 'Очистить поиск';

  @override
  String get noSearchResults => 'По заданным условиям ничего не найдено.';

  @override
  String get filters => 'Фильтры';

  @override
  String get allItems => 'Все';

  @override
  String get possibleCopiesFilter => 'Возможные копии';

  @override
  String get withMediaFilter => 'С медиа';

  @override
  String get withoutMediaFilter => 'Без медиа';

  @override
  String get importQuizzes => 'Импортировать викторины';

  @override
  String get exportQuizzes => 'Экспортировать викторины';

  @override
  String get selectQuizzesToExport => 'Выберите викторины для экспорта';

  @override
  String get selectAll => 'Выбрать всё';

  @override
  String get importComplete => 'Импорт завершён';

  @override
  String get importInProgress => 'Импорт викторин…';

  @override
  String get cancellingImport => 'Отмена…';

  @override
  String get importCancelled =>
      'Импорт отменён. Уже завершённые пакеты сохранены, а обрабатывавшийся пакет отменён.';

  @override
  String get reviewImport => 'Проверка импорта';

  @override
  String get importPreviewHint =>
      'Выберите викторины для импорта. Совпадения названий или текстов — это предупреждения, а не доказательство дубликата.';

  @override
  String importPreviewCounts(
    int topics,
    int questions,
    int images,
    int videos,
    int audio,
  ) {
    return 'Темы: $topics; вопросы: $questions; изображения: $images; видео: $videos; аудио: $audio';
  }

  @override
  String get importSelectedQuizzes => 'Импортировать выбранное';

  @override
  String get noImportableQuizzes =>
      'В выбранных файлах не найдено викторин для импорта.';

  @override
  String get close => 'Закрыть';

  @override
  String exportedQuizCount(int count) {
    return 'Викторин сохранено: $count';
  }

  @override
  String transferError(Object error) {
    return 'Ошибка переноса данных: $error';
  }

  @override
  String get missingMediaExportTitle => 'Медиафайлы недоступны';

  @override
  String get missingMediaExportMessage =>
      'Некоторые медиафайлы отсутствуют. Продолжить экспорт без этих вложений? Исходные викторины не изменятся.';

  @override
  String get exportWithoutMissingMedia => 'Экспортировать без медиафайлов';

  @override
  String exportedQuizCountWithMissingMedia(int count, int missing) {
    return 'Викторин сохранено: $count; недоступных вложений пропущено: $missing';
  }

  @override
  String importSummary(int imported, int skipped) {
    return 'Добавлено викторин: $imported; точных дублей пропущено: $skipped';
  }

  @override
  String possibleConflicts(int count) {
    return 'Совпадения для проверки: $count';
  }

  @override
  String importErrors(Object errors) {
    return 'Ошибки импорта: $errors';
  }

  @override
  String possibleCopyBadge(int count) {
    return 'Возможная копия ($count)';
  }

  @override
  String get comparePossibleCopies => 'Сравнить возможные копии';

  @override
  String get possibleCopyStillExists =>
      'Совпадение по названию или тексту осталось. Предупреждение о возможной копии сохраняется.';

  @override
  String get possibleCopyResolved =>
      'Названия или тексты различаются. Предупреждение о возможной копии снято.';

  @override
  String get valuesDiffer => 'Различается';

  @override
  String get identicalQuestionsMerged =>
      'Одинаковые вопросы объединены в один общий вопрос.';

  @override
  String get firstCopy => 'Первый вариант';

  @override
  String get secondCopy => 'Второй вариант';

  @override
  String get editFirstCopy => 'Изменить первый';

  @override
  String get editSecondCopy => 'Изменить второй';

  @override
  String get topicsAndQuestions => 'Темы и вопросы';

  @override
  String get questionMediaLabel => 'Медиа-вложение';

  @override
  String get noTopicsForComparison => 'Тем нет';

  @override
  String get topicList => 'Список тем';

  @override
  String get questionList => 'Список вопросов';

  @override
  String get addQuiz => 'Добавить викторину';

  @override
  String get addTopic => 'Добавить тему';

  @override
  String get addQuestion => 'Добавить вопрос';

  @override
  String gameStartError(Object error) {
    return 'Не удалось начать игру: $error';
  }

  @override
  String get addNewQuestion => 'Создать вопрос';

  @override
  String get addNewTopic => 'Создать тему';

  @override
  String get chooseQuestion => 'Выбрать вопрос';

  @override
  String get chooseTopic => 'Выбрать тему';

  @override
  String get chooseFromPool => 'Выбрать из списка';

  @override
  String get titleOfTopic => 'Название темы';

  @override
  String get descriptionOfTopic => 'Описание темы';

  @override
  String get easyQuestion => 'Простой вопрос';

  @override
  String get hardQuestion => 'Сложный вопрос';

  @override
  String get questionIsNotChosen => 'Вопрос не выбран';

  @override
  String get chooseQuestionButton => 'Выбрать вопрос';

  @override
  String get titleOfQuiz => 'Название викторины';

  @override
  String get descriptionOfQuiz => 'Описание викторины';

  @override
  String get attachedTopics => 'Добавленные темы:';

  @override
  String get noTopicsAttached =>
      'Темы ещё не добавлены. Выберите тему из списка или создайте новую.';

  @override
  String get titleOfQuestion => 'Текст вопроса';

  @override
  String get answerOfQuestion => 'Ответ на вопрос';

  @override
  String get attachImage => 'Добавить изображение';

  @override
  String get attachVideo => 'Добавить видео';

  @override
  String get attachAudio => 'Добавить аудио';

  @override
  String get startSound => 'Звук начала';

  @override
  String get questionSound => 'Звук выбора вопроса';

  @override
  String get winnerSound => 'Звук победителя';

  @override
  String get drawSound => 'Звук ничьей';

  @override
  String get createMusicPattern => 'Создать или изменить паттерн';

  @override
  String get musicSampleLibrary => 'Музыкальные семплы';

  @override
  String get musicSamplesLoadError =>
      'Не удалось загрузить библиотеку семплов.';

  @override
  String get musicSampleLibraryEmpty => 'Библиотека семплов пуста.';

  @override
  String get noMusicSamplesAvailable =>
      'Нет доступных семплов. Добавьте их через экран «Музыкальные семплы» на главной странице.';

  @override
  String get addMusicSample => 'Добавить семпл';

  @override
  String get builtInSample => 'Встроенный';

  @override
  String get sampleKick => 'Бочка (kick)';

  @override
  String get sampleSnare => 'Малый барабан (snare)';

  @override
  String get sampleClosedHat => 'Закрытый хай-хэт';

  @override
  String get sampleLowKick => 'Низкая бочка (low kick)';

  @override
  String get sampleOpenHat => 'Открытый хай-хэт';

  @override
  String get sampleClap => 'Хлопок (clap)';

  @override
  String get sampleLowTom => 'Низкий том (low tom)';

  @override
  String get samplePianoC4 => 'Пианино C4';

  @override
  String get sampleTrumpetC4 => 'Труба C4';

  @override
  String get sampleTromboneG3 => 'Тромбон G3';

  @override
  String get sampleFluteC5 => 'Флейта C5';

  @override
  String get sampleMarimbaC5 => 'Маримба C5';

  @override
  String get sampleStringsC4 => 'Струнные C4';

  @override
  String get sampleSynthBassC2 => 'Синтезаторный бас C2';

  @override
  String get createPattern => 'Создать паттерн';

  @override
  String get savedPattern => 'Паттерн';

  @override
  String savedPatternDescription(int tempo, int bars) {
    return 'Паттерн · $tempo BPM · тактов: $bars';
  }

  @override
  String get samplePreviewRepeatHint =>
      'Семпл повторяется с короткой паузой. Нажмите «Стоп», чтобы завершить прослушивание.';

  @override
  String get chooseSoundtrack => 'Выберите звук';

  @override
  String get chooseAudioFile => 'Выбрать аудиофайл…';

  @override
  String get backgroundMusic => 'Фоновая музыка';

  @override
  String get chooseBackgroundMusic => 'Выбрать фоновую музыку…';

  @override
  String get previewBackgroundMusic =>
      'Прослушать фоновую музыку с выбранной громкостью';

  @override
  String get backgroundMusicHint =>
      'Играет непрерывно во время викторины. Специальные звуки временно приглушают фон; при показе аудио- или видеовставки фон полностью отключается.';

  @override
  String get pauseBackgroundMusic => 'Приостановить фоновую музыку';

  @override
  String get resumeBackgroundMusic => 'Возобновить фоновую музыку';

  @override
  String couldNotChangeBackgroundMusic(Object error) {
    return 'Не удалось изменить воспроизведение фоновой музыки: $error';
  }

  @override
  String percentLabel(int percent) {
    return '$percent%';
  }

  @override
  String couldNotPreviewBackgroundMusic(Object error) {
    return 'Не удалось прослушать фоновую музыку: $error';
  }

  @override
  String get previewPattern => 'Прослушать паттерн';

  @override
  String get stopPreview => 'Остановить';

  @override
  String get savePatternAndAddToLibrary =>
      'Сохранить паттерн для повторного использования';

  @override
  String get removeSample => 'Удалить семпл';

  @override
  String removeSampleConfirmation(Object sampleName) {
    return 'Удалить «$sampleName» из библиотеки? Семпл останется доступным в уже созданных паттернах.';
  }

  @override
  String get musicPatternEditorTitle => 'Музыкальный паттерн';

  @override
  String get customPattern => 'Собственный паттерн';

  @override
  String get patternName => 'Название паттерна';

  @override
  String get patternNameRequired => 'Введите название паттерна';

  @override
  String get patternNotation => 'Запись паттерна';

  @override
  String get patternNotationHelp =>
      'До --- укажите темп, такты и символы семплов. Каждая строка — параллельная дорожка из bars × 16 шагов. Шаги можно разделять пробелами или записывать слитно; сначала распознаются наиболее длинные объявленные псевдонимы. K9 запускает семпл с силой 9, точка означает паузу.';

  @override
  String get patternInvalid => 'Некорректная запись паттерна';

  @override
  String patternSyntaxError(Object error) {
    return 'Не удалось разобрать паттерн: $error';
  }

  @override
  String get patternSamples => 'Семплы';

  @override
  String get patternSamplesAppearAfterValidNotation =>
      'Здесь появятся семплы из корректных объявлений.';

  @override
  String get patternSampleNotSelected => 'Семпл не выбран';

  @override
  String get choosePatternSample => 'Выбрать семпл';

  @override
  String patternSamplesMissing(Object samples) {
    return 'Выберите аудиосемпл для: $samples';
  }

  @override
  String get savePattern => 'Сохранить паттерн';

  @override
  String get playStartSound => 'Воспроизвести звук начала';

  @override
  String get playAudio => 'Воспроизвести аудио';

  @override
  String get pauseAudio => 'Приостановить аудио';

  @override
  String get removeAttachment => 'Удалить вложение';

  @override
  String get noAttachment => 'Медиафайл не прикреплён';

  @override
  String attachedFile(Object fileName) {
    return 'Прикреплено: $fileName';
  }

  @override
  String imageTooLarge(int maxSizeMb) {
    return 'Размер изображения не должен превышать $maxSizeMb МБ';
  }

  @override
  String mediaSelectionError(Object error) {
    return 'Не удалось выбрать медиафайл: $error';
  }

  @override
  String get mediaUnavailable => 'Медиафайл недоступен';

  @override
  String mediaPlaybackError(Object error) {
    return 'Не удалось воспроизвести медиафайл: $error';
  }

  @override
  String get enterQuestionText => 'Введите текст вопроса';

  @override
  String get enterQuestionAnswer => 'Введите ответ на вопрос';

  @override
  String get questionTextRequired => 'Текст вопроса не может быть пустым';

  @override
  String get questionAnswerRequired => 'Ответ на вопрос не может быть пустым';

  @override
  String get enterQuizTitle => 'Введите название викторины';

  @override
  String get quizTitleRequired => 'Название викторины не может быть пустым';

  @override
  String get enterTopicTitle => 'Введите название темы';

  @override
  String get topicTitleRequired => 'Название темы не может быть пустым';

  @override
  String get missingEasyQuestion =>
      'Нельзя сохранить тему без простого вопроса';

  @override
  String get missingHardQuestion =>
      'Нельзя сохранить тему без сложного вопроса';

  @override
  String get cancel => 'Отмена';

  @override
  String get save => 'Сохранить';

  @override
  String get start => 'Начать';

  @override
  String get savedSuccessfully => 'Успешно сохранено';

  @override
  String setupGameSession(Object quizTitle) {
    return 'Настройка игры: $quizTitle';
  }

  @override
  String get easyQuestionPoints => 'Очки за простой вопрос';

  @override
  String get hardQuestionPoints => 'Очки за сложный вопрос';

  @override
  String get enterPositiveNumber => 'Введите число больше нуля';

  @override
  String get teams => 'Команды:';

  @override
  String get addTeam => 'Добавить команду';

  @override
  String teamName(int number) {
    return 'Команда $number';
  }

  @override
  String teamNameLabel(int number) {
    return 'Название команды $number';
  }

  @override
  String get teamNameRequired => 'Название команды не может быть пустым';

  @override
  String get projectorOn => 'Проектор включён';

  @override
  String get projectorOff => 'Проектор выключен';

  @override
  String couldNotActivateProjector(Object error) {
    return 'Не удалось включить проектор: $error';
  }

  @override
  String gameTitle(Object quizTitle) {
    return 'Игра «$quizTitle»';
  }

  @override
  String get announceWinner => 'Объявить победителя';

  @override
  String couldNotAnnounceWinner(Object error) {
    return 'Не удалось объявить победителя: $error';
  }

  @override
  String get undoLastAction => 'Отменить последнее действие (Ctrl+Z)';

  @override
  String get actionUndone => 'Последнее действие отменено';

  @override
  String couldNotUndoAction(Object error) {
    return 'Не удалось отменить действие: $error';
  }

  @override
  String get redoLastAction => 'Повторить отменённое действие (Ctrl+Y)';

  @override
  String get actionRedone => 'Действие повторено';

  @override
  String couldNotRedoAction(Object error) {
    return 'Не удалось повторить действие: $error';
  }

  @override
  String get closeQuestion => 'Закрыть вопрос';

  @override
  String get gameLoading => 'Загрузка игры';

  @override
  String get gameLoadingError => 'Ошибка загрузки игры';

  @override
  String get noGameFound => 'Не найдена запущенная игра';

  @override
  String get noTopicsInQuiz => 'В этой викторине нет тем';

  @override
  String get questionLabel => 'Вопрос:';

  @override
  String get answerLabel => 'Ответ:';

  @override
  String activeQuestionTitle(Object topic, Object difficulty) {
    return '$topic • $difficulty вопрос';
  }

  @override
  String activeQuestionWithPoints(Object difficulty, int points) {
    return '$difficulty вопрос ($points🏆)';
  }

  @override
  String get scoresOfTeams => 'Счёт команд';

  @override
  String get easy => 'Простой';

  @override
  String get hard => 'Сложный';

  @override
  String get loadingGame => 'Загрузка игры...';

  @override
  String get winner => 'Победитель';

  @override
  String get tie => 'Ничья!';

  @override
  String get noWinnerAvailable => 'Победитель не определён';

  @override
  String points(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count очка',
      many: '$count очков',
      few: '$count очка',
      one: '$count очко',
    );
    return '$_temp0';
  }

  @override
  String get cannotLoadElements => 'Не удалось загрузить данные';

  @override
  String get emptyList => 'Список пуст';

  @override
  String databaseError(Object error) {
    return 'Ошибка базы данных:\n$error';
  }

  @override
  String answerForQuestion(Object answer) {
    return 'Ответ: $answer';
  }

  @override
  String get quizItem => 'викторину';

  @override
  String get topicItem => 'тему';

  @override
  String get questionItem => 'вопрос';

  @override
  String get deleting => 'Удаление';

  @override
  String deleteConfirmation(Object itemType, Object itemName) {
    return 'Вы уверены, что хотите удалить $itemType:\n«$itemName»?';
  }

  @override
  String get delete => 'Удалить';

  @override
  String get cascadeDelete => 'Удалить каскадно';

  @override
  String cascadeDeleteWarning(Object itemName) {
    return 'Каскадное удаление безвозвратно удалит «$itemName» и связанные с ним объекты и медиафайлы, которые больше нигде не используются. Общие объекты останутся. Это действие нельзя отменить.';
  }

  @override
  String get itemDeleted => 'Элемент успешно удалён';

  @override
  String deleteError(Object error) {
    return 'Ошибка удаления: $error';
  }

  @override
  String get presenterShortcutsTitle => 'Горячие клавиши ведущего';

  @override
  String get presenterShortcutsDescription =>
      'Клавиши работают только в окне ведущего и игнорируются при вводе текста и в открытых диалогах.';

  @override
  String get shortcutActivateQuestion => 'Открыть вопрос в фокусе';

  @override
  String get shortcutCloseQuestion => 'Закрыть активный вопрос';

  @override
  String get shortcutToggleTimer => 'Запустить или приостановить таймер';

  @override
  String get shortcutResetTimer => 'Сбросить таймер вопроса';

  @override
  String get shortcutPlayStartSound => 'Воспроизвести звук начала';

  @override
  String get shortcutStopSound => 'Остановить текущий звук';

  @override
  String get shortcutKeySpace => 'Пробел';

  @override
  String get recordPresenterShortcut => 'Записать сочетание клавиш';

  @override
  String get pressShortcutNow => 'Нажмите клавишу или сочетание клавиш.';

  @override
  String get shortcutConflict =>
      'Это сочетание уже используется или зарезервировано для отмены/повтора.';

  @override
  String get resetPresenterShortcuts => 'Вернуть сочетания по умолчанию';

  @override
  String get questionTimerDuration => 'Длительность таймера вопроса';

  @override
  String questionTimerDurationOption(int seconds) {
    return '$seconds сек.';
  }

  @override
  String get questionTimerLabel => 'Таймер вопроса';

  @override
  String get startQuestionTimer => 'Запустить таймер';

  @override
  String get pauseQuestionTimer => 'Пауза таймера';

  @override
  String get resetQuestionTimer => 'Сбросить таймер';

  @override
  String couldNotUpdateQuestionTimer(Object error) {
    return 'Не удалось обновить таймер вопроса: $error';
  }

  @override
  String get quizPreflightTitle => 'Проверка перед началом игры';

  @override
  String get patternTemplatesTitle => 'Выберите шаблон паттерна';

  @override
  String get choosePatternTemplate => 'Взять за основу шаблон';

  @override
  String get builtInPatternTemplates => 'Жанровые пресеты';

  @override
  String get patternTemplateDescription =>
      'Будет создана копия для редактирования; шаблон не изменится.';

  @override
  String get savedPatternsAsTemplates => 'Ваши сохранённые паттерны';

  @override
  String get noSavedPatternTemplates =>
      'Сохранённых паттернов пока нет. Сохраните паттерн в редакторе, чтобы использовать его как шаблон.';

  @override
  String get patternPresetJazz => 'Джаз';

  @override
  String get patternPresetRetro => 'Ретро';

  @override
  String get patternPresetDetective => 'Детектив';

  @override
  String get patternTemplateSampleUnavailable =>
      'Не найден встроенный семпл, необходимый для этого пресета.';

  @override
  String patternCopyOf(Object name) {
    return 'Копия: $name';
  }

  @override
  String get quizPreflightDescription =>
      'Есть пункты, которые стоит проверить. Можно вернуться к викторине или продолжить.';

  @override
  String get quizPreflightNoTopics => 'В викторине нет тем.';

  @override
  String quizPreflightEmptyTopic(Object topic) {
    return 'У темы «$topic» не заполнено название или нет вопросов.';
  }

  @override
  String quizPreflightEmptyQuestion(Object topic, Object difficulty) {
    return 'Вопрос «$difficulty» в теме «$topic» не заполнен.';
  }

  @override
  String quizPreflightDuplicateQuestion(Object question, Object locations) {
    return 'Вопрос «$question» повторяется: $locations.';
  }

  @override
  String quizPreflightMissingMedia(Object file, Object location) {
    return 'Не найден медиафайл «$file» ($location).';
  }

  @override
  String quizPreflightInvalidPattern(Object file, Object location) {
    return 'Паттерн «$file» в саундтреке «$location» некорректен.';
  }

  @override
  String get untitledTopic => 'Тема без названия';

  @override
  String get backToQuiz => 'Вернуться к викторине';

  @override
  String get continueAnyway => 'Продолжить';
}
