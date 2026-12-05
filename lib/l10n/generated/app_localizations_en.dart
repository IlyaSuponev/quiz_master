// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'QuizMaster';

  @override
  String get about => 'About';

  @override
  String get aboutDeveloper => 'Developer: Ilya Suponev';

  @override
  String get appCopyright => 'Copyright © 2026 Ilya Suponev';

  @override
  String get presentationAppearance => 'Presentation appearance';

  @override
  String get presentationAppearanceDescription =>
      'Global style for the projector window. Changes apply the next time the projector opens.';

  @override
  String get presentationPresets => 'Presets';

  @override
  String get applyPresentationPreset => 'Apply a preset';

  @override
  String get presentationPresetDefault => 'Default';

  @override
  String get presentationPresetClassic => 'Classic';

  @override
  String get presentationPresetHighContrast => 'High contrast';

  @override
  String get presentationColors => 'Colors';

  @override
  String get presentationBackgroundColor => 'Background';

  @override
  String get presentationCardColor => 'Card background';

  @override
  String get presentationCardTextColor => 'Card text';

  @override
  String get presentationCardBorderColor => 'Card border';

  @override
  String get presentationTextColor => 'Main text';

  @override
  String get presentationSecondaryTextColor => 'Secondary text';

  @override
  String get presentationAccentColor => 'Accent';

  @override
  String get presentationEasyStatusColor => 'Easy status';

  @override
  String get presentationHardStatusColor => 'Hard status';

  @override
  String get presentationCompletedStatusColor => 'Completed status';

  @override
  String get presentationSeedColor => 'Palette seed color';

  @override
  String get presentationTypography => 'Typography';

  @override
  String get presentationFontFamily => 'Font family';

  @override
  String get presentationFontSystem => 'System default';

  @override
  String get presentationFontSerif => 'Serif';

  @override
  String get presentationFontMonospace => 'Monospace';

  @override
  String get presentationTitleScale => 'Quiz title size';

  @override
  String get presentationTopicTitleScale => 'Topic and status text size';

  @override
  String get presentationQuestionScale => 'Question text size';

  @override
  String get presentationScoreScale => 'Scores and labels size';

  @override
  String get presentationCardsAndLayout => 'Cards and layout';

  @override
  String get presentationCardCornerRadius => 'Card corner radius';

  @override
  String get presentationCardElevation => 'Card shadow';

  @override
  String get presentationCardPadding => 'Card padding';

  @override
  String get presentationLayoutSpacing => 'Layout spacing';

  @override
  String get presentationStylePreview => 'Live preview';

  @override
  String get presentationPreviewTopics => 'Topics';

  @override
  String get presentationPreviewQuestion => 'Question';

  @override
  String get presentationPreviewWinners => 'Results';

  @override
  String get presentationPreviewQuizTitle => 'Sample quiz';

  @override
  String get presentationPreviewTopicTitle => 'Science and discovery';

  @override
  String get presentationPreviewQuestionText =>
      'Why does the Moon appear bright at night?';

  @override
  String get presentationPreviewTeam => 'The Comets';

  @override
  String get presentationRestoreColor => 'Restore theme default';

  @override
  String get settings => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get systemDefault => 'System default';

  @override
  String get followDeviceAppearance => 'Follow your device appearance';

  @override
  String get lightTheme => 'Light';

  @override
  String get darkTheme => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get themeSeedColor => 'Theme seed color';

  @override
  String get autoStartProjector => 'Automatically start presentation';

  @override
  String get autoStartProjectorDescription =>
      'Open the selected presentation type when a game starts';

  @override
  String get systemSettings => 'System settings';

  @override
  String get gameSettings => 'Game settings';

  @override
  String get presentationModeLabel => 'Presentation type';

  @override
  String get presentationModeSeparateWindow => 'Separate window';

  @override
  String get presentationModeWebsite => 'Website via link';

  @override
  String get websitePresentationTitle => 'Website presentation';

  @override
  String get websiteServerFailed => 'Could not start the presentation website';

  @override
  String get websiteLinkReady => 'Presentation website is running';

  @override
  String get websitePresentationInstructions =>
      'Copy the link and send it to the players. Open it in a phone or computer browser.';

  @override
  String get websiteNoAddress =>
      'Could not find a local network address. Check the network connection and try again.';

  @override
  String get websiteCopyLink => 'Copy link';

  @override
  String get websiteQrInstruction =>
      'Or scan the QR code next to a link to open the website on a phone.';

  @override
  String get websiteQrCodeLabel => 'QR code for presentation link';

  @override
  String get websiteLinkCopied => 'Link copied';

  @override
  String get websiteSameNetworkHint =>
      'Devices must be connected to the same network. Guest Wi-Fi or router settings may prevent devices from communicating.';

  @override
  String get presentationLinkOn => 'Website running';

  @override
  String get presentationLinkOff => 'Start website';

  @override
  String get startSoundtrackMaxDuration => 'Start sound maximum playback time';

  @override
  String get questionSoundtrackMaxDuration =>
      'Question sound maximum playback time';

  @override
  String get endSoundtrackMaxDuration =>
      'End-of-game sound maximum playback time';

  @override
  String get soundtrackFadeOutDuration => 'Sound fade-out duration';

  @override
  String get noFade => 'No fade';

  @override
  String get noDurationLimit => 'Unlimited';

  @override
  String soundtrackDurationSeconds(int seconds) {
    return '$seconds sec';
  }

  @override
  String get chooseThemeSeedColor => 'Choose theme seed color';

  @override
  String get systemLanguage => 'System default';

  @override
  String get englishLanguage => 'English';

  @override
  String get russianLanguage => 'Russian';

  @override
  String couldNotSaveSettings(Object error) {
    return 'Could not save settings: $error';
  }

  @override
  String get quizList => 'Quiz list';

  @override
  String get search => 'Search by name, text, or answer';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get noSearchResults => 'No items match your search or filter.';

  @override
  String get filters => 'Filters';

  @override
  String get allItems => 'All items';

  @override
  String get possibleCopiesFilter => 'Possible copies';

  @override
  String get withMediaFilter => 'With media';

  @override
  String get withoutMediaFilter => 'Without media';

  @override
  String get importQuizzes => 'Import quizzes';

  @override
  String get exportQuizzes => 'Export quizzes';

  @override
  String get selectQuizzesToExport => 'Select quizzes to export';

  @override
  String get selectAll => 'Select all';

  @override
  String get importComplete => 'Import complete';

  @override
  String get importInProgress => 'Importing quizzes…';

  @override
  String get cancellingImport => 'Cancelling…';

  @override
  String get importCancelled =>
      'Import was cancelled. Completed packages were kept; the package being imported was rolled back.';

  @override
  String get reviewImport => 'Review import';

  @override
  String get importPreviewHint =>
      'Choose the quizzes to import. Matching names or text are warnings, not proof of identical data.';

  @override
  String importPreviewCounts(
    int topics,
    int questions,
    int images,
    int videos,
    int audio,
  ) {
    return 'Topics: $topics; questions: $questions; images: $images; videos: $videos; audio: $audio';
  }

  @override
  String get importSelectedQuizzes => 'Import selected';

  @override
  String get noImportableQuizzes =>
      'No valid quizzes were found in the selected files.';

  @override
  String get close => 'Close';

  @override
  String exportedQuizCount(int count) {
    return 'Quizzes saved: $count';
  }

  @override
  String transferError(Object error) {
    return 'Data transfer error: $error';
  }

  @override
  String get missingMediaExportTitle => 'Media attachments unavailable';

  @override
  String get missingMediaExportMessage =>
      'Some media files are missing. Continue exporting without those attachments? The original quizzes will not be changed.';

  @override
  String get exportWithoutMissingMedia => 'Export without missing media';

  @override
  String exportedQuizCountWithMissingMedia(int count, int missing) {
    return 'Quizzes saved: $count; unavailable attachments omitted: $missing';
  }

  @override
  String importSummary(int imported, int skipped) {
    return 'Quizzes added: $imported; exact duplicates skipped: $skipped';
  }

  @override
  String possibleConflicts(int count) {
    return 'Matches to review: $count';
  }

  @override
  String importErrors(Object errors) {
    return 'Import errors: $errors';
  }

  @override
  String possibleCopyBadge(int count) {
    return 'Possible copy ($count)';
  }

  @override
  String get comparePossibleCopies => 'Compare possible copies';

  @override
  String get possibleCopyStillExists =>
      'These items still match by title/text. The possible-copy warning remains.';

  @override
  String get possibleCopyResolved =>
      'The title/text no longer matches. The possible-copy warning is resolved.';

  @override
  String get valuesDiffer => 'Different';

  @override
  String get identicalQuestionsMerged =>
      'The identical questions were merged into one shared question.';

  @override
  String get firstCopy => 'First item';

  @override
  String get secondCopy => 'Second item';

  @override
  String get editFirstCopy => 'Edit first';

  @override
  String get editSecondCopy => 'Edit second';

  @override
  String get topicsAndQuestions => 'Topics and questions';

  @override
  String get questionMediaLabel => 'Media attachment';

  @override
  String get noTopicsForComparison => 'No topics';

  @override
  String get topicList => 'Topic list';

  @override
  String get questionList => 'Question list';

  @override
  String get addQuiz => 'Add quiz';

  @override
  String get addTopic => 'Add topic';

  @override
  String get addQuestion => 'Add question';

  @override
  String gameStartError(Object error) {
    return 'Could not start the game: $error';
  }

  @override
  String get addNewQuestion => 'Create new question';

  @override
  String get addNewTopic => 'Create new topic';

  @override
  String get chooseQuestion => 'Choose question';

  @override
  String get chooseTopic => 'Choose topic';

  @override
  String get chooseFromPool => 'Choose from pool';

  @override
  String get titleOfTopic => 'Title of topic';

  @override
  String get descriptionOfTopic => 'Description of topic';

  @override
  String get easyQuestion => 'Easy question';

  @override
  String get hardQuestion => 'Hard question';

  @override
  String get questionIsNotChosen => 'Question is not chosen';

  @override
  String get chooseQuestionButton => 'Choose question';

  @override
  String get titleOfQuiz => 'Title of quiz';

  @override
  String get descriptionOfQuiz => 'Description of quiz';

  @override
  String get attachedTopics => 'Attached topics:';

  @override
  String get noTopicsAttached =>
      'No topics attached yet. Choose from the pool or create a new one.';

  @override
  String get titleOfQuestion => 'Text of question';

  @override
  String get answerOfQuestion => 'Answer of question';

  @override
  String get attachImage => 'Add image';

  @override
  String get attachVideo => 'Add video';

  @override
  String get attachAudio => 'Add audio';

  @override
  String get startSound => 'Start sound';

  @override
  String get questionSound => 'Question sound';

  @override
  String get winnerSound => 'Winner sound';

  @override
  String get drawSound => 'Draw sound';

  @override
  String get createMusicPattern => 'Create or edit pattern';

  @override
  String get musicSampleLibrary => 'Music samples';

  @override
  String get musicSamplesLoadError => 'Could not load the sample library.';

  @override
  String get musicSampleLibraryEmpty => 'The sample library is empty.';

  @override
  String get noMusicSamplesAvailable =>
      'No samples are available. Add samples from the Music samples screen on Home.';

  @override
  String get addMusicSample => 'Add sample';

  @override
  String get builtInSample => 'Built-in';

  @override
  String get sampleKick => 'Kick';

  @override
  String get sampleSnare => 'Snare';

  @override
  String get sampleClosedHat => 'Closed hi-hat';

  @override
  String get sampleLowKick => 'Low kick';

  @override
  String get sampleOpenHat => 'Open hi-hat';

  @override
  String get sampleClap => 'Clap';

  @override
  String get sampleLowTom => 'Low tom';

  @override
  String get samplePianoC4 => 'Piano C4';

  @override
  String get sampleTrumpetC4 => 'Trumpet C4';

  @override
  String get sampleTromboneG3 => 'Trombone G3';

  @override
  String get sampleFluteC5 => 'Flute C5';

  @override
  String get sampleMarimbaC5 => 'Marimba C5';

  @override
  String get sampleStringsC4 => 'Strings C4';

  @override
  String get sampleSynthBassC2 => 'Synth bass C2';

  @override
  String get createPattern => 'Create pattern';

  @override
  String get savedPattern => 'Pattern';

  @override
  String savedPatternDescription(int tempo, int bars) {
    return 'Pattern · $tempo BPM · $bars bars';
  }

  @override
  String get samplePreviewRepeatHint =>
      'Sample previews repeat with a short pause until you stop them.';

  @override
  String get chooseSoundtrack => 'Choose a sound';

  @override
  String get chooseAudioFile => 'Choose audio file…';

  @override
  String get backgroundMusic => 'Background music';

  @override
  String get chooseBackgroundMusic => 'Choose background music…';

  @override
  String get previewBackgroundMusic =>
      'Preview background music at the selected volume';

  @override
  String get backgroundMusicHint =>
      'Plays continuously during the quiz. Special sounds temporarily lower the background music; it is muted while audio or video question media is shown.';

  @override
  String get pauseBackgroundMusic => 'Pause background music';

  @override
  String get resumeBackgroundMusic => 'Resume background music';

  @override
  String couldNotChangeBackgroundMusic(Object error) {
    return 'Could not change background music playback: $error';
  }

  @override
  String percentLabel(int percent) {
    return '$percent%';
  }

  @override
  String couldNotPreviewBackgroundMusic(Object error) {
    return 'Could not preview background music: $error';
  }

  @override
  String get previewPattern => 'Preview pattern';

  @override
  String get stopPreview => 'Stop preview';

  @override
  String get savePatternAndAddToLibrary => 'Save pattern for reuse';

  @override
  String get removeSample => 'Remove sample';

  @override
  String removeSampleConfirmation(Object sampleName) {
    return 'Remove $sampleName from the sample library? Existing patterns that use it will continue to work.';
  }

  @override
  String get musicPatternEditorTitle => 'Music pattern';

  @override
  String get customPattern => 'Custom pattern';

  @override
  String get patternName => 'Pattern name';

  @override
  String get patternNameRequired => 'Enter a name for the pattern';

  @override
  String get patternNotation => 'Pattern notation';

  @override
  String get patternNotationHelp =>
      'Declare tempo, bars, and sample symbols before ---. Each row is a parallel lane with bars × 16 steps. Separate cells with spaces or write them compactly; declared aliases are matched longest-first. Use K9 for a sample at strength 9 and . for silence.';

  @override
  String get patternInvalid => 'Pattern syntax is invalid';

  @override
  String patternSyntaxError(Object error) {
    return 'Pattern could not be parsed: $error';
  }

  @override
  String get patternSamples => 'Samples';

  @override
  String get patternSamplesAppearAfterValidNotation =>
      'Valid sample declarations appear here.';

  @override
  String get patternSampleNotSelected => 'No sample selected';

  @override
  String get choosePatternSample => 'Choose sample';

  @override
  String patternSamplesMissing(Object samples) {
    return 'Choose an audio sample for: $samples';
  }

  @override
  String get savePattern => 'Save pattern';

  @override
  String get playStartSound => 'Play start sound';

  @override
  String get playAudio => 'Play audio';

  @override
  String get pauseAudio => 'Pause audio';

  @override
  String get removeAttachment => 'Remove attachment';

  @override
  String get noAttachment => 'No media attached';

  @override
  String attachedFile(Object fileName) {
    return 'Attached: $fileName';
  }

  @override
  String imageTooLarge(int maxSizeMb) {
    return 'Image must be no larger than $maxSizeMb MB';
  }

  @override
  String mediaSelectionError(Object error) {
    return 'Could not select media: $error';
  }

  @override
  String get mediaUnavailable => 'Media file is unavailable';

  @override
  String mediaPlaybackError(Object error) {
    return 'Could not play media: $error';
  }

  @override
  String get enterQuestionText => 'Enter question text; it can\'t be empty';

  @override
  String get enterQuestionAnswer => 'Enter the answer; it can\'t be empty';

  @override
  String get questionTextRequired => 'Question text can\'t be empty';

  @override
  String get questionAnswerRequired => 'Question answer can\'t be empty';

  @override
  String get enterQuizTitle => 'Enter quiz title; it can\'t be empty';

  @override
  String get quizTitleRequired => 'Quiz title can\'t be empty';

  @override
  String get enterTopicTitle => 'Enter topic title; it can\'t be empty';

  @override
  String get topicTitleRequired => 'Topic title can\'t be empty';

  @override
  String get missingEasyQuestion =>
      'Can\'t save a topic without an easy question';

  @override
  String get missingHardQuestion =>
      'Can\'t save a topic without a hard question';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get start => 'Start';

  @override
  String get savedSuccessfully => 'Saved successfully';

  @override
  String setupGameSession(Object quizTitle) {
    return 'Set up game session: $quizTitle';
  }

  @override
  String get easyQuestionPoints => 'Easy question points';

  @override
  String get hardQuestionPoints => 'Hard question points';

  @override
  String get enterPositiveNumber => 'Enter a number greater than zero';

  @override
  String get teams => 'Teams:';

  @override
  String get addTeam => 'Add team';

  @override
  String teamName(int number) {
    return 'Team $number';
  }

  @override
  String teamNameLabel(int number) {
    return 'Name of team $number';
  }

  @override
  String get teamNameRequired => 'Team name can\'t be empty';

  @override
  String get projectorOn => 'Projector ON';

  @override
  String get projectorOff => 'Projector OFF';

  @override
  String couldNotActivateProjector(Object error) {
    return 'Can\'t activate projector: $error';
  }

  @override
  String gameTitle(Object quizTitle) {
    return 'Game \'$quizTitle\'';
  }

  @override
  String get announceWinner => 'Announce winner';

  @override
  String couldNotAnnounceWinner(Object error) {
    return 'Could not announce the winner: $error';
  }

  @override
  String get undoLastAction => 'Undo last action (Ctrl+Z)';

  @override
  String get actionUndone => 'Last action undone';

  @override
  String couldNotUndoAction(Object error) {
    return 'Could not undo the action: $error';
  }

  @override
  String get redoLastAction => 'Redo last undone action (Ctrl+Y)';

  @override
  String get actionRedone => 'Action redone';

  @override
  String couldNotRedoAction(Object error) {
    return 'Could not redo the action: $error';
  }

  @override
  String get closeQuestion => 'Close question';

  @override
  String get gameLoading => 'Game loading';

  @override
  String get gameLoadingError => 'Game loading error';

  @override
  String get noGameFound => 'No game found to start';

  @override
  String get noTopicsInQuiz => 'No topics in this quiz';

  @override
  String get questionLabel => 'Question:';

  @override
  String get answerLabel => 'Answer:';

  @override
  String activeQuestionTitle(Object topic, Object difficulty) {
    return '$topic • $difficulty question';
  }

  @override
  String activeQuestionWithPoints(Object difficulty, int points) {
    return '$difficulty question ($points🏆)';
  }

  @override
  String get scoresOfTeams => 'Scores of teams';

  @override
  String get easy => 'Easy';

  @override
  String get hard => 'Hard';

  @override
  String get loadingGame => 'Loading game...';

  @override
  String get winner => 'Winner';

  @override
  String get tie => 'It\'s a tie!';

  @override
  String get noWinnerAvailable => 'No winner available';

  @override
  String points(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count points',
      one: '1 point',
    );
    return '$_temp0';
  }

  @override
  String get cannotLoadElements => 'Can\'t load elements';

  @override
  String get emptyList => 'List of elements is empty';

  @override
  String databaseError(Object error) {
    return 'Database error:\n$error';
  }

  @override
  String answerForQuestion(Object answer) {
    return 'Answer: $answer';
  }

  @override
  String get quizItem => 'quiz';

  @override
  String get topicItem => 'topic';

  @override
  String get questionItem => 'question';

  @override
  String get deleting => 'Deleting';

  @override
  String deleteConfirmation(Object itemType, Object itemName) {
    return 'Are you sure you want to delete $itemType:\n\'$itemName\'?';
  }

  @override
  String get delete => 'Delete';

  @override
  String get cascadeDelete => 'Cascade delete';

  @override
  String cascadeDeleteWarning(Object itemName) {
    return 'This permanently deletes “$itemName” and any related items and media that are not used elsewhere. Shared items will be kept. This action cannot be undone.';
  }

  @override
  String get itemDeleted => 'Item deleted successfully';

  @override
  String deleteError(Object error) {
    return 'Delete error: $error';
  }

  @override
  String get presenterShortcutsTitle => 'Presenter keyboard shortcuts';

  @override
  String get presenterShortcutsDescription =>
      'Shortcuts work only in the game-control window. They are ignored while typing or when a dialog is open.';

  @override
  String get shortcutActivateQuestion => 'Open the focused question';

  @override
  String get shortcutCloseQuestion => 'Close the active question';

  @override
  String get shortcutToggleTimer => 'Start or pause the question timer';

  @override
  String get shortcutResetTimer => 'Reset the question timer';

  @override
  String get shortcutPlayStartSound => 'Play the start sound';

  @override
  String get shortcutStopSound => 'Stop the current sound';

  @override
  String get shortcutKeySpace => 'Space';

  @override
  String get recordPresenterShortcut => 'Record shortcut';

  @override
  String get pressShortcutNow => 'Press the key or key combination to use.';

  @override
  String get shortcutConflict =>
      'This shortcut conflicts with another action or reserved Undo/Redo keys.';

  @override
  String get resetPresenterShortcuts => 'Restore default shortcuts';

  @override
  String get questionTimerDuration => 'Question timer duration';

  @override
  String questionTimerDurationOption(int seconds) {
    return '$seconds seconds';
  }

  @override
  String get questionTimerLabel => 'Question timer';

  @override
  String get startQuestionTimer => 'Start timer';

  @override
  String get pauseQuestionTimer => 'Pause timer';

  @override
  String get resetQuestionTimer => 'Reset timer';

  @override
  String couldNotUpdateQuestionTimer(Object error) {
    return 'Could not update the question timer: $error';
  }

  @override
  String get quizPreflightTitle => 'Review quiz before starting';

  @override
  String get patternTemplatesTitle => 'Start from a pattern template';

  @override
  String get choosePatternTemplate => 'Use a template';

  @override
  String get builtInPatternTemplates => 'Genre presets';

  @override
  String get patternTemplateDescription =>
      'A new editable copy; the preset stays unchanged.';

  @override
  String get savedPatternsAsTemplates => 'Your saved patterns';

  @override
  String get noSavedPatternTemplates =>
      'No saved patterns yet. Save one from the pattern editor to reuse it.';

  @override
  String get patternPresetJazz => 'Jazz';

  @override
  String get patternPresetRetro => 'Retro';

  @override
  String get patternPresetDetective => 'Detective';

  @override
  String get patternTemplateSampleUnavailable =>
      'A built-in sample required by this preset is unavailable.';

  @override
  String patternCopyOf(Object name) {
    return 'Copy of $name';
  }

  @override
  String get quizPreflightDescription =>
      'We found items you may want to review. You can go back or continue anyway.';

  @override
  String get quizPreflightNoTopics => 'This quiz has no topics.';

  @override
  String quizPreflightEmptyTopic(Object topic) {
    return 'Topic “$topic” has a blank title or no questions.';
  }

  @override
  String quizPreflightEmptyQuestion(Object topic, Object difficulty) {
    return 'The $difficulty question in “$topic” is empty.';
  }

  @override
  String quizPreflightDuplicateQuestion(Object question, Object locations) {
    return '“$question” appears more than once: $locations.';
  }

  @override
  String quizPreflightMissingMedia(Object file, Object location) {
    return 'Media file “$file” is missing at $location.';
  }

  @override
  String quizPreflightInvalidPattern(Object file, Object location) {
    return 'Pattern “$file” is invalid in the $location soundtrack.';
  }

  @override
  String get untitledTopic => 'Unnamed topic';

  @override
  String get backToQuiz => 'Review quiz';

  @override
  String get continueAnyway => 'Continue anyway';
}
