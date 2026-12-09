import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'KangoOS'**
  String get appTitle;

  /// No description provided for @workspaceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Local work memory'**
  String get workspaceSubtitle;

  /// No description provided for @memoryReady.
  ///
  /// In en, this message translates to:
  /// **'MEMORY READY'**
  String get memoryReady;

  /// No description provided for @memorySources.
  ///
  /// In en, this message translates to:
  /// **'SNIPPETS + ACTIVITY + LTM'**
  String get memorySources;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'SHORTCUTS'**
  String get quickActions;

  /// No description provided for @nowLabel.
  ///
  /// In en, this message translates to:
  /// **'NOW'**
  String get nowLabel;

  /// No description provided for @personalArchive.
  ///
  /// In en, this message translates to:
  /// **'PERSONAL ARCHIVE'**
  String get personalArchive;

  /// No description provided for @localMemory.
  ///
  /// In en, this message translates to:
  /// **'Local memory'**
  String get localMemory;

  /// No description provided for @captureActiveStatus.
  ///
  /// In en, this message translates to:
  /// **'Capture active'**
  String get captureActiveStatus;

  /// No description provided for @capturePausedStatus.
  ///
  /// In en, this message translates to:
  /// **'Capture paused'**
  String get capturePausedStatus;

  /// No description provided for @ptBrStatus.
  ///
  /// In en, this message translates to:
  /// **'Replies in PT-BR'**
  String get ptBrStatus;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @chatRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Request failed: {error}'**
  String chatRequestFailed(String error);

  /// No description provided for @commonUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// No description provided for @activityDeleted.
  ///
  /// In en, this message translates to:
  /// **'Activity entry deleted.'**
  String get activityDeleted;

  /// No description provided for @deleteSnippetTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this snippet?'**
  String get deleteSnippetTitle;

  /// No description provided for @deleteSnippetBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will be gone for good unless you have an export.'**
  String deleteSnippetBody(String title);

  /// No description provided for @deleteConversationTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this conversation?'**
  String get deleteConversationTitle;

  /// No description provided for @deleteConversationBody.
  ///
  /// In en, this message translates to:
  /// **'\"{preview}\" and every message in it will be deleted.'**
  String deleteConversationBody(String preview);

  /// No description provided for @discardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard your changes?'**
  String get discardChangesTitle;

  /// No description provided for @discardChangesBody.
  ///
  /// In en, this message translates to:
  /// **'This snippet has edits you have not saved yet.'**
  String get discardChangesBody;

  /// No description provided for @discardChangesConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardChangesConfirm;

  /// No description provided for @snippetTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'A title is required.'**
  String get snippetTitleRequired;

  /// No description provided for @snippetContentRequired.
  ///
  /// In en, this message translates to:
  /// **'Some code is required.'**
  String get snippetContentRequired;

  /// No description provided for @startupErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'KangoOS could not start'**
  String get startupErrorTitle;

  /// No description provided for @startupErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Something failed before the window could open: the OS credential store, the encrypted database, or the tray icon. The details below say which.'**
  String get startupErrorBody;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// No description provided for @commonEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get commonEnable;

  /// No description provided for @commonNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get commonNotNow;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved'**
  String get settingsSaved;

  /// No description provided for @tabSnippets.
  ///
  /// In en, this message translates to:
  /// **'Snippets'**
  String get tabSnippets;

  /// No description provided for @tabActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get tabActivity;

  /// No description provided for @tabTimeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get tabTimeline;

  /// No description provided for @newSnippet.
  ///
  /// In en, this message translates to:
  /// **'New snippet'**
  String get newSnippet;

  /// No description provided for @editSnippet.
  ///
  /// In en, this message translates to:
  /// **'Edit snippet'**
  String get editSnippet;

  /// No description provided for @generateDayRecap.
  ///
  /// In en, this message translates to:
  /// **'Generate day recap'**
  String get generateDayRecap;

  /// No description provided for @filterSnippets.
  ///
  /// In en, this message translates to:
  /// **'Filter snippets'**
  String get filterSnippets;

  /// No description provided for @filterSnippetsSemantic.
  ///
  /// In en, this message translates to:
  /// **'Filter snippets (semantic)'**
  String get filterSnippetsSemantic;

  /// No description provided for @switchToKeywordSearch.
  ///
  /// In en, this message translates to:
  /// **'Switch to keyword search'**
  String get switchToKeywordSearch;

  /// No description provided for @switchToSemanticSearch.
  ///
  /// In en, this message translates to:
  /// **'Switch to semantic search'**
  String get switchToSemanticSearch;

  /// No description provided for @noSnippetsYet.
  ///
  /// In en, this message translates to:
  /// **'No snippets yet. Tap + to add one.'**
  String get noSnippetsYet;

  /// No description provided for @noActivityYet.
  ///
  /// In en, this message translates to:
  /// **'No activity captured yet.'**
  String get noActivityYet;

  /// No description provided for @noSummariesYet.
  ///
  /// In en, this message translates to:
  /// **'No summaries yet. Automatic recaps show up here every 20 minutes of captured activity, or tap the sparkle to generate one now.'**
  String get noSummariesYet;

  /// No description provided for @summaryAutoRecap.
  ///
  /// In en, this message translates to:
  /// **'Auto recap'**
  String get summaryAutoRecap;

  /// No description provided for @summaryDayRecap.
  ///
  /// In en, this message translates to:
  /// **'Day recap'**
  String get summaryDayRecap;

  /// No description provided for @summaryMemory.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get summaryMemory;

  /// No description provided for @dayRecapGenerated.
  ///
  /// In en, this message translates to:
  /// **'Day recap generated.'**
  String get dayRecapGenerated;

  /// No description provided for @dayRecapNoActivity.
  ///
  /// In en, this message translates to:
  /// **'No activity captured today yet.'**
  String get dayRecapNoActivity;

  /// No description provided for @dayRecapLlmFailed.
  ///
  /// In en, this message translates to:
  /// **'Day recap failed: could not reach the LLM.'**
  String get dayRecapLlmFailed;

  /// No description provided for @dayRecapCancelled.
  ///
  /// In en, this message translates to:
  /// **'Day recap stopped.'**
  String get dayRecapCancelled;

  /// No description provided for @llmTimedOut.
  ///
  /// In en, this message translates to:
  /// **'the model did not respond in {seconds} seconds'**
  String llmTimedOut(int seconds);

  /// No description provided for @stopGenerating.
  ///
  /// In en, this message translates to:
  /// **'Stop generating'**
  String get stopGenerating;

  /// No description provided for @thinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get thinking;

  /// No description provided for @copyToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy to clipboard'**
  String get copyToClipboard;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard.'**
  String get copiedToClipboard;

  /// No description provided for @semanticSearchFailed.
  ///
  /// In en, this message translates to:
  /// **'Semantic search failed: {error}'**
  String semanticSearchFailed(String error);

  /// No description provided for @snippetTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get snippetTitle;

  /// No description provided for @snippetLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language (optional)'**
  String get snippetLanguage;

  /// No description provided for @snippetTags.
  ///
  /// In en, this message translates to:
  /// **'Tags (comma-separated)'**
  String get snippetTags;

  /// No description provided for @snippetCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get snippetCode;

  /// No description provided for @suggestTagsViaLlm.
  ///
  /// In en, this message translates to:
  /// **'Suggest tags via LLM'**
  String get suggestTagsViaLlm;

  /// No description provided for @noTagsSuggested.
  ///
  /// In en, this message translates to:
  /// **'No tags suggested.'**
  String get noTagsSuggested;

  /// No description provided for @tagSuggestionFailed.
  ///
  /// In en, this message translates to:
  /// **'Tag suggestion failed: {error}'**
  String tagSuggestionFailed(String error);

  /// No description provided for @setModelFirst.
  ///
  /// In en, this message translates to:
  /// **'Set a model in LLM settings first.'**
  String get setModelFirst;

  /// No description provided for @setApiKeyFirst.
  ///
  /// In en, this message translates to:
  /// **'Set an API key in LLM settings first.'**
  String get setApiKeyFirst;

  /// No description provided for @llmSettings.
  ///
  /// In en, this message translates to:
  /// **'LLM settings'**
  String get llmSettings;

  /// No description provided for @llmProvider.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get llmProvider;

  /// No description provided for @llmModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get llmModel;

  /// No description provided for @llmApiKey.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get llmApiKey;

  /// No description provided for @llmBaseUrl.
  ///
  /// In en, this message translates to:
  /// **'Base URL (optional)'**
  String get llmBaseUrl;

  /// No description provided for @embeddingModel.
  ///
  /// In en, this message translates to:
  /// **'Embedding model'**
  String get embeddingModel;

  /// No description provided for @embeddingModelHint.
  ///
  /// In en, this message translates to:
  /// **'Used for semantic search. Runs on the Ollama server above; the model must be pulled there.'**
  String get embeddingModelHint;

  /// No description provided for @llmReasoningMode.
  ///
  /// In en, this message translates to:
  /// **'Reasoning mode'**
  String get llmReasoningMode;

  /// No description provided for @llmReasoningHint.
  ///
  /// In en, this message translates to:
  /// **'Only takes effect on reasoning-capable models.'**
  String get llmReasoningHint;

  /// No description provided for @providerOllama.
  ///
  /// In en, this message translates to:
  /// **'Ollama (local)'**
  String get providerOllama;

  /// No description provided for @providerAnthropic.
  ///
  /// In en, this message translates to:
  /// **'Anthropic'**
  String get providerAnthropic;

  /// No description provided for @providerOpenAi.
  ///
  /// In en, this message translates to:
  /// **'OpenAI'**
  String get providerOpenAi;

  /// No description provided for @providerGemini.
  ///
  /// In en, this message translates to:
  /// **'Gemini'**
  String get providerGemini;

  /// No description provided for @reasoningFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get reasoningFast;

  /// No description provided for @reasoningBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get reasoningBalanced;

  /// No description provided for @reasoningExtraThinking.
  ///
  /// In en, this message translates to:
  /// **'Extra thinking'**
  String get reasoningExtraThinking;

  /// No description provided for @serverSync.
  ///
  /// In en, this message translates to:
  /// **'Server sync'**
  String get serverSync;

  /// No description provided for @serverSyncDescription.
  ///
  /// In en, this message translates to:
  /// **'Sync snippets with a self-hosted KangoOS server. Snippets only: captured activity and chat history stay on this device.'**
  String get serverSyncDescription;

  /// No description provided for @serverUrl.
  ///
  /// In en, this message translates to:
  /// **'Server URL'**
  String get serverUrl;

  /// No description provided for @serverApiToken.
  ///
  /// In en, this message translates to:
  /// **'API token'**
  String get serverApiToken;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncInvalidUrl.
  ///
  /// In en, this message translates to:
  /// **'That is not a valid server URL. Use something like https://kango.example.com.'**
  String get syncInvalidUrl;

  /// No description provided for @syncUnsupportedScheme.
  ///
  /// In en, this message translates to:
  /// **'Only http and https server URLs are supported.'**
  String get syncUnsupportedScheme;

  /// No description provided for @syncInsecureTitle.
  ///
  /// In en, this message translates to:
  /// **'Send the token over plain HTTP?'**
  String get syncInsecureTitle;

  /// No description provided for @syncInsecureBody.
  ///
  /// In en, this message translates to:
  /// **'{host} is not on this machine, and http sends your API token and every snippet in cleartext. Anyone on the network path can read them. Use https, or a tunnel such as Tailscale or WireGuard.'**
  String syncInsecureBody(String host);

  /// No description provided for @syncInsecureContinue.
  ///
  /// In en, this message translates to:
  /// **'Sync anyway'**
  String get syncInsecureContinue;

  /// No description provided for @syncSetUrlAndTokenFirst.
  ///
  /// In en, this message translates to:
  /// **'Set a server URL and API token first.'**
  String get syncSetUrlAndTokenFirst;

  /// No description provided for @syncSucceeded.
  ///
  /// In en, this message translates to:
  /// **'Synced: {pushed} pushed, {pulled} pulled, {updated} updated, {deleted} deleted.'**
  String syncSucceeded(int pushed, int pulled, int updated, int deleted);

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed: {error}'**
  String syncFailed(String error);

  /// No description provided for @activityCapture.
  ///
  /// In en, this message translates to:
  /// **'Activity capture'**
  String get activityCapture;

  /// No description provided for @captureConsentBody.
  ///
  /// In en, this message translates to:
  /// **'KangoOS can record the app and window title you have focused, to build a timeline of your work.'**
  String get captureConsentBody;

  /// No description provided for @captureConsentPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Captured data stays on this device by default. Sending activity to a remote model for automatic summaries requires a separate opt-in in capture settings.'**
  String get captureConsentPrivacy;

  /// No description provided for @launchAtStartup.
  ///
  /// In en, this message translates to:
  /// **'Launch KangoOS at startup'**
  String get launchAtStartup;

  /// No description provided for @launchAtStartupDescription.
  ///
  /// In en, this message translates to:
  /// **'Starts KangoOS minimized to the tray when you sign in, so capture runs without opening the window.'**
  String get launchAtStartupDescription;

  /// No description provided for @captureActiveWindow.
  ///
  /// In en, this message translates to:
  /// **'Capture active window'**
  String get captureActiveWindow;

  /// No description provided for @captureActiveWindowDescription.
  ///
  /// In en, this message translates to:
  /// **'Records the app and window title every few seconds while KangoOS is open.'**
  String get captureActiveWindowDescription;

  /// No description provided for @captureBrowserUrls.
  ///
  /// In en, this message translates to:
  /// **'Capture browser URLs'**
  String get captureBrowserUrls;

  /// No description provided for @captureBrowserUrlsDescription.
  ///
  /// In en, this message translates to:
  /// **'Also records the active tab\'s URL for Chrome/Edge/Brave/Safari. This is content, not just metadata: off by default. On Windows/Linux this reads the address bar via accessibility APIs (best-effort, may not always work); on macOS it requires granting Accessibility permission to KangoOS.'**
  String get captureBrowserUrlsDescription;

  /// No description provided for @captureVisibleText.
  ///
  /// In en, this message translates to:
  /// **'Capture visible text (experimental)'**
  String get captureVisibleText;

  /// No description provided for @captureVisibleTextDescription.
  ///
  /// In en, this message translates to:
  /// **'Also records the text you were focused on (e.g. what a text field contains), via Windows UI Automation. Runs in a separate helper process so a crash there never affects KangoOS, but it means this may silently capture nothing on some systems.'**
  String get captureVisibleTextDescription;

  /// No description provided for @captureClipboard.
  ///
  /// In en, this message translates to:
  /// **'Capture clipboard'**
  String get captureClipboard;

  /// No description provided for @captureClipboardDescription.
  ///
  /// In en, this message translates to:
  /// **'Also records whatever you copy. This is the most sensitive capture source. Common credential patterns are redacted before storage, but filtering is not exhaustive. Off by default; excluded apps are still skipped, but the clipboard can outlive the app you copied it from.'**
  String get captureClipboardDescription;

  /// No description provided for @allowRemoteSummaries.
  ///
  /// In en, this message translates to:
  /// **'Allow remote automatic summaries'**
  String get allowRemoteSummaries;

  /// No description provided for @allowRemoteSummariesDescription.
  ///
  /// In en, this message translates to:
  /// **'Sends captured activity to the configured remote LLM every 20 minutes. Off by default. Loopback Ollama remains local and does not require this permission.'**
  String get allowRemoteSummariesDescription;

  /// No description provided for @redactCapturedPii.
  ///
  /// In en, this message translates to:
  /// **'Redact personal data'**
  String get redactCapturedPii;

  /// No description provided for @redactCapturedPiiDescription.
  ///
  /// In en, this message translates to:
  /// **'Best-effort redaction of email addresses, Brazilian phone and CPF numbers, and payment-card patterns before capture is stored. Off by default.'**
  String get redactCapturedPiiDescription;

  /// No description provided for @keepHistoryFor.
  ///
  /// In en, this message translates to:
  /// **'Keep history for'**
  String get keepHistoryFor;

  /// No description provided for @keepHistoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Older activity is purged automatically.'**
  String get keepHistoryDescription;

  /// No description provided for @retentionForever.
  ///
  /// In en, this message translates to:
  /// **'Forever'**
  String get retentionForever;

  /// No description provided for @retentionDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day} other{{days} days}}'**
  String retentionDays(int days);

  /// No description provided for @excludedApps.
  ///
  /// In en, this message translates to:
  /// **'Excluded apps'**
  String get excludedApps;

  /// No description provided for @excludedAppsDescription.
  ///
  /// In en, this message translates to:
  /// **'Never captured, e.g. a password manager or banking app.'**
  String get excludedAppsDescription;

  /// No description provided for @excludedAppHint.
  ///
  /// In en, this message translates to:
  /// **'process name, e.g. keepass.exe'**
  String get excludedAppHint;

  /// No description provided for @clearAllActivity.
  ///
  /// In en, this message translates to:
  /// **'Clear all captured activity'**
  String get clearAllActivity;

  /// No description provided for @clearAllActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear all captured activity?'**
  String get clearAllActivityTitle;

  /// No description provided for @clearAllActivityBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes activities, episodes and automatic summaries. Manual and durable memories are preserved.'**
  String get clearAllActivityBody;

  /// No description provided for @clearedEntries.
  ///
  /// In en, this message translates to:
  /// **'Cleared {entries} entries and {recaps} recaps.'**
  String clearedEntries(int entries, int recaps);

  /// No description provided for @chatHistory.
  ///
  /// In en, this message translates to:
  /// **'Chat history'**
  String get chatHistory;

  /// No description provided for @newChat.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get newChat;

  /// No description provided for @indexSnippets.
  ///
  /// In en, this message translates to:
  /// **'Index snippets for semantic search'**
  String get indexSnippets;

  /// No description provided for @captureSettings.
  ///
  /// In en, this message translates to:
  /// **'Activity capture settings'**
  String get captureSettings;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @exportSnippets.
  ///
  /// In en, this message translates to:
  /// **'Export snippets…'**
  String get exportSnippets;

  /// No description provided for @importSnippets.
  ///
  /// In en, this message translates to:
  /// **'Import snippets…'**
  String get importSnippets;

  /// No description provided for @snippetsExported.
  ///
  /// In en, this message translates to:
  /// **'Snippets exported.'**
  String get snippetsExported;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String exportFailed(String error);

  /// No description provided for @importSucceeded.
  ///
  /// In en, this message translates to:
  /// **'Imported {imported}, skipped {skipped}.'**
  String importSucceeded(int imported, int skipped);

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String importFailed(String error);

  /// No description provided for @indexedSnippets.
  ///
  /// In en, this message translates to:
  /// **'Indexed {count} snippet(s).'**
  String indexedSnippets(int count);

  /// No description provided for @indexingFailed.
  ///
  /// In en, this message translates to:
  /// **'Indexing failed: {error}'**
  String indexingFailed(String error);

  /// No description provided for @failedSnippetCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 snippet failed} other{{count} snippets failed}}'**
  String failedSnippetCount(int count);

  /// No description provided for @failedItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item failed} other{{count} items failed}}'**
  String failedItemCount(int count);

  /// No description provided for @semanticSearchUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Semantic search unavailable — using keyword search. Check that Ollama is running.'**
  String get semanticSearchUnavailable;

  /// No description provided for @noSavedConversations.
  ///
  /// In en, this message translates to:
  /// **'No saved conversations yet.'**
  String get noSavedConversations;

  /// No description provided for @untitledChat.
  ///
  /// In en, this message translates to:
  /// **'Untitled chat'**
  String get untitledChat;

  /// No description provided for @messageCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 message} other{{count} messages}}'**
  String messageCount(int count);

  /// No description provided for @askAboutSnippets.
  ///
  /// In en, this message translates to:
  /// **'Ask about your snippets or activity'**
  String get askAboutSnippets;

  /// No description provided for @databaseErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not open your database'**
  String get databaseErrorTitle;

  /// No description provided for @databaseErrorBody.
  ///
  /// In en, this message translates to:
  /// **'KangoOS encrypts its database with a key kept in the OS credential store. If that key was removed, or the database was copied from another machine, it can no longer be read.'**
  String get databaseErrorBody;

  /// No description provided for @databaseErrorPath.
  ///
  /// In en, this message translates to:
  /// **'Database: {path}'**
  String databaseErrorPath(String path);

  /// No description provided for @timeNow.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get timeNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m ago'**
  String timeMinutesAgo(int minutes);

  /// No description provided for @timeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{hours}h ago'**
  String timeHoursAgo(int hours);

  /// No description provided for @timeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days}d ago'**
  String timeDaysAgo(int days);

  /// No description provided for @dayToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dayToday;

  /// No description provided for @dayYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dayYesterday;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'How can I help today?'**
  String get greeting;

  /// No description provided for @greetingNamed.
  ///
  /// In en, this message translates to:
  /// **'How can I help today, {name}?'**
  String greetingNamed(String name);

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask, recover context, and connect what you did without taking data off this device.'**
  String get homeSubtitle;

  /// No description provided for @sectionSingleClickSummaries.
  ///
  /// In en, this message translates to:
  /// **'MEMORY ACTIONS'**
  String get sectionSingleClickSummaries;

  /// No description provided for @sectionFreeformChat.
  ///
  /// In en, this message translates to:
  /// **'QUICK QUESTIONS'**
  String get sectionFreeformChat;

  /// No description provided for @todayActivity.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S ACTIVITY'**
  String get todayActivity;

  /// No description provided for @activityEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Your activity timeline appears here while you work.'**
  String get activityEmptyHint;

  /// No description provided for @deepStudyLabel.
  ///
  /// In en, this message translates to:
  /// **'Deep investigation'**
  String get deepStudyLabel;

  /// No description provided for @shuffleSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Shuffle suggestions'**
  String get shuffleSuggestions;

  /// No description provided for @actionDayRecapTitle.
  ///
  /// In en, this message translates to:
  /// **'Day recap'**
  String get actionDayRecapTitle;

  /// No description provided for @actionDayRecapDescription.
  ///
  /// In en, this message translates to:
  /// **'Summary of today\'s captured activity'**
  String get actionDayRecapDescription;

  /// No description provided for @actionDayRecapPrompt.
  ///
  /// In en, this message translates to:
  /// **'Summarize what I worked on today based on my captured activity.'**
  String get actionDayRecapPrompt;

  /// No description provided for @actionStandupTitle.
  ///
  /// In en, this message translates to:
  /// **'Standup update'**
  String get actionStandupTitle;

  /// No description provided for @actionStandupDescription.
  ///
  /// In en, this message translates to:
  /// **'What you did, what\'s next, any blockers'**
  String get actionStandupDescription;

  /// No description provided for @actionStandupPrompt.
  ///
  /// In en, this message translates to:
  /// **'Give me a standup update: what I worked on, what\'s next, and any blockers, based on my captured activity and snippets.'**
  String get actionStandupPrompt;

  /// No description provided for @actionRecentSnippetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent snippets'**
  String get actionRecentSnippetsTitle;

  /// No description provided for @actionRecentSnippetsDescription.
  ///
  /// In en, this message translates to:
  /// **'Overview of what you last saved'**
  String get actionRecentSnippetsDescription;

  /// No description provided for @actionRecentSnippetsPrompt.
  ///
  /// In en, this message translates to:
  /// **'Summarize my most recently saved snippets.'**
  String get actionRecentSnippetsPrompt;

  /// No description provided for @actionMissingTagsTitle.
  ///
  /// In en, this message translates to:
  /// **'Missing tags'**
  String get actionMissingTagsTitle;

  /// No description provided for @actionMissingTagsDescription.
  ///
  /// In en, this message translates to:
  /// **'Find snippets that need tagging'**
  String get actionMissingTagsDescription;

  /// No description provided for @actionMissingTagsPrompt.
  ///
  /// In en, this message translates to:
  /// **'Which of my snippets are missing a language or tags? Suggest some.'**
  String get actionMissingTagsPrompt;

  /// No description provided for @actionTopOfMindTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s top of mind'**
  String get actionTopOfMindTitle;

  /// No description provided for @actionTopOfMindDescription.
  ///
  /// In en, this message translates to:
  /// **'Recurring themes across your snippets'**
  String get actionTopOfMindDescription;

  /// No description provided for @actionTopOfMindPrompt.
  ///
  /// In en, this message translates to:
  /// **'Look at my snippets and tell me what themes or topics come up most.'**
  String get actionTopOfMindPrompt;

  /// No description provided for @actionTimeBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Time breakdown'**
  String get actionTimeBreakdownTitle;

  /// No description provided for @actionTimeBreakdownDescription.
  ///
  /// In en, this message translates to:
  /// **'Where your time went today, by app'**
  String get actionTimeBreakdownDescription;

  /// No description provided for @actionTimeBreakdownPrompt.
  ///
  /// In en, this message translates to:
  /// **'Break down how I spent my time today by app or activity, based on my captured activity.'**
  String get actionTimeBreakdownPrompt;

  /// No description provided for @freeform1.
  ///
  /// In en, this message translates to:
  /// **'Summarize my snippets from this week'**
  String get freeform1;

  /// No description provided for @freeform2.
  ///
  /// In en, this message translates to:
  /// **'What languages do I use most often?'**
  String get freeform2;

  /// No description provided for @freeform3.
  ///
  /// In en, this message translates to:
  /// **'Which snippets have I not touched in a while?'**
  String get freeform3;

  /// No description provided for @freeform4.
  ///
  /// In en, this message translates to:
  /// **'Draft a commit message for my latest change'**
  String get freeform4;

  /// No description provided for @freeform5.
  ///
  /// In en, this message translates to:
  /// **'What should I clean up or refactor next?'**
  String get freeform5;

  /// No description provided for @explainSnippet.
  ///
  /// In en, this message translates to:
  /// **'Explain \"{title}\"'**
  String explainSnippet(String title);

  /// No description provided for @captureScreenText.
  ///
  /// In en, this message translates to:
  /// **'Capture screen text (OCR)'**
  String get captureScreenText;

  /// No description provided for @captureScreenTextDescription.
  ///
  /// In en, this message translates to:
  /// **'Runs OCR only on the active window when it changes. The result is discarded if focus changes, Windows is locked, or the source is blocked. Off by default.'**
  String get captureScreenTextDescription;

  /// No description provided for @captureAudio.
  ///
  /// In en, this message translates to:
  /// **'Transcribe microphone audio (Whisper)'**
  String get captureAudio;

  /// No description provided for @captureAudioDescription.
  ///
  /// In en, this message translates to:
  /// **'While enabled, records {seconds}-second microphone chunks and applies voice activity detection before transcribing locally with Whisper. Chunks without speech are ignored and every audio file is deleted immediately after processing. Check that recording is legal and acceptable where you are before enabling.'**
  String captureAudioDescription(int seconds);

  /// No description provided for @whisperModelMissing.
  ///
  /// In en, this message translates to:
  /// **'Speech model not downloaded yet (~140 MB).'**
  String get whisperModelMissing;

  /// No description provided for @whisperModelReady.
  ///
  /// In en, this message translates to:
  /// **'Speech model ready.'**
  String get whisperModelReady;

  /// No description provided for @downloadWhisperModel.
  ///
  /// In en, this message translates to:
  /// **'Download speech model'**
  String get downloadWhisperModel;

  /// No description provided for @downloadingWhisperModel.
  ///
  /// In en, this message translates to:
  /// **'Downloading… {percent}%'**
  String downloadingWhisperModel(int percent);

  /// No description provided for @deepStudyEnabled.
  ///
  /// In en, this message translates to:
  /// **'DeepStudy enabled: investigate across memories with evidence trails'**
  String get deepStudyEnabled;

  /// No description provided for @deepStudyDisabled.
  ///
  /// In en, this message translates to:
  /// **'Enable DeepStudy for a deeper evidence-based investigation'**
  String get deepStudyDisabled;

  /// No description provided for @whisperModelDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Model download failed: {error}'**
  String whisperModelDownloadFailed(String error);

  /// No description provided for @pauseCaptureTemporarily.
  ///
  /// In en, this message translates to:
  /// **'Pause temporarily'**
  String get pauseCaptureTemporarily;

  /// No description provided for @pauseFor15Minutes.
  ///
  /// In en, this message translates to:
  /// **'15 minutes'**
  String get pauseFor15Minutes;

  /// No description provided for @pauseForOneHour.
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get pauseForOneHour;

  /// No description provided for @pauseForEightHours.
  ///
  /// In en, this message translates to:
  /// **'8 hours'**
  String get pauseForEightHours;

  /// No description provided for @resumeCaptureNow.
  ///
  /// In en, this message translates to:
  /// **'Resume now'**
  String get resumeCaptureNow;

  /// No description provided for @capturePausedUntil.
  ///
  /// In en, this message translates to:
  /// **'Capture will resume automatically at {time}.'**
  String capturePausedUntil(String time);

  /// No description provided for @knownCaptureSources.
  ///
  /// In en, this message translates to:
  /// **'Known sources'**
  String get knownCaptureSources;

  /// No description provided for @knownCaptureSourcesDescription.
  ///
  /// In en, this message translates to:
  /// **'New applications stay disabled until you allow each source individually.'**
  String get knownCaptureSourcesDescription;

  /// No description provided for @noKnownCaptureSources.
  ///
  /// In en, this message translates to:
  /// **'No applications detected yet.'**
  String get noKnownCaptureSources;

  /// No description provided for @blockCaptureSource.
  ///
  /// In en, this message translates to:
  /// **'Block this source'**
  String get blockCaptureSource;

  /// No description provided for @unblockCaptureSource.
  ///
  /// In en, this message translates to:
  /// **'Unblock this source'**
  String get unblockCaptureSource;

  /// No description provided for @captureSourceNeverCaptured.
  ///
  /// In en, this message translates to:
  /// **'Never captured'**
  String get captureSourceNeverCaptured;

  /// No description provided for @captureSourceLastCaptured.
  ///
  /// In en, this message translates to:
  /// **'Last captured on {date} at {time}'**
  String captureSourceLastCaptured(String date, String time);

  /// No description provided for @captureSourceNoModalities.
  ///
  /// In en, this message translates to:
  /// **'no modalities observed'**
  String get captureSourceNoModalities;

  /// No description provided for @captureModalityMetadata.
  ///
  /// In en, this message translates to:
  /// **'metadata'**
  String get captureModalityMetadata;

  /// No description provided for @captureModalityClipboard.
  ///
  /// In en, this message translates to:
  /// **'clipboard'**
  String get captureModalityClipboard;

  /// No description provided for @captureModalityBrowser.
  ///
  /// In en, this message translates to:
  /// **'browser'**
  String get captureModalityBrowser;

  /// No description provided for @captureModalityVisibleText.
  ///
  /// In en, this message translates to:
  /// **'visible text'**
  String get captureModalityVisibleText;

  /// No description provided for @captureModalityScreenText.
  ///
  /// In en, this message translates to:
  /// **'OCR'**
  String get captureModalityScreenText;

  /// No description provided for @captureModalityAudio.
  ///
  /// In en, this message translates to:
  /// **'audio'**
  String get captureModalityAudio;

  /// No description provided for @microphoneCaptureActive.
  ///
  /// In en, this message translates to:
  /// **'Microphone capture active'**
  String get microphoneCaptureActive;

  /// No description provided for @ocrCaptureActive.
  ///
  /// In en, this message translates to:
  /// **'Active-window OCR running'**
  String get ocrCaptureActive;

  /// No description provided for @captureSuspendedLocked.
  ///
  /// In en, this message translates to:
  /// **'Capture suspended: Windows locked'**
  String get captureSuspendedLocked;

  /// No description provided for @captureIdleMode.
  ///
  /// In en, this message translates to:
  /// **'Capture in idle mode'**
  String get captureIdleMode;

  /// No description provided for @privacyLifecycleTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy and lifecycle'**
  String get privacyLifecycleTitle;

  /// No description provided for @privacyLifecycleDescription.
  ///
  /// In en, this message translates to:
  /// **'Review the impact before deleting data or create a complete encrypted LTM copy.'**
  String get privacyLifecycleDescription;

  /// No description provided for @manageMemoryDeletion.
  ///
  /// In en, this message translates to:
  /// **'Delete data by filter'**
  String get manageMemoryDeletion;

  /// No description provided for @createLtmBackup.
  ///
  /// In en, this message translates to:
  /// **'Create password backup'**
  String get createLtmBackup;

  /// No description provided for @restoreLtmBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get restoreLtmBackup;

  /// No description provided for @ltmBackupCreated.
  ///
  /// In en, this message translates to:
  /// **'Password-protected backup saved to {path}'**
  String ltmBackupCreated(String path);

  /// No description provided for @ltmBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the backup: {error}'**
  String ltmBackupFailed(String error);

  /// No description provided for @ltmRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore the entire LTM?'**
  String get ltmRestoreTitle;

  /// No description provided for @ltmRestoreBody.
  ///
  /// In en, this message translates to:
  /// **'The current database will be replaced by the encrypted backup. KangoOS will restart to finish safely.'**
  String get ltmRestoreBody;

  /// No description provided for @ltmRestoreConfirm.
  ///
  /// In en, this message translates to:
  /// **'Restore and restart'**
  String get ltmRestoreConfirm;

  /// No description provided for @ltmRestoreStaged.
  ///
  /// In en, this message translates to:
  /// **'Backup validated. Restart KangoOS to complete the restore.'**
  String get ltmRestoreStaged;

  /// No description provided for @ltmRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not restore the backup: {error}'**
  String ltmRestoreFailed(String error);

  /// No description provided for @ltmPassphraseTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get ltmPassphraseTitle;

  /// No description provided for @ltmPassphraseCreateBody.
  ///
  /// In en, this message translates to:
  /// **'The backup is encrypted with this password, not with this computer\'s key, so it opens on any KangoOS installation. Keep the password in your password manager: without it the backup cannot be opened.'**
  String get ltmPassphraseCreateBody;

  /// No description provided for @ltmPassphraseRestoreBody.
  ///
  /// In en, this message translates to:
  /// **'This backup was created with a password. Enter the password used when it was created.'**
  String get ltmPassphraseRestoreBody;

  /// No description provided for @ltmPassphraseField.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get ltmPassphraseField;

  /// No description provided for @ltmPassphraseConfirmField.
  ///
  /// In en, this message translates to:
  /// **'Repeat the password'**
  String get ltmPassphraseConfirmField;

  /// No description provided for @ltmPassphraseContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get ltmPassphraseContinue;

  /// No description provided for @ltmPassphraseTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least {count} characters.'**
  String ltmPassphraseTooShort(int count);

  /// No description provided for @ltmPassphraseMismatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get ltmPassphraseMismatch;

  /// No description provided for @ltmPassphraseWrong.
  ///
  /// In en, this message translates to:
  /// **'The password does not open this backup.'**
  String get ltmPassphraseWrong;

  /// No description provided for @memoryDeletionTitle.
  ///
  /// In en, this message translates to:
  /// **'Granular LTM deletion'**
  String get memoryDeletionTitle;

  /// No description provided for @memoryDeletionDescription.
  ///
  /// In en, this message translates to:
  /// **'Combine dates, applications, modalities and types. The preview includes every contaminated derivative.'**
  String get memoryDeletionDescription;

  /// No description provided for @memoryDeletionAllHistory.
  ///
  /// In en, this message translates to:
  /// **'All history'**
  String get memoryDeletionAllHistory;

  /// No description provided for @memoryDeletionDateRange.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get memoryDeletionDateRange;

  /// No description provided for @memoryDeletionApplications.
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get memoryDeletionApplications;

  /// No description provided for @memoryDeletionModalities.
  ///
  /// In en, this message translates to:
  /// **'Modalities'**
  String get memoryDeletionModalities;

  /// No description provided for @memoryDeletionTypes.
  ///
  /// In en, this message translates to:
  /// **'Memory types'**
  String get memoryDeletionTypes;

  /// No description provided for @memoryDeletionEmptyMeansAll.
  ///
  /// In en, this message translates to:
  /// **'No selection means all.'**
  String get memoryDeletionEmptyMeansAll;

  /// No description provided for @memoryDeletionNoApplications.
  ///
  /// In en, this message translates to:
  /// **'No captured applications in this period.'**
  String get memoryDeletionNoApplications;

  /// No description provided for @memoryDeletionProtectedHint.
  ///
  /// In en, this message translates to:
  /// **'Manual and durable memories stay protected until explicitly selected.'**
  String get memoryDeletionProtectedHint;

  /// No description provided for @memoryModalityVision.
  ///
  /// In en, this message translates to:
  /// **'Vision (text and OCR)'**
  String get memoryModalityVision;

  /// No description provided for @memoryTypeActivity.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get memoryTypeActivity;

  /// No description provided for @memoryTypeEpisode.
  ///
  /// In en, this message translates to:
  /// **'Episodes'**
  String get memoryTypeEpisode;

  /// No description provided for @memoryTypeAutomaticSummary.
  ///
  /// In en, this message translates to:
  /// **'Automatic summaries'**
  String get memoryTypeAutomaticSummary;

  /// No description provided for @memoryTypeManualSummary.
  ///
  /// In en, this message translates to:
  /// **'Manual summaries'**
  String get memoryTypeManualSummary;

  /// No description provided for @memoryTypeDurable.
  ///
  /// In en, this message translates to:
  /// **'Durable memories'**
  String get memoryTypeDurable;

  /// No description provided for @memoryDeletionPreview.
  ///
  /// In en, this message translates to:
  /// **'Calculate impact'**
  String get memoryDeletionPreview;

  /// No description provided for @memoryDeletionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get memoryDeletionDelete;

  /// No description provided for @memoryDeletionConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm permanent deletion?'**
  String get memoryDeletionConfirmTitle;

  /// No description provided for @memoryDeletionPreviewCounts.
  ///
  /// In en, this message translates to:
  /// **'{activities} activities • {episodes} episodes • {summaries} summaries • {embeddings} embeddings'**
  String memoryDeletionPreviewCounts(
    int activities,
    int episodes,
    int summaries,
    int embeddings,
  );

  /// No description provided for @memoryDeletionCompleted.
  ///
  /// In en, this message translates to:
  /// **'Deletion completed: {count} records affected.'**
  String memoryDeletionCompleted(int count);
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
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
