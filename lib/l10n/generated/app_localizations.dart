import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'QuizMaster'**
  String get appTitle;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @aboutDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Developer: Ilya Suponev'**
  String get aboutDeveloper;

  /// No description provided for @appCopyright.
  ///
  /// In en, this message translates to:
  /// **'Copyright © 2026 Ilya Suponev'**
  String get appCopyright;

  /// No description provided for @presentationAppearance.
  ///
  /// In en, this message translates to:
  /// **'Presentation appearance'**
  String get presentationAppearance;

  /// No description provided for @presentationAppearanceDescription.
  ///
  /// In en, this message translates to:
  /// **'Global style for the projector window. Changes apply the next time the projector opens.'**
  String get presentationAppearanceDescription;

  /// No description provided for @presentationPresets.
  ///
  /// In en, this message translates to:
  /// **'Presets'**
  String get presentationPresets;

  /// No description provided for @applyPresentationPreset.
  ///
  /// In en, this message translates to:
  /// **'Apply a preset'**
  String get applyPresentationPreset;

  /// No description provided for @presentationPresetDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get presentationPresetDefault;

  /// No description provided for @presentationPresetClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get presentationPresetClassic;

  /// No description provided for @presentationPresetHighContrast.
  ///
  /// In en, this message translates to:
  /// **'High contrast'**
  String get presentationPresetHighContrast;

  /// No description provided for @presentationColors.
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get presentationColors;

  /// No description provided for @presentationBackgroundColor.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get presentationBackgroundColor;

  /// No description provided for @presentationCardColor.
  ///
  /// In en, this message translates to:
  /// **'Card background'**
  String get presentationCardColor;

  /// No description provided for @presentationCardTextColor.
  ///
  /// In en, this message translates to:
  /// **'Card text'**
  String get presentationCardTextColor;

  /// No description provided for @presentationCardBorderColor.
  ///
  /// In en, this message translates to:
  /// **'Card border'**
  String get presentationCardBorderColor;

  /// No description provided for @presentationTextColor.
  ///
  /// In en, this message translates to:
  /// **'Main text'**
  String get presentationTextColor;

  /// No description provided for @presentationSecondaryTextColor.
  ///
  /// In en, this message translates to:
  /// **'Secondary text'**
  String get presentationSecondaryTextColor;

  /// No description provided for @presentationAccentColor.
  ///
  /// In en, this message translates to:
  /// **'Accent'**
  String get presentationAccentColor;

  /// No description provided for @presentationEasyStatusColor.
  ///
  /// In en, this message translates to:
  /// **'Easy status'**
  String get presentationEasyStatusColor;

  /// No description provided for @presentationHardStatusColor.
  ///
  /// In en, this message translates to:
  /// **'Hard status'**
  String get presentationHardStatusColor;

  /// No description provided for @presentationCompletedStatusColor.
  ///
  /// In en, this message translates to:
  /// **'Completed status'**
  String get presentationCompletedStatusColor;

  /// No description provided for @presentationSeedColor.
  ///
  /// In en, this message translates to:
  /// **'Palette seed color'**
  String get presentationSeedColor;

  /// No description provided for @presentationTypography.
  ///
  /// In en, this message translates to:
  /// **'Typography'**
  String get presentationTypography;

  /// No description provided for @presentationFontFamily.
  ///
  /// In en, this message translates to:
  /// **'Font family'**
  String get presentationFontFamily;

  /// No description provided for @presentationFontSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get presentationFontSystem;

  /// No description provided for @presentationFontSerif.
  ///
  /// In en, this message translates to:
  /// **'Serif'**
  String get presentationFontSerif;

  /// No description provided for @presentationFontMonospace.
  ///
  /// In en, this message translates to:
  /// **'Monospace'**
  String get presentationFontMonospace;

  /// No description provided for @presentationTitleScale.
  ///
  /// In en, this message translates to:
  /// **'Quiz title size'**
  String get presentationTitleScale;

  /// No description provided for @presentationTopicTitleScale.
  ///
  /// In en, this message translates to:
  /// **'Topic and status text size'**
  String get presentationTopicTitleScale;

  /// No description provided for @presentationQuestionScale.
  ///
  /// In en, this message translates to:
  /// **'Question text size'**
  String get presentationQuestionScale;

  /// No description provided for @presentationScoreScale.
  ///
  /// In en, this message translates to:
  /// **'Scores and labels size'**
  String get presentationScoreScale;

  /// No description provided for @presentationCardsAndLayout.
  ///
  /// In en, this message translates to:
  /// **'Cards and layout'**
  String get presentationCardsAndLayout;

  /// No description provided for @presentationCardCornerRadius.
  ///
  /// In en, this message translates to:
  /// **'Card corner radius'**
  String get presentationCardCornerRadius;

  /// No description provided for @presentationCardElevation.
  ///
  /// In en, this message translates to:
  /// **'Card shadow'**
  String get presentationCardElevation;

  /// No description provided for @presentationCardPadding.
  ///
  /// In en, this message translates to:
  /// **'Card padding'**
  String get presentationCardPadding;

  /// No description provided for @presentationLayoutSpacing.
  ///
  /// In en, this message translates to:
  /// **'Layout spacing'**
  String get presentationLayoutSpacing;

  /// No description provided for @presentationStylePreview.
  ///
  /// In en, this message translates to:
  /// **'Live preview'**
  String get presentationStylePreview;

  /// No description provided for @presentationPreviewTopics.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get presentationPreviewTopics;

  /// No description provided for @presentationPreviewQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get presentationPreviewQuestion;

  /// No description provided for @presentationPreviewWinners.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get presentationPreviewWinners;

  /// No description provided for @presentationPreviewQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'Sample quiz'**
  String get presentationPreviewQuizTitle;

  /// No description provided for @presentationPreviewTopicTitle.
  ///
  /// In en, this message translates to:
  /// **'Science and discovery'**
  String get presentationPreviewTopicTitle;

  /// No description provided for @presentationPreviewQuestionText.
  ///
  /// In en, this message translates to:
  /// **'Why does the Moon appear bright at night?'**
  String get presentationPreviewQuestionText;

  /// No description provided for @presentationPreviewTeam.
  ///
  /// In en, this message translates to:
  /// **'The Comets'**
  String get presentationPreviewTeam;

  /// No description provided for @presentationRestoreColor.
  ///
  /// In en, this message translates to:
  /// **'Restore theme default'**
  String get presentationRestoreColor;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get systemDefault;

  /// No description provided for @followDeviceAppearance.
  ///
  /// In en, this message translates to:
  /// **'Follow your device appearance'**
  String get followDeviceAppearance;

  /// No description provided for @lightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkTheme;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @themeSeedColor.
  ///
  /// In en, this message translates to:
  /// **'Theme seed color'**
  String get themeSeedColor;

  /// No description provided for @autoStartProjector.
  ///
  /// In en, this message translates to:
  /// **'Automatically start presentation'**
  String get autoStartProjector;

  /// No description provided for @autoStartProjectorDescription.
  ///
  /// In en, this message translates to:
  /// **'Open the selected presentation type when a game starts'**
  String get autoStartProjectorDescription;

  /// No description provided for @systemSettings.
  ///
  /// In en, this message translates to:
  /// **'System settings'**
  String get systemSettings;

  /// No description provided for @gameSettings.
  ///
  /// In en, this message translates to:
  /// **'Game settings'**
  String get gameSettings;

  /// No description provided for @presentationModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Presentation type'**
  String get presentationModeLabel;

  /// No description provided for @presentationModeSeparateWindow.
  ///
  /// In en, this message translates to:
  /// **'Separate window'**
  String get presentationModeSeparateWindow;

  /// No description provided for @presentationModeWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website via link'**
  String get presentationModeWebsite;

  /// No description provided for @websitePresentationTitle.
  ///
  /// In en, this message translates to:
  /// **'Website presentation'**
  String get websitePresentationTitle;

  /// No description provided for @websiteServerFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start the presentation website'**
  String get websiteServerFailed;

  /// No description provided for @websiteLinkReady.
  ///
  /// In en, this message translates to:
  /// **'Presentation website is running'**
  String get websiteLinkReady;

  /// No description provided for @websitePresentationInstructions.
  ///
  /// In en, this message translates to:
  /// **'Copy the link and send it to the players. Open it in a phone or computer browser.'**
  String get websitePresentationInstructions;

  /// No description provided for @websiteNoAddress.
  ///
  /// In en, this message translates to:
  /// **'Could not find a local network address. Check the network connection and try again.'**
  String get websiteNoAddress;

  /// No description provided for @websiteCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get websiteCopyLink;

  /// No description provided for @websiteQrInstruction.
  ///
  /// In en, this message translates to:
  /// **'Or scan the QR code next to a link to open the website on a phone.'**
  String get websiteQrInstruction;

  /// No description provided for @websiteQrCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'QR code for presentation link'**
  String get websiteQrCodeLabel;

  /// No description provided for @websiteLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get websiteLinkCopied;

  /// No description provided for @websiteSameNetworkHint.
  ///
  /// In en, this message translates to:
  /// **'Devices must be connected to the same network. Guest Wi-Fi or router settings may prevent devices from communicating.'**
  String get websiteSameNetworkHint;

  /// No description provided for @presentationLinkOn.
  ///
  /// In en, this message translates to:
  /// **'Website running'**
  String get presentationLinkOn;

  /// No description provided for @presentationLinkOff.
  ///
  /// In en, this message translates to:
  /// **'Start website'**
  String get presentationLinkOff;

  /// No description provided for @startSoundtrackMaxDuration.
  ///
  /// In en, this message translates to:
  /// **'Start sound maximum playback time'**
  String get startSoundtrackMaxDuration;

  /// No description provided for @questionSoundtrackMaxDuration.
  ///
  /// In en, this message translates to:
  /// **'Question sound maximum playback time'**
  String get questionSoundtrackMaxDuration;

  /// No description provided for @endSoundtrackMaxDuration.
  ///
  /// In en, this message translates to:
  /// **'End-of-game sound maximum playback time'**
  String get endSoundtrackMaxDuration;

  /// No description provided for @soundtrackFadeOutDuration.
  ///
  /// In en, this message translates to:
  /// **'Sound fade-out duration'**
  String get soundtrackFadeOutDuration;

  /// No description provided for @noFade.
  ///
  /// In en, this message translates to:
  /// **'No fade'**
  String get noFade;

  /// No description provided for @noDurationLimit.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get noDurationLimit;

  /// No description provided for @soundtrackDurationSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} sec'**
  String soundtrackDurationSeconds(int seconds);

  /// No description provided for @chooseThemeSeedColor.
  ///
  /// In en, this message translates to:
  /// **'Choose theme seed color'**
  String get chooseThemeSeedColor;

  /// No description provided for @systemLanguage.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get systemLanguage;

  /// No description provided for @englishLanguage.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get englishLanguage;

  /// No description provided for @russianLanguage.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get russianLanguage;

  /// No description provided for @couldNotSaveSettings.
  ///
  /// In en, this message translates to:
  /// **'Could not save settings: {error}'**
  String couldNotSaveSettings(Object error);

  /// No description provided for @quizList.
  ///
  /// In en, this message translates to:
  /// **'Quiz list'**
  String get quizList;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search by name, text, or answer'**
  String get search;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No items match your search or filter.'**
  String get noSearchResults;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @allItems.
  ///
  /// In en, this message translates to:
  /// **'All items'**
  String get allItems;

  /// No description provided for @possibleCopiesFilter.
  ///
  /// In en, this message translates to:
  /// **'Possible copies'**
  String get possibleCopiesFilter;

  /// No description provided for @withMediaFilter.
  ///
  /// In en, this message translates to:
  /// **'With media'**
  String get withMediaFilter;

  /// No description provided for @withoutMediaFilter.
  ///
  /// In en, this message translates to:
  /// **'Without media'**
  String get withoutMediaFilter;

  /// No description provided for @importQuizzes.
  ///
  /// In en, this message translates to:
  /// **'Import quizzes'**
  String get importQuizzes;

  /// No description provided for @exportQuizzes.
  ///
  /// In en, this message translates to:
  /// **'Export quizzes'**
  String get exportQuizzes;

  /// No description provided for @selectQuizzesToExport.
  ///
  /// In en, this message translates to:
  /// **'Select quizzes to export'**
  String get selectQuizzesToExport;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @importComplete.
  ///
  /// In en, this message translates to:
  /// **'Import complete'**
  String get importComplete;

  /// No description provided for @importInProgress.
  ///
  /// In en, this message translates to:
  /// **'Importing quizzes…'**
  String get importInProgress;

  /// No description provided for @cancellingImport.
  ///
  /// In en, this message translates to:
  /// **'Cancelling…'**
  String get cancellingImport;

  /// No description provided for @importCancelled.
  ///
  /// In en, this message translates to:
  /// **'Import was cancelled. Completed packages were kept; the package being imported was rolled back.'**
  String get importCancelled;

  /// No description provided for @reviewImport.
  ///
  /// In en, this message translates to:
  /// **'Review import'**
  String get reviewImport;

  /// No description provided for @importPreviewHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the quizzes to import. Matching names or text are warnings, not proof of identical data.'**
  String get importPreviewHint;

  /// No description provided for @importPreviewCounts.
  ///
  /// In en, this message translates to:
  /// **'Topics: {topics}; questions: {questions}; images: {images}; videos: {videos}; audio: {audio}'**
  String importPreviewCounts(
    int topics,
    int questions,
    int images,
    int videos,
    int audio,
  );

  /// No description provided for @importSelectedQuizzes.
  ///
  /// In en, this message translates to:
  /// **'Import selected'**
  String get importSelectedQuizzes;

  /// No description provided for @noImportableQuizzes.
  ///
  /// In en, this message translates to:
  /// **'No valid quizzes were found in the selected files.'**
  String get noImportableQuizzes;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @exportedQuizCount.
  ///
  /// In en, this message translates to:
  /// **'Quizzes saved: {count}'**
  String exportedQuizCount(int count);

  /// No description provided for @transferError.
  ///
  /// In en, this message translates to:
  /// **'Data transfer error: {error}'**
  String transferError(Object error);

  /// No description provided for @missingMediaExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Media attachments unavailable'**
  String get missingMediaExportTitle;

  /// No description provided for @missingMediaExportMessage.
  ///
  /// In en, this message translates to:
  /// **'Some media files are missing. Continue exporting without those attachments? The original quizzes will not be changed.'**
  String get missingMediaExportMessage;

  /// No description provided for @exportWithoutMissingMedia.
  ///
  /// In en, this message translates to:
  /// **'Export without missing media'**
  String get exportWithoutMissingMedia;

  /// No description provided for @exportedQuizCountWithMissingMedia.
  ///
  /// In en, this message translates to:
  /// **'Quizzes saved: {count}; unavailable attachments omitted: {missing}'**
  String exportedQuizCountWithMissingMedia(int count, int missing);

  /// No description provided for @importSummary.
  ///
  /// In en, this message translates to:
  /// **'Quizzes added: {imported}; exact duplicates skipped: {skipped}'**
  String importSummary(int imported, int skipped);

  /// No description provided for @possibleConflicts.
  ///
  /// In en, this message translates to:
  /// **'Matches to review: {count}'**
  String possibleConflicts(int count);

  /// No description provided for @importErrors.
  ///
  /// In en, this message translates to:
  /// **'Import errors: {errors}'**
  String importErrors(Object errors);

  /// No description provided for @possibleCopyBadge.
  ///
  /// In en, this message translates to:
  /// **'Possible copy ({count})'**
  String possibleCopyBadge(int count);

  /// No description provided for @comparePossibleCopies.
  ///
  /// In en, this message translates to:
  /// **'Compare possible copies'**
  String get comparePossibleCopies;

  /// No description provided for @possibleCopyStillExists.
  ///
  /// In en, this message translates to:
  /// **'These items still match by title/text. The possible-copy warning remains.'**
  String get possibleCopyStillExists;

  /// No description provided for @possibleCopyResolved.
  ///
  /// In en, this message translates to:
  /// **'The title/text no longer matches. The possible-copy warning is resolved.'**
  String get possibleCopyResolved;

  /// No description provided for @valuesDiffer.
  ///
  /// In en, this message translates to:
  /// **'Different'**
  String get valuesDiffer;

  /// No description provided for @identicalQuestionsMerged.
  ///
  /// In en, this message translates to:
  /// **'The identical questions were merged into one shared question.'**
  String get identicalQuestionsMerged;

  /// No description provided for @firstCopy.
  ///
  /// In en, this message translates to:
  /// **'First item'**
  String get firstCopy;

  /// No description provided for @secondCopy.
  ///
  /// In en, this message translates to:
  /// **'Second item'**
  String get secondCopy;

  /// No description provided for @editFirstCopy.
  ///
  /// In en, this message translates to:
  /// **'Edit first'**
  String get editFirstCopy;

  /// No description provided for @editSecondCopy.
  ///
  /// In en, this message translates to:
  /// **'Edit second'**
  String get editSecondCopy;

  /// No description provided for @topicsAndQuestions.
  ///
  /// In en, this message translates to:
  /// **'Topics and questions'**
  String get topicsAndQuestions;

  /// No description provided for @questionMediaLabel.
  ///
  /// In en, this message translates to:
  /// **'Media attachment'**
  String get questionMediaLabel;

  /// No description provided for @noTopicsForComparison.
  ///
  /// In en, this message translates to:
  /// **'No topics'**
  String get noTopicsForComparison;

  /// No description provided for @topicList.
  ///
  /// In en, this message translates to:
  /// **'Topic list'**
  String get topicList;

  /// No description provided for @questionList.
  ///
  /// In en, this message translates to:
  /// **'Question list'**
  String get questionList;

  /// No description provided for @addQuiz.
  ///
  /// In en, this message translates to:
  /// **'Add quiz'**
  String get addQuiz;

  /// No description provided for @addTopic.
  ///
  /// In en, this message translates to:
  /// **'Add topic'**
  String get addTopic;

  /// No description provided for @addQuestion.
  ///
  /// In en, this message translates to:
  /// **'Add question'**
  String get addQuestion;

  /// No description provided for @gameStartError.
  ///
  /// In en, this message translates to:
  /// **'Could not start the game: {error}'**
  String gameStartError(Object error);

  /// No description provided for @addNewQuestion.
  ///
  /// In en, this message translates to:
  /// **'Create new question'**
  String get addNewQuestion;

  /// No description provided for @addNewTopic.
  ///
  /// In en, this message translates to:
  /// **'Create new topic'**
  String get addNewTopic;

  /// No description provided for @chooseQuestion.
  ///
  /// In en, this message translates to:
  /// **'Choose question'**
  String get chooseQuestion;

  /// No description provided for @chooseTopic.
  ///
  /// In en, this message translates to:
  /// **'Choose topic'**
  String get chooseTopic;

  /// No description provided for @chooseFromPool.
  ///
  /// In en, this message translates to:
  /// **'Choose from pool'**
  String get chooseFromPool;

  /// No description provided for @titleOfTopic.
  ///
  /// In en, this message translates to:
  /// **'Title of topic'**
  String get titleOfTopic;

  /// No description provided for @descriptionOfTopic.
  ///
  /// In en, this message translates to:
  /// **'Description of topic'**
  String get descriptionOfTopic;

  /// No description provided for @easyQuestion.
  ///
  /// In en, this message translates to:
  /// **'Easy question'**
  String get easyQuestion;

  /// No description provided for @hardQuestion.
  ///
  /// In en, this message translates to:
  /// **'Hard question'**
  String get hardQuestion;

  /// No description provided for @questionIsNotChosen.
  ///
  /// In en, this message translates to:
  /// **'Question is not chosen'**
  String get questionIsNotChosen;

  /// No description provided for @chooseQuestionButton.
  ///
  /// In en, this message translates to:
  /// **'Choose question'**
  String get chooseQuestionButton;

  /// No description provided for @titleOfQuiz.
  ///
  /// In en, this message translates to:
  /// **'Title of quiz'**
  String get titleOfQuiz;

  /// No description provided for @descriptionOfQuiz.
  ///
  /// In en, this message translates to:
  /// **'Description of quiz'**
  String get descriptionOfQuiz;

  /// No description provided for @attachedTopics.
  ///
  /// In en, this message translates to:
  /// **'Attached topics:'**
  String get attachedTopics;

  /// No description provided for @noTopicsAttached.
  ///
  /// In en, this message translates to:
  /// **'No topics attached yet. Choose from the pool or create a new one.'**
  String get noTopicsAttached;

  /// No description provided for @titleOfQuestion.
  ///
  /// In en, this message translates to:
  /// **'Text of question'**
  String get titleOfQuestion;

  /// No description provided for @answerOfQuestion.
  ///
  /// In en, this message translates to:
  /// **'Answer of question'**
  String get answerOfQuestion;

  /// No description provided for @attachImage.
  ///
  /// In en, this message translates to:
  /// **'Add image'**
  String get attachImage;

  /// No description provided for @attachVideo.
  ///
  /// In en, this message translates to:
  /// **'Add video'**
  String get attachVideo;

  /// No description provided for @attachAudio.
  ///
  /// In en, this message translates to:
  /// **'Add audio'**
  String get attachAudio;

  /// No description provided for @startSound.
  ///
  /// In en, this message translates to:
  /// **'Start sound'**
  String get startSound;

  /// No description provided for @questionSound.
  ///
  /// In en, this message translates to:
  /// **'Question sound'**
  String get questionSound;

  /// No description provided for @winnerSound.
  ///
  /// In en, this message translates to:
  /// **'Winner sound'**
  String get winnerSound;

  /// No description provided for @drawSound.
  ///
  /// In en, this message translates to:
  /// **'Draw sound'**
  String get drawSound;

  /// No description provided for @createMusicPattern.
  ///
  /// In en, this message translates to:
  /// **'Create or edit pattern'**
  String get createMusicPattern;

  /// No description provided for @musicSampleLibrary.
  ///
  /// In en, this message translates to:
  /// **'Music samples'**
  String get musicSampleLibrary;

  /// No description provided for @musicSamplesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the sample library.'**
  String get musicSamplesLoadError;

  /// No description provided for @musicSampleLibraryEmpty.
  ///
  /// In en, this message translates to:
  /// **'The sample library is empty.'**
  String get musicSampleLibraryEmpty;

  /// No description provided for @noMusicSamplesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No samples are available. Add samples from the Music samples screen on Home.'**
  String get noMusicSamplesAvailable;

  /// No description provided for @addMusicSample.
  ///
  /// In en, this message translates to:
  /// **'Add sample'**
  String get addMusicSample;

  /// No description provided for @builtInSample.
  ///
  /// In en, this message translates to:
  /// **'Built-in'**
  String get builtInSample;

  /// No description provided for @sampleKick.
  ///
  /// In en, this message translates to:
  /// **'Kick'**
  String get sampleKick;

  /// No description provided for @sampleSnare.
  ///
  /// In en, this message translates to:
  /// **'Snare'**
  String get sampleSnare;

  /// No description provided for @sampleClosedHat.
  ///
  /// In en, this message translates to:
  /// **'Closed hi-hat'**
  String get sampleClosedHat;

  /// No description provided for @sampleLowKick.
  ///
  /// In en, this message translates to:
  /// **'Low kick'**
  String get sampleLowKick;

  /// No description provided for @sampleOpenHat.
  ///
  /// In en, this message translates to:
  /// **'Open hi-hat'**
  String get sampleOpenHat;

  /// No description provided for @sampleClap.
  ///
  /// In en, this message translates to:
  /// **'Clap'**
  String get sampleClap;

  /// No description provided for @sampleLowTom.
  ///
  /// In en, this message translates to:
  /// **'Low tom'**
  String get sampleLowTom;

  /// No description provided for @samplePianoC4.
  ///
  /// In en, this message translates to:
  /// **'Piano C4'**
  String get samplePianoC4;

  /// No description provided for @sampleTrumpetC4.
  ///
  /// In en, this message translates to:
  /// **'Trumpet C4'**
  String get sampleTrumpetC4;

  /// No description provided for @sampleTromboneG3.
  ///
  /// In en, this message translates to:
  /// **'Trombone G3'**
  String get sampleTromboneG3;

  /// No description provided for @sampleFluteC5.
  ///
  /// In en, this message translates to:
  /// **'Flute C5'**
  String get sampleFluteC5;

  /// No description provided for @sampleMarimbaC5.
  ///
  /// In en, this message translates to:
  /// **'Marimba C5'**
  String get sampleMarimbaC5;

  /// No description provided for @sampleStringsC4.
  ///
  /// In en, this message translates to:
  /// **'Strings C4'**
  String get sampleStringsC4;

  /// No description provided for @sampleSynthBassC2.
  ///
  /// In en, this message translates to:
  /// **'Synth bass C2'**
  String get sampleSynthBassC2;

  /// No description provided for @createPattern.
  ///
  /// In en, this message translates to:
  /// **'Create pattern'**
  String get createPattern;

  /// No description provided for @savedPattern.
  ///
  /// In en, this message translates to:
  /// **'Pattern'**
  String get savedPattern;

  /// No description provided for @savedPatternDescription.
  ///
  /// In en, this message translates to:
  /// **'Pattern · {tempo} BPM · {bars} bars'**
  String savedPatternDescription(int tempo, int bars);

  /// No description provided for @samplePreviewRepeatHint.
  ///
  /// In en, this message translates to:
  /// **'Sample previews repeat with a short pause until you stop them.'**
  String get samplePreviewRepeatHint;

  /// No description provided for @chooseSoundtrack.
  ///
  /// In en, this message translates to:
  /// **'Choose a sound'**
  String get chooseSoundtrack;

  /// No description provided for @chooseAudioFile.
  ///
  /// In en, this message translates to:
  /// **'Choose audio file…'**
  String get chooseAudioFile;

  /// No description provided for @backgroundMusic.
  ///
  /// In en, this message translates to:
  /// **'Background music'**
  String get backgroundMusic;

  /// No description provided for @chooseBackgroundMusic.
  ///
  /// In en, this message translates to:
  /// **'Choose background music…'**
  String get chooseBackgroundMusic;

  /// No description provided for @previewBackgroundMusic.
  ///
  /// In en, this message translates to:
  /// **'Preview background music at the selected volume'**
  String get previewBackgroundMusic;

  /// No description provided for @backgroundMusicHint.
  ///
  /// In en, this message translates to:
  /// **'Plays continuously during the quiz. Special sounds temporarily lower the background music; it is muted while audio or video question media is shown.'**
  String get backgroundMusicHint;

  /// No description provided for @pauseBackgroundMusic.
  ///
  /// In en, this message translates to:
  /// **'Pause background music'**
  String get pauseBackgroundMusic;

  /// No description provided for @resumeBackgroundMusic.
  ///
  /// In en, this message translates to:
  /// **'Resume background music'**
  String get resumeBackgroundMusic;

  /// No description provided for @couldNotChangeBackgroundMusic.
  ///
  /// In en, this message translates to:
  /// **'Could not change background music playback: {error}'**
  String couldNotChangeBackgroundMusic(Object error);

  /// No description provided for @percentLabel.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String percentLabel(int percent);

  /// No description provided for @couldNotPreviewBackgroundMusic.
  ///
  /// In en, this message translates to:
  /// **'Could not preview background music: {error}'**
  String couldNotPreviewBackgroundMusic(Object error);

  /// No description provided for @previewPattern.
  ///
  /// In en, this message translates to:
  /// **'Preview pattern'**
  String get previewPattern;

  /// No description provided for @stopPreview.
  ///
  /// In en, this message translates to:
  /// **'Stop preview'**
  String get stopPreview;

  /// No description provided for @savePatternAndAddToLibrary.
  ///
  /// In en, this message translates to:
  /// **'Save pattern for reuse'**
  String get savePatternAndAddToLibrary;

  /// No description provided for @removeSample.
  ///
  /// In en, this message translates to:
  /// **'Remove sample'**
  String get removeSample;

  /// No description provided for @removeSampleConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Remove {sampleName} from the sample library? Existing patterns that use it will continue to work.'**
  String removeSampleConfirmation(Object sampleName);

  /// No description provided for @musicPatternEditorTitle.
  ///
  /// In en, this message translates to:
  /// **'Music pattern'**
  String get musicPatternEditorTitle;

  /// No description provided for @customPattern.
  ///
  /// In en, this message translates to:
  /// **'Custom pattern'**
  String get customPattern;

  /// No description provided for @patternName.
  ///
  /// In en, this message translates to:
  /// **'Pattern name'**
  String get patternName;

  /// No description provided for @patternNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name for the pattern'**
  String get patternNameRequired;

  /// No description provided for @patternNotation.
  ///
  /// In en, this message translates to:
  /// **'Pattern notation'**
  String get patternNotation;

  /// No description provided for @patternNotationHelp.
  ///
  /// In en, this message translates to:
  /// **'Declare tempo, bars, and sample symbols before ---. Each row is a parallel lane with bars × 16 steps. Separate cells with spaces or write them compactly; declared aliases are matched longest-first. Use K9 for a sample at strength 9 and . for silence.'**
  String get patternNotationHelp;

  /// No description provided for @patternInvalid.
  ///
  /// In en, this message translates to:
  /// **'Pattern syntax is invalid'**
  String get patternInvalid;

  /// No description provided for @patternSyntaxError.
  ///
  /// In en, this message translates to:
  /// **'Pattern could not be parsed: {error}'**
  String patternSyntaxError(Object error);

  /// No description provided for @patternSamples.
  ///
  /// In en, this message translates to:
  /// **'Samples'**
  String get patternSamples;

  /// No description provided for @patternSamplesAppearAfterValidNotation.
  ///
  /// In en, this message translates to:
  /// **'Valid sample declarations appear here.'**
  String get patternSamplesAppearAfterValidNotation;

  /// No description provided for @patternSampleNotSelected.
  ///
  /// In en, this message translates to:
  /// **'No sample selected'**
  String get patternSampleNotSelected;

  /// No description provided for @choosePatternSample.
  ///
  /// In en, this message translates to:
  /// **'Choose sample'**
  String get choosePatternSample;

  /// No description provided for @patternSamplesMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose an audio sample for: {samples}'**
  String patternSamplesMissing(Object samples);

  /// No description provided for @savePattern.
  ///
  /// In en, this message translates to:
  /// **'Save pattern'**
  String get savePattern;

  /// No description provided for @playStartSound.
  ///
  /// In en, this message translates to:
  /// **'Play start sound'**
  String get playStartSound;

  /// No description provided for @playAudio.
  ///
  /// In en, this message translates to:
  /// **'Play audio'**
  String get playAudio;

  /// No description provided for @pauseAudio.
  ///
  /// In en, this message translates to:
  /// **'Pause audio'**
  String get pauseAudio;

  /// No description provided for @removeAttachment.
  ///
  /// In en, this message translates to:
  /// **'Remove attachment'**
  String get removeAttachment;

  /// No description provided for @noAttachment.
  ///
  /// In en, this message translates to:
  /// **'No media attached'**
  String get noAttachment;

  /// No description provided for @attachedFile.
  ///
  /// In en, this message translates to:
  /// **'Attached: {fileName}'**
  String attachedFile(Object fileName);

  /// No description provided for @imageTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Image must be no larger than {maxSizeMb} MB'**
  String imageTooLarge(int maxSizeMb);

  /// No description provided for @mediaSelectionError.
  ///
  /// In en, this message translates to:
  /// **'Could not select media: {error}'**
  String mediaSelectionError(Object error);

  /// No description provided for @mediaUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Media file is unavailable'**
  String get mediaUnavailable;

  /// No description provided for @mediaPlaybackError.
  ///
  /// In en, this message translates to:
  /// **'Could not play media: {error}'**
  String mediaPlaybackError(Object error);

  /// No description provided for @enterQuestionText.
  ///
  /// In en, this message translates to:
  /// **'Enter question text; it can\'t be empty'**
  String get enterQuestionText;

  /// No description provided for @enterQuestionAnswer.
  ///
  /// In en, this message translates to:
  /// **'Enter the answer; it can\'t be empty'**
  String get enterQuestionAnswer;

  /// No description provided for @questionTextRequired.
  ///
  /// In en, this message translates to:
  /// **'Question text can\'t be empty'**
  String get questionTextRequired;

  /// No description provided for @questionAnswerRequired.
  ///
  /// In en, this message translates to:
  /// **'Question answer can\'t be empty'**
  String get questionAnswerRequired;

  /// No description provided for @enterQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter quiz title; it can\'t be empty'**
  String get enterQuizTitle;

  /// No description provided for @quizTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Quiz title can\'t be empty'**
  String get quizTitleRequired;

  /// No description provided for @enterTopicTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter topic title; it can\'t be empty'**
  String get enterTopicTitle;

  /// No description provided for @topicTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Topic title can\'t be empty'**
  String get topicTitleRequired;

  /// No description provided for @missingEasyQuestion.
  ///
  /// In en, this message translates to:
  /// **'Can\'t save a topic without an easy question'**
  String get missingEasyQuestion;

  /// No description provided for @missingHardQuestion.
  ///
  /// In en, this message translates to:
  /// **'Can\'t save a topic without a hard question'**
  String get missingHardQuestion;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @savedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Saved successfully'**
  String get savedSuccessfully;

  /// No description provided for @setupGameSession.
  ///
  /// In en, this message translates to:
  /// **'Set up game session: {quizTitle}'**
  String setupGameSession(Object quizTitle);

  /// No description provided for @easyQuestionPoints.
  ///
  /// In en, this message translates to:
  /// **'Easy question points'**
  String get easyQuestionPoints;

  /// No description provided for @hardQuestionPoints.
  ///
  /// In en, this message translates to:
  /// **'Hard question points'**
  String get hardQuestionPoints;

  /// No description provided for @enterPositiveNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a number greater than zero'**
  String get enterPositiveNumber;

  /// No description provided for @teams.
  ///
  /// In en, this message translates to:
  /// **'Teams:'**
  String get teams;

  /// No description provided for @addTeam.
  ///
  /// In en, this message translates to:
  /// **'Add team'**
  String get addTeam;

  /// No description provided for @teamName.
  ///
  /// In en, this message translates to:
  /// **'Team {number}'**
  String teamName(int number);

  /// No description provided for @teamNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name of team {number}'**
  String teamNameLabel(int number);

  /// No description provided for @teamNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Team name can\'t be empty'**
  String get teamNameRequired;

  /// No description provided for @projectorOn.
  ///
  /// In en, this message translates to:
  /// **'Projector ON'**
  String get projectorOn;

  /// No description provided for @projectorOff.
  ///
  /// In en, this message translates to:
  /// **'Projector OFF'**
  String get projectorOff;

  /// No description provided for @couldNotActivateProjector.
  ///
  /// In en, this message translates to:
  /// **'Can\'t activate projector: {error}'**
  String couldNotActivateProjector(Object error);

  /// No description provided for @gameTitle.
  ///
  /// In en, this message translates to:
  /// **'Game \'{quizTitle}\''**
  String gameTitle(Object quizTitle);

  /// No description provided for @announceWinner.
  ///
  /// In en, this message translates to:
  /// **'Announce winner'**
  String get announceWinner;

  /// No description provided for @couldNotAnnounceWinner.
  ///
  /// In en, this message translates to:
  /// **'Could not announce the winner: {error}'**
  String couldNotAnnounceWinner(Object error);

  /// No description provided for @undoLastAction.
  ///
  /// In en, this message translates to:
  /// **'Undo last action (Ctrl+Z)'**
  String get undoLastAction;

  /// No description provided for @actionUndone.
  ///
  /// In en, this message translates to:
  /// **'Last action undone'**
  String get actionUndone;

  /// No description provided for @couldNotUndoAction.
  ///
  /// In en, this message translates to:
  /// **'Could not undo the action: {error}'**
  String couldNotUndoAction(Object error);

  /// No description provided for @redoLastAction.
  ///
  /// In en, this message translates to:
  /// **'Redo last undone action (Ctrl+Y)'**
  String get redoLastAction;

  /// No description provided for @actionRedone.
  ///
  /// In en, this message translates to:
  /// **'Action redone'**
  String get actionRedone;

  /// No description provided for @couldNotRedoAction.
  ///
  /// In en, this message translates to:
  /// **'Could not redo the action: {error}'**
  String couldNotRedoAction(Object error);

  /// No description provided for @closeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Close question'**
  String get closeQuestion;

  /// No description provided for @gameLoading.
  ///
  /// In en, this message translates to:
  /// **'Game loading'**
  String get gameLoading;

  /// No description provided for @gameLoadingError.
  ///
  /// In en, this message translates to:
  /// **'Game loading error'**
  String get gameLoadingError;

  /// No description provided for @noGameFound.
  ///
  /// In en, this message translates to:
  /// **'No game found to start'**
  String get noGameFound;

  /// No description provided for @noTopicsInQuiz.
  ///
  /// In en, this message translates to:
  /// **'No topics in this quiz'**
  String get noTopicsInQuiz;

  /// No description provided for @questionLabel.
  ///
  /// In en, this message translates to:
  /// **'Question:'**
  String get questionLabel;

  /// No description provided for @answerLabel.
  ///
  /// In en, this message translates to:
  /// **'Answer:'**
  String get answerLabel;

  /// No description provided for @activeQuestionTitle.
  ///
  /// In en, this message translates to:
  /// **'{topic} • {difficulty} question'**
  String activeQuestionTitle(Object topic, Object difficulty);

  /// No description provided for @activeQuestionWithPoints.
  ///
  /// In en, this message translates to:
  /// **'{difficulty} question ({points}🏆)'**
  String activeQuestionWithPoints(Object difficulty, int points);

  /// No description provided for @scoresOfTeams.
  ///
  /// In en, this message translates to:
  /// **'Scores of teams'**
  String get scoresOfTeams;

  /// No description provided for @easy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get easy;

  /// No description provided for @hard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get hard;

  /// No description provided for @loadingGame.
  ///
  /// In en, this message translates to:
  /// **'Loading game...'**
  String get loadingGame;

  /// No description provided for @winner.
  ///
  /// In en, this message translates to:
  /// **'Winner'**
  String get winner;

  /// No description provided for @tie.
  ///
  /// In en, this message translates to:
  /// **'It\'s a tie!'**
  String get tie;

  /// No description provided for @noWinnerAvailable.
  ///
  /// In en, this message translates to:
  /// **'No winner available'**
  String get noWinnerAvailable;

  /// No description provided for @points.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 point} other{{count} points}}'**
  String points(int count);

  /// No description provided for @cannotLoadElements.
  ///
  /// In en, this message translates to:
  /// **'Can\'t load elements'**
  String get cannotLoadElements;

  /// No description provided for @emptyList.
  ///
  /// In en, this message translates to:
  /// **'List of elements is empty'**
  String get emptyList;

  /// No description provided for @databaseError.
  ///
  /// In en, this message translates to:
  /// **'Database error:\n{error}'**
  String databaseError(Object error);

  /// No description provided for @answerForQuestion.
  ///
  /// In en, this message translates to:
  /// **'Answer: {answer}'**
  String answerForQuestion(Object answer);

  /// No description provided for @quizItem.
  ///
  /// In en, this message translates to:
  /// **'quiz'**
  String get quizItem;

  /// No description provided for @topicItem.
  ///
  /// In en, this message translates to:
  /// **'topic'**
  String get topicItem;

  /// No description provided for @questionItem.
  ///
  /// In en, this message translates to:
  /// **'question'**
  String get questionItem;

  /// No description provided for @deleting.
  ///
  /// In en, this message translates to:
  /// **'Deleting'**
  String get deleting;

  /// No description provided for @deleteConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {itemType}:\n\'{itemName}\'?'**
  String deleteConfirmation(Object itemType, Object itemName);

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @cascadeDelete.
  ///
  /// In en, this message translates to:
  /// **'Cascade delete'**
  String get cascadeDelete;

  /// No description provided for @cascadeDeleteWarning.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes “{itemName}” and any related items and media that are not used elsewhere. Shared items will be kept. This action cannot be undone.'**
  String cascadeDeleteWarning(Object itemName);

  /// No description provided for @itemDeleted.
  ///
  /// In en, this message translates to:
  /// **'Item deleted successfully'**
  String get itemDeleted;

  /// No description provided for @deleteError.
  ///
  /// In en, this message translates to:
  /// **'Delete error: {error}'**
  String deleteError(Object error);

  /// No description provided for @presenterShortcutsTitle.
  ///
  /// In en, this message translates to:
  /// **'Presenter keyboard shortcuts'**
  String get presenterShortcutsTitle;

  /// No description provided for @presenterShortcutsDescription.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts work only in the game-control window. They are ignored while typing or when a dialog is open.'**
  String get presenterShortcutsDescription;

  /// No description provided for @shortcutActivateQuestion.
  ///
  /// In en, this message translates to:
  /// **'Open the focused question'**
  String get shortcutActivateQuestion;

  /// No description provided for @shortcutCloseQuestion.
  ///
  /// In en, this message translates to:
  /// **'Close the active question'**
  String get shortcutCloseQuestion;

  /// No description provided for @shortcutToggleTimer.
  ///
  /// In en, this message translates to:
  /// **'Start or pause the question timer'**
  String get shortcutToggleTimer;

  /// No description provided for @shortcutResetTimer.
  ///
  /// In en, this message translates to:
  /// **'Reset the question timer'**
  String get shortcutResetTimer;

  /// No description provided for @shortcutPlayStartSound.
  ///
  /// In en, this message translates to:
  /// **'Play the start sound'**
  String get shortcutPlayStartSound;

  /// No description provided for @shortcutStopSound.
  ///
  /// In en, this message translates to:
  /// **'Stop the current sound'**
  String get shortcutStopSound;

  /// No description provided for @shortcutKeySpace.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get shortcutKeySpace;

  /// No description provided for @recordPresenterShortcut.
  ///
  /// In en, this message translates to:
  /// **'Record shortcut'**
  String get recordPresenterShortcut;

  /// No description provided for @pressShortcutNow.
  ///
  /// In en, this message translates to:
  /// **'Press the key or key combination to use.'**
  String get pressShortcutNow;

  /// No description provided for @shortcutConflict.
  ///
  /// In en, this message translates to:
  /// **'This shortcut conflicts with another action or reserved Undo/Redo keys.'**
  String get shortcutConflict;

  /// No description provided for @resetPresenterShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Restore default shortcuts'**
  String get resetPresenterShortcuts;

  /// No description provided for @questionTimerDuration.
  ///
  /// In en, this message translates to:
  /// **'Question timer duration'**
  String get questionTimerDuration;

  /// No description provided for @questionTimerDurationOption.
  ///
  /// In en, this message translates to:
  /// **'{seconds} seconds'**
  String questionTimerDurationOption(int seconds);

  /// No description provided for @questionTimerLabel.
  ///
  /// In en, this message translates to:
  /// **'Question timer'**
  String get questionTimerLabel;

  /// No description provided for @startQuestionTimer.
  ///
  /// In en, this message translates to:
  /// **'Start timer'**
  String get startQuestionTimer;

  /// No description provided for @pauseQuestionTimer.
  ///
  /// In en, this message translates to:
  /// **'Pause timer'**
  String get pauseQuestionTimer;

  /// No description provided for @resetQuestionTimer.
  ///
  /// In en, this message translates to:
  /// **'Reset timer'**
  String get resetQuestionTimer;

  /// No description provided for @couldNotUpdateQuestionTimer.
  ///
  /// In en, this message translates to:
  /// **'Could not update the question timer: {error}'**
  String couldNotUpdateQuestionTimer(Object error);

  /// No description provided for @quizPreflightTitle.
  ///
  /// In en, this message translates to:
  /// **'Review quiz before starting'**
  String get quizPreflightTitle;

  /// No description provided for @patternTemplatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Start from a pattern template'**
  String get patternTemplatesTitle;

  /// No description provided for @choosePatternTemplate.
  ///
  /// In en, this message translates to:
  /// **'Use a template'**
  String get choosePatternTemplate;

  /// No description provided for @builtInPatternTemplates.
  ///
  /// In en, this message translates to:
  /// **'Genre presets'**
  String get builtInPatternTemplates;

  /// No description provided for @patternTemplateDescription.
  ///
  /// In en, this message translates to:
  /// **'A new editable copy; the preset stays unchanged.'**
  String get patternTemplateDescription;

  /// No description provided for @savedPatternsAsTemplates.
  ///
  /// In en, this message translates to:
  /// **'Your saved patterns'**
  String get savedPatternsAsTemplates;

  /// No description provided for @noSavedPatternTemplates.
  ///
  /// In en, this message translates to:
  /// **'No saved patterns yet. Save one from the pattern editor to reuse it.'**
  String get noSavedPatternTemplates;

  /// No description provided for @patternPresetJazz.
  ///
  /// In en, this message translates to:
  /// **'Jazz'**
  String get patternPresetJazz;

  /// No description provided for @patternPresetRetro.
  ///
  /// In en, this message translates to:
  /// **'Retro'**
  String get patternPresetRetro;

  /// No description provided for @patternPresetDetective.
  ///
  /// In en, this message translates to:
  /// **'Detective'**
  String get patternPresetDetective;

  /// No description provided for @patternTemplateSampleUnavailable.
  ///
  /// In en, this message translates to:
  /// **'A built-in sample required by this preset is unavailable.'**
  String get patternTemplateSampleUnavailable;

  /// No description provided for @patternCopyOf.
  ///
  /// In en, this message translates to:
  /// **'Copy of {name}'**
  String patternCopyOf(Object name);

  /// No description provided for @quizPreflightDescription.
  ///
  /// In en, this message translates to:
  /// **'We found items you may want to review. You can go back or continue anyway.'**
  String get quizPreflightDescription;

  /// No description provided for @quizPreflightNoTopics.
  ///
  /// In en, this message translates to:
  /// **'This quiz has no topics.'**
  String get quizPreflightNoTopics;

  /// No description provided for @quizPreflightEmptyTopic.
  ///
  /// In en, this message translates to:
  /// **'Topic “{topic}” has a blank title or no questions.'**
  String quizPreflightEmptyTopic(Object topic);

  /// No description provided for @quizPreflightEmptyQuestion.
  ///
  /// In en, this message translates to:
  /// **'The {difficulty} question in “{topic}” is empty.'**
  String quizPreflightEmptyQuestion(Object topic, Object difficulty);

  /// No description provided for @quizPreflightDuplicateQuestion.
  ///
  /// In en, this message translates to:
  /// **'“{question}” appears more than once: {locations}.'**
  String quizPreflightDuplicateQuestion(Object question, Object locations);

  /// No description provided for @quizPreflightMissingMedia.
  ///
  /// In en, this message translates to:
  /// **'Media file “{file}” is missing at {location}.'**
  String quizPreflightMissingMedia(Object file, Object location);

  /// No description provided for @quizPreflightInvalidPattern.
  ///
  /// In en, this message translates to:
  /// **'Pattern “{file}” is invalid in the {location} soundtrack.'**
  String quizPreflightInvalidPattern(Object file, Object location);

  /// No description provided for @untitledTopic.
  ///
  /// In en, this message translates to:
  /// **'Unnamed topic'**
  String get untitledTopic;

  /// No description provided for @backToQuiz.
  ///
  /// In en, this message translates to:
  /// **'Review quiz'**
  String get backToQuiz;

  /// No description provided for @continueAnyway.
  ///
  /// In en, this message translates to:
  /// **'Continue anyway'**
  String get continueAnyway;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
