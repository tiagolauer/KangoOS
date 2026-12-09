// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'KangoOS';

  @override
  String get workspaceSubtitle => 'Local work memory';

  @override
  String get memoryReady => 'MEMORY READY';

  @override
  String get memorySources => 'SNIPPETS + ACTIVITY + LTM';

  @override
  String get quickActions => 'SHORTCUTS';

  @override
  String get nowLabel => 'NOW';

  @override
  String get personalArchive => 'PERSONAL ARCHIVE';

  @override
  String get localMemory => 'Local memory';

  @override
  String get captureActiveStatus => 'Capture active';

  @override
  String get capturePausedStatus => 'Capture paused';

  @override
  String get ptBrStatus => 'Replies in PT-BR';

  @override
  String get commonSave => 'Save';

  @override
  String chatRequestFailed(String error) {
    return 'Request failed: $error';
  }

  @override
  String get commonUndo => 'Undo';

  @override
  String get activityDeleted => 'Activity entry deleted.';

  @override
  String get deleteSnippetTitle => 'Delete this snippet?';

  @override
  String deleteSnippetBody(String title) {
    return '\"$title\" will be gone for good unless you have an export.';
  }

  @override
  String get deleteConversationTitle => 'Delete this conversation?';

  @override
  String deleteConversationBody(String preview) {
    return '\"$preview\" and every message in it will be deleted.';
  }

  @override
  String get discardChangesTitle => 'Discard your changes?';

  @override
  String get discardChangesBody =>
      'This snippet has edits you have not saved yet.';

  @override
  String get discardChangesConfirm => 'Discard';

  @override
  String get snippetTitleRequired => 'A title is required.';

  @override
  String get snippetContentRequired => 'Some code is required.';

  @override
  String get startupErrorTitle => 'KangoOS could not start';

  @override
  String get startupErrorBody =>
      'Something failed before the window could open: the OS credential store, the encrypted database, or the tray icon. The details below say which.';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonBack => 'Back';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonEnable => 'Enable';

  @override
  String get commonNotNow => 'Not now';

  @override
  String get settingsSaved => 'Settings saved';

  @override
  String get tabSnippets => 'Snippets';

  @override
  String get tabActivity => 'Activity';

  @override
  String get tabTimeline => 'Timeline';

  @override
  String get newSnippet => 'New snippet';

  @override
  String get editSnippet => 'Edit snippet';

  @override
  String get generateDayRecap => 'Generate day recap';

  @override
  String get filterSnippets => 'Filter snippets';

  @override
  String get filterSnippetsSemantic => 'Filter snippets (semantic)';

  @override
  String get switchToKeywordSearch => 'Switch to keyword search';

  @override
  String get switchToSemanticSearch => 'Switch to semantic search';

  @override
  String get noSnippetsYet => 'No snippets yet. Tap + to add one.';

  @override
  String get noActivityYet => 'No activity captured yet.';

  @override
  String get noSummariesYet =>
      'No summaries yet. Automatic recaps show up here every 20 minutes of captured activity, or tap the sparkle to generate one now.';

  @override
  String get summaryAutoRecap => 'Auto recap';

  @override
  String get summaryDayRecap => 'Day recap';

  @override
  String get summaryMemory => 'Memory';

  @override
  String get dayRecapGenerated => 'Day recap generated.';

  @override
  String get dayRecapNoActivity => 'No activity captured today yet.';

  @override
  String get dayRecapLlmFailed => 'Day recap failed: could not reach the LLM.';

  @override
  String get dayRecapCancelled => 'Day recap stopped.';

  @override
  String llmTimedOut(int seconds) {
    return 'the model did not respond in $seconds seconds';
  }

  @override
  String get stopGenerating => 'Stop generating';

  @override
  String get thinking => 'Thinking…';

  @override
  String get copyToClipboard => 'Copy to clipboard';

  @override
  String get copiedToClipboard => 'Copied to clipboard.';

  @override
  String semanticSearchFailed(String error) {
    return 'Semantic search failed: $error';
  }

  @override
  String get snippetTitle => 'Title';

  @override
  String get snippetLanguage => 'Language (optional)';

  @override
  String get snippetTags => 'Tags (comma-separated)';

  @override
  String get snippetCode => 'Code';

  @override
  String get suggestTagsViaLlm => 'Suggest tags via LLM';

  @override
  String get noTagsSuggested => 'No tags suggested.';

  @override
  String tagSuggestionFailed(String error) {
    return 'Tag suggestion failed: $error';
  }

  @override
  String get setModelFirst => 'Set a model in LLM settings first.';

  @override
  String get setApiKeyFirst => 'Set an API key in LLM settings first.';

  @override
  String get llmSettings => 'LLM settings';

  @override
  String get llmProvider => 'Provider';

  @override
  String get llmModel => 'Model';

  @override
  String get llmApiKey => 'API key';

  @override
  String get llmBaseUrl => 'Base URL (optional)';

  @override
  String get embeddingModel => 'Embedding model';

  @override
  String get embeddingModelHint =>
      'Used for semantic search. Runs on the Ollama server above; the model must be pulled there.';

  @override
  String get llmReasoningMode => 'Reasoning mode';

  @override
  String get llmReasoningHint =>
      'Only takes effect on reasoning-capable models.';

  @override
  String get providerOllama => 'Ollama (local)';

  @override
  String get providerAnthropic => 'Anthropic';

  @override
  String get providerOpenAi => 'OpenAI';

  @override
  String get providerGemini => 'Gemini';

  @override
  String get reasoningFast => 'Fast';

  @override
  String get reasoningBalanced => 'Balanced';

  @override
  String get reasoningExtraThinking => 'Extra thinking';

  @override
  String get serverSync => 'Server sync';

  @override
  String get serverSyncDescription =>
      'Sync snippets with a self-hosted KangoOS server. Snippets only: captured activity and chat history stay on this device.';

  @override
  String get serverUrl => 'Server URL';

  @override
  String get serverApiToken => 'API token';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncInvalidUrl =>
      'That is not a valid server URL. Use something like https://kango.example.com.';

  @override
  String get syncUnsupportedScheme =>
      'Only http and https server URLs are supported.';

  @override
  String get syncInsecureTitle => 'Send the token over plain HTTP?';

  @override
  String syncInsecureBody(String host) {
    return '$host is not on this machine, and http sends your API token and every snippet in cleartext. Anyone on the network path can read them. Use https, or a tunnel such as Tailscale or WireGuard.';
  }

  @override
  String get syncInsecureContinue => 'Sync anyway';

  @override
  String get syncSetUrlAndTokenFirst => 'Set a server URL and API token first.';

  @override
  String syncSucceeded(int pushed, int pulled, int updated, int deleted) {
    return 'Synced: $pushed pushed, $pulled pulled, $updated updated, $deleted deleted.';
  }

  @override
  String syncFailed(String error) {
    return 'Sync failed: $error';
  }

  @override
  String get activityCapture => 'Activity capture';

  @override
  String get captureConsentBody =>
      'KangoOS can record the app and window title you have focused, to build a timeline of your work.';

  @override
  String get captureConsentPrivacy =>
      'Captured data stays on this device by default. Sending activity to a remote model for automatic summaries requires a separate opt-in in capture settings.';

  @override
  String get launchAtStartup => 'Launch KangoOS at startup';

  @override
  String get launchAtStartupDescription =>
      'Starts KangoOS minimized to the tray when you sign in, so capture runs without opening the window.';

  @override
  String get captureActiveWindow => 'Capture active window';

  @override
  String get captureActiveWindowDescription =>
      'Records the app and window title every few seconds while KangoOS is open.';

  @override
  String get captureBrowserUrls => 'Capture browser URLs';

  @override
  String get captureBrowserUrlsDescription =>
      'Also records the active tab\'s URL for Chrome/Edge/Brave/Safari. This is content, not just metadata: off by default. On Windows/Linux this reads the address bar via accessibility APIs (best-effort, may not always work); on macOS it requires granting Accessibility permission to KangoOS.';

  @override
  String get captureVisibleText => 'Capture visible text (experimental)';

  @override
  String get captureVisibleTextDescription =>
      'Also records the text you were focused on (e.g. what a text field contains), via Windows UI Automation. Runs in a separate helper process so a crash there never affects KangoOS, but it means this may silently capture nothing on some systems.';

  @override
  String get captureClipboard => 'Capture clipboard';

  @override
  String get captureClipboardDescription =>
      'Also records whatever you copy. This is the most sensitive capture source. Common credential patterns are redacted before storage, but filtering is not exhaustive. Off by default; excluded apps are still skipped, but the clipboard can outlive the app you copied it from.';

  @override
  String get allowRemoteSummaries => 'Allow remote automatic summaries';

  @override
  String get allowRemoteSummariesDescription =>
      'Sends captured activity to the configured remote LLM every 20 minutes. Off by default. Loopback Ollama remains local and does not require this permission.';

  @override
  String get redactCapturedPii => 'Redact personal data';

  @override
  String get redactCapturedPiiDescription =>
      'Best-effort redaction of email addresses, Brazilian phone and CPF numbers, and payment-card patterns before capture is stored. Off by default.';

  @override
  String get keepHistoryFor => 'Keep history for';

  @override
  String get keepHistoryDescription =>
      'Older activity is purged automatically.';

  @override
  String get retentionForever => 'Forever';

  @override
  String retentionDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get excludedApps => 'Excluded apps';

  @override
  String get excludedAppsDescription =>
      'Never captured, e.g. a password manager or banking app.';

  @override
  String get excludedAppHint => 'process name, e.g. keepass.exe';

  @override
  String get clearAllActivity => 'Clear all captured activity';

  @override
  String get clearAllActivityTitle => 'Clear all captured activity?';

  @override
  String get clearAllActivityBody =>
      'This permanently deletes activities, episodes and automatic summaries. Manual and durable memories are preserved.';

  @override
  String clearedEntries(int entries, int recaps) {
    return 'Cleared $entries entries and $recaps recaps.';
  }

  @override
  String get chatHistory => 'Chat history';

  @override
  String get newChat => 'New chat';

  @override
  String get indexSnippets => 'Index snippets for semantic search';

  @override
  String get captureSettings => 'Activity capture settings';

  @override
  String get more => 'More';

  @override
  String get exportSnippets => 'Export snippets…';

  @override
  String get importSnippets => 'Import snippets…';

  @override
  String get snippetsExported => 'Snippets exported.';

  @override
  String exportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String importSucceeded(int imported, int skipped) {
    return 'Imported $imported, skipped $skipped.';
  }

  @override
  String importFailed(String error) {
    return 'Import failed: $error';
  }

  @override
  String indexedSnippets(int count) {
    return 'Indexed $count snippet(s).';
  }

  @override
  String indexingFailed(String error) {
    return 'Indexing failed: $error';
  }

  @override
  String failedSnippetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count snippets failed',
      one: '1 snippet failed',
    );
    return '$_temp0';
  }

  @override
  String failedItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items failed',
      one: '1 item failed',
    );
    return '$_temp0';
  }

  @override
  String get semanticSearchUnavailable =>
      'Semantic search unavailable — using keyword search. Check that Ollama is running.';

  @override
  String get noSavedConversations => 'No saved conversations yet.';

  @override
  String get untitledChat => 'Untitled chat';

  @override
  String messageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages',
      one: '1 message',
    );
    return '$_temp0';
  }

  @override
  String get askAboutSnippets => 'Ask about your snippets or activity';

  @override
  String get databaseErrorTitle => 'Could not open your database';

  @override
  String get databaseErrorBody =>
      'KangoOS encrypts its database with a key kept in the OS credential store. If that key was removed, or the database was copied from another machine, it can no longer be read.';

  @override
  String databaseErrorPath(String path) {
    return 'Database: $path';
  }

  @override
  String get timeNow => 'now';

  @override
  String timeMinutesAgo(int minutes) {
    return '${minutes}m ago';
  }

  @override
  String timeHoursAgo(int hours) {
    return '${hours}h ago';
  }

  @override
  String timeDaysAgo(int days) {
    return '${days}d ago';
  }

  @override
  String get dayToday => 'Today';

  @override
  String get dayYesterday => 'Yesterday';

  @override
  String get greeting => 'How can I help today?';

  @override
  String greetingNamed(String name) {
    return 'How can I help today, $name?';
  }

  @override
  String get homeSubtitle =>
      'Ask, recover context, and connect what you did without taking data off this device.';

  @override
  String get sectionSingleClickSummaries => 'MEMORY ACTIONS';

  @override
  String get sectionFreeformChat => 'QUICK QUESTIONS';

  @override
  String get todayActivity => 'TODAY\'S ACTIVITY';

  @override
  String get activityEmptyHint =>
      'Your activity timeline appears here while you work.';

  @override
  String get deepStudyLabel => 'Deep investigation';

  @override
  String get shuffleSuggestions => 'Shuffle suggestions';

  @override
  String get actionDayRecapTitle => 'Day recap';

  @override
  String get actionDayRecapDescription =>
      'Summary of today\'s captured activity';

  @override
  String get actionDayRecapPrompt =>
      'Summarize what I worked on today based on my captured activity.';

  @override
  String get actionStandupTitle => 'Standup update';

  @override
  String get actionStandupDescription =>
      'What you did, what\'s next, any blockers';

  @override
  String get actionStandupPrompt =>
      'Give me a standup update: what I worked on, what\'s next, and any blockers, based on my captured activity and snippets.';

  @override
  String get actionRecentSnippetsTitle => 'Recent snippets';

  @override
  String get actionRecentSnippetsDescription =>
      'Overview of what you last saved';

  @override
  String get actionRecentSnippetsPrompt =>
      'Summarize my most recently saved snippets.';

  @override
  String get actionMissingTagsTitle => 'Missing tags';

  @override
  String get actionMissingTagsDescription => 'Find snippets that need tagging';

  @override
  String get actionMissingTagsPrompt =>
      'Which of my snippets are missing a language or tags? Suggest some.';

  @override
  String get actionTopOfMindTitle => 'What\'s top of mind';

  @override
  String get actionTopOfMindDescription =>
      'Recurring themes across your snippets';

  @override
  String get actionTopOfMindPrompt =>
      'Look at my snippets and tell me what themes or topics come up most.';

  @override
  String get actionTimeBreakdownTitle => 'Time breakdown';

  @override
  String get actionTimeBreakdownDescription =>
      'Where your time went today, by app';

  @override
  String get actionTimeBreakdownPrompt =>
      'Break down how I spent my time today by app or activity, based on my captured activity.';

  @override
  String get freeform1 => 'Summarize my snippets from this week';

  @override
  String get freeform2 => 'What languages do I use most often?';

  @override
  String get freeform3 => 'Which snippets have I not touched in a while?';

  @override
  String get freeform4 => 'Draft a commit message for my latest change';

  @override
  String get freeform5 => 'What should I clean up or refactor next?';

  @override
  String explainSnippet(String title) {
    return 'Explain \"$title\"';
  }

  @override
  String get captureScreenText => 'Capture screen text (OCR)';

  @override
  String get captureScreenTextDescription =>
      'Runs OCR only on the active window when it changes. The result is discarded if focus changes, Windows is locked, or the source is blocked. Off by default.';

  @override
  String get captureAudio => 'Transcribe microphone audio (Whisper)';

  @override
  String captureAudioDescription(int seconds) {
    return 'While enabled, records $seconds-second microphone chunks and applies voice activity detection before transcribing locally with Whisper. Chunks without speech are ignored and every audio file is deleted immediately after processing. Check that recording is legal and acceptable where you are before enabling.';
  }

  @override
  String get whisperModelMissing =>
      'Speech model not downloaded yet (~140 MB).';

  @override
  String get whisperModelReady => 'Speech model ready.';

  @override
  String get downloadWhisperModel => 'Download speech model';

  @override
  String downloadingWhisperModel(int percent) {
    return 'Downloading… $percent%';
  }

  @override
  String get deepStudyEnabled =>
      'DeepStudy enabled: investigate across memories with evidence trails';

  @override
  String get deepStudyDisabled =>
      'Enable DeepStudy for a deeper evidence-based investigation';

  @override
  String whisperModelDownloadFailed(String error) {
    return 'Model download failed: $error';
  }

  @override
  String get pauseCaptureTemporarily => 'Pause temporarily';

  @override
  String get pauseFor15Minutes => '15 minutes';

  @override
  String get pauseForOneHour => '1 hour';

  @override
  String get pauseForEightHours => '8 hours';

  @override
  String get resumeCaptureNow => 'Resume now';

  @override
  String capturePausedUntil(String time) {
    return 'Capture will resume automatically at $time.';
  }

  @override
  String get knownCaptureSources => 'Known sources';

  @override
  String get knownCaptureSourcesDescription =>
      'New applications stay disabled until you allow each source individually.';

  @override
  String get noKnownCaptureSources => 'No applications detected yet.';

  @override
  String get blockCaptureSource => 'Block this source';

  @override
  String get unblockCaptureSource => 'Unblock this source';

  @override
  String get captureSourceNeverCaptured => 'Never captured';

  @override
  String captureSourceLastCaptured(String date, String time) {
    return 'Last captured on $date at $time';
  }

  @override
  String get captureSourceNoModalities => 'no modalities observed';

  @override
  String get captureModalityMetadata => 'metadata';

  @override
  String get captureModalityClipboard => 'clipboard';

  @override
  String get captureModalityBrowser => 'browser';

  @override
  String get captureModalityVisibleText => 'visible text';

  @override
  String get captureModalityScreenText => 'OCR';

  @override
  String get captureModalityAudio => 'audio';

  @override
  String get microphoneCaptureActive => 'Microphone capture active';

  @override
  String get ocrCaptureActive => 'Active-window OCR running';

  @override
  String get captureSuspendedLocked => 'Capture suspended: Windows locked';

  @override
  String get captureIdleMode => 'Capture in idle mode';

  @override
  String get privacyLifecycleTitle => 'Privacy and lifecycle';

  @override
  String get privacyLifecycleDescription =>
      'Review the impact before deleting data or create a complete encrypted LTM copy.';

  @override
  String get manageMemoryDeletion => 'Delete data by filter';

  @override
  String get createLtmBackup => 'Create password backup';

  @override
  String get restoreLtmBackup => 'Restore backup';

  @override
  String ltmBackupCreated(String path) {
    return 'Password-protected backup saved to $path';
  }

  @override
  String ltmBackupFailed(String error) {
    return 'Could not create the backup: $error';
  }

  @override
  String get ltmRestoreTitle => 'Restore the entire LTM?';

  @override
  String get ltmRestoreBody =>
      'The current database will be replaced by the encrypted backup. KangoOS will restart to finish safely.';

  @override
  String get ltmRestoreConfirm => 'Restore and restart';

  @override
  String get ltmRestoreStaged =>
      'Backup validated. Restart KangoOS to complete the restore.';

  @override
  String ltmRestoreFailed(String error) {
    return 'Could not restore the backup: $error';
  }

  @override
  String get ltmPassphraseTitle => 'Backup password';

  @override
  String get ltmPassphraseCreateBody =>
      'The backup is encrypted with this password, not with this computer\'s key, so it opens on any KangoOS installation. Keep the password in your password manager: without it the backup cannot be opened.';

  @override
  String get ltmPassphraseRestoreBody =>
      'This backup was created with a password. Enter the password used when it was created.';

  @override
  String get ltmPassphraseField => 'Password';

  @override
  String get ltmPassphraseConfirmField => 'Repeat the password';

  @override
  String get ltmPassphraseContinue => 'Continue';

  @override
  String ltmPassphraseTooShort(int count) {
    return 'Use at least $count characters.';
  }

  @override
  String get ltmPassphraseMismatch => 'The passwords do not match.';

  @override
  String get ltmPassphraseWrong => 'The password does not open this backup.';

  @override
  String get memoryDeletionTitle => 'Granular LTM deletion';

  @override
  String get memoryDeletionDescription =>
      'Combine dates, applications, modalities and types. The preview includes every contaminated derivative.';

  @override
  String get memoryDeletionAllHistory => 'All history';

  @override
  String get memoryDeletionDateRange => 'Date range';

  @override
  String get memoryDeletionApplications => 'Applications';

  @override
  String get memoryDeletionModalities => 'Modalities';

  @override
  String get memoryDeletionTypes => 'Memory types';

  @override
  String get memoryDeletionEmptyMeansAll => 'No selection means all.';

  @override
  String get memoryDeletionNoApplications =>
      'No captured applications in this period.';

  @override
  String get memoryDeletionProtectedHint =>
      'Manual and durable memories stay protected until explicitly selected.';

  @override
  String get memoryModalityVision => 'Vision (text and OCR)';

  @override
  String get memoryTypeActivity => 'Activities';

  @override
  String get memoryTypeEpisode => 'Episodes';

  @override
  String get memoryTypeAutomaticSummary => 'Automatic summaries';

  @override
  String get memoryTypeManualSummary => 'Manual summaries';

  @override
  String get memoryTypeDurable => 'Durable memories';

  @override
  String get memoryDeletionPreview => 'Calculate impact';

  @override
  String get memoryDeletionDelete => 'Delete permanently';

  @override
  String get memoryDeletionConfirmTitle => 'Confirm permanent deletion?';

  @override
  String memoryDeletionPreviewCounts(
    int activities,
    int episodes,
    int summaries,
    int embeddings,
  ) {
    return '$activities activities • $episodes episodes • $summaries summaries • $embeddings embeddings';
  }

  @override
  String memoryDeletionCompleted(int count) {
    return 'Deletion completed: $count records affected.';
  }
}
