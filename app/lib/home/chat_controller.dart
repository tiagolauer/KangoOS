import 'dart:collection';

import 'package:flutter/widgets.dart';
import 'package:kangoos_core/kangoos_core.dart';

import '../capture/capture_settings_repository.dart';
import '../connectors/connector_runtime.dart';
import '../settings_repository.dart';
import 'conversation_ui_state_repository.dart';
import 'timeline_service.dart';

typedef LlmProviderBuilder = LlmProvider Function(LlmSettings settings);
typedef ConnectorApprovalRequester =
    Future<bool> Function(ConnectorApproval approval);
typedef AttachmentContextBuilder = Future<String?> Function(List<String> roots);

sealed class ChatError {
  const ChatError();
}

class ChatMissingModel extends ChatError {
  const ChatMissingModel();
}

class ChatMissingApiKey extends ChatError {
  const ChatMissingApiKey();
}

class ChatRequestFailed extends ChatError {
  const ChatRequestFailed(this.cause);

  final Object cause;
}

class ChatController extends ChangeNotifier {
  ChatController({
    required this.snippets,
    required this.memory,
    required this.conversations,
    required this.settingsRepository,
    required this.captureSettingsRepository,
    required this.requestConnectorApproval,
    ConversationUiStateRepository? uiStateRepository,
    LlmProviderBuilder? providerBuilder,
    this.connectorRuntime,
    this.persona,
    this.attachmentContextBuilder = buildAttachmentContext,
    this.onHistoryAdvanced,
  }) : _uiStateRepository =
           uiStateRepository ?? ConversationUiStateRepository(),
       _providerBuilder =
           providerBuilder ?? ((settings) => settings.buildProvider());

  final SnippetService snippets;
  final MemoryService memory;
  final ConversationRepository conversations;
  final SettingsRepository settingsRepository;
  final CaptureSettingsRepository captureSettingsRepository;
  final ConnectorApprovalRequester requestConnectorApproval;
  final ConnectorRuntime? connectorRuntime;
  final PersonaService? persona;
  final AttachmentContextBuilder attachmentContextBuilder;
  final VoidCallback? onHistoryAdvanced;
  final ConversationUiStateRepository _uiStateRepository;
  final LlmProviderBuilder _providerBuilder;

  final input = TextEditingController();
  final _history = <LlmMessage>[];
  var _sending = false;
  var _capturing = true;
  var _semanticDegraded = false;
  var _deepStudy = false;
  var _disposed = false;
  var _memoryFilters = const MemorySearchFilters();
  var _attachmentPaths = const <String>[];
  var _lastEvidence = const <MemoryEvidence>[];
  CancelToken? _replyCancelToken;
  int? _conversationId;
  ChatError? _error;

  List<LlmMessage> get history => UnmodifiableListView(_history);
  bool get started => _history.isNotEmpty;
  bool get sending => _sending;
  bool get capturing => _capturing;
  bool get semanticDegraded => _semanticDegraded;
  bool get deepStudy => _deepStudy;
  MemorySearchFilters get memoryFilters => _memoryFilters;
  List<String> get attachmentPaths => _attachmentPaths;
  List<MemoryEvidence> get lastEvidence => _lastEvidence;
  int? get conversationId => _conversationId;
  ChatError? get error => _error;

  bool get hasMemoryFilters =>
      _memoryFilters.sources.isNotEmpty ||
      _memoryFilters.applications.isNotEmpty ||
      _memoryFilters.modalities.isNotEmpty ||
      _memoryFilters.projects.isNotEmpty ||
      _memoryFilters.start != null ||
      _memoryFilters.end != null;

  Future<void> initialize() =>
      Future.wait([refreshCaptureState(), _openLatestConversation()]);

  Future<void> refreshCaptureState() async {
    final settings = await captureSettingsRepository.load();
    _capturing = !settings.paused;
    _notify();
  }

  void startNewChat() {
    _replyCancelToken?.cancel();
    _conversationId = null;
    _history.clear();
    _error = null;
    _memoryFilters = const MemorySearchFilters();
    _attachmentPaths = const [];
    _lastEvidence = const [];
    _notify();
  }

  Future<void> openConversation(int id) async {
    _replyCancelToken?.cancel();
    await _showConversation(id);
    onHistoryAdvanced?.call();
  }

  Future<void> discardEmptyConversation() async {
    final id = _conversationId;
    if (id == null) return;
    if ((await conversations.messages(id)).isNotEmpty || _disposed) return;
    startNewChat();
  }

  Future<int> ensureConversation() async =>
      _conversationId ??= await conversations.create();

  void setDeepStudy(bool value) {
    _deepStudy = value;
    _notify();
  }

  Future<void> updateMemoryFilters(MemorySearchFilters filters) async {
    _memoryFilters = filters;
    _notify();
    await _saveUiStateIfOpen();
  }

  Future<void> addAttachments(Iterable<String> paths) async {
    _attachmentPaths =
        {
          ..._attachmentPaths,
          ...paths.where((item) => item.trim().isNotEmpty),
        }.take(maxChatAttachmentRoots).toList();
    _notify();
    await _saveUiStateIfOpen();
  }

  Future<void> removeAttachment(String path) async {
    _attachmentPaths = [
      for (final item in _attachmentPaths)
        if (item != path) item,
    ];
    _notify();
    await _saveUiStateIfOpen();
  }

  void stopReply() => _replyCancelToken?.cancel();

  Future<void> retryLast() async {
    if (_sending) return;
    for (final message in _history.reversed) {
      if (message.role == LlmRole.user) return send(message.content);
    }
  }

  Future<void> send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _sending) return;
    _semanticDegraded = false;
    _notify();

    final settings = await settingsRepository.load();
    if (settings.model.isEmpty) {
      _fail(const ChatMissingModel());
      return;
    }
    if (settings.requiresApiKey && settings.apiKey.isEmpty) {
      _fail(const ChatMissingApiKey());
      return;
    }

    final priorHistory = List<LlmMessage>.of(_history);
    final conversationId = await ensureConversation();
    await _saveUiState(conversationId);
    final userMessageId = await conversations.appendMessage(
      conversationId,
      LlmRole.user,
      trimmed,
    );

    final cancelToken = CancelToken();
    _error = null;
    _history
      ..add(LlmMessage(role: LlmRole.user, content: trimmed))
      ..add(const LlmMessage(role: LlmRole.assistant, content: ''));
    input.clear();
    _sending = true;
    _replyCancelToken = cancelToken;
    _notify();
    onHistoryAdvanced?.call();

    final provider = _providerBuilder(settings);
    final attachmentContext = await attachmentContextBuilder(_attachmentPaths);
    final deepStudyRequested = _deepStudy;

    var reply = '';
    var evidence = <MemoryEvidence>[];
    ConnectorSession? connectorSession;
    try {
      connectorSession = await connectorRuntime?.open();
      final personaProvider = persona?.promptContent;
      final ragChat = RagChat(
        snippets: snippets,
        memory: memory,
        agent: MemoryAgent(
          memory: memory,
          connectors: connectorSession?.registry,
          personaProvider: personaProvider,
        ),
        personaProvider: personaProvider,
        onSemanticSearchError: (_) {
          _semanticDegraded = true;
          _notify();
        },
        onInvestigation: (investigation) {
          evidence = investigation.evidence;
          if (_conversationId != conversationId) return;
          _lastEvidence = evidence;
          _notify();
        },
      );
      reply = await collectLlmReply(
        ragChat.reply(
          provider: provider,
          history: priorHistory,
          userMessage: trimmed,
          deepStudy: deepStudyRequested,
          cancelToken: cancelToken,
          conversationId: conversationId,
          connectorPermissionChecker: connectorSession?.permissionChecker,
          connectorApprovalRequester: requestConnectorApproval,
          memoryFilters: _memoryFilters,
          untrustedAttachmentContext: attachmentContext,
        ),
        cancelToken: cancelToken,
        onPartial: (partial) {
          reply = partial;
          if (_disposed || _conversationId != conversationId) return;
          _history[_history.length - 1] = LlmMessage(
            role: LlmRole.assistant,
            content: partial,
          );
          _notify();
          onHistoryAdvanced?.call();
        },
      );
    } catch (error) {
      if (_conversationId == conversationId) {
        _error = ChatRequestFailed(error);
        _notify();
      }
    } finally {
      connectorSession?.close();
      await _persistReply(
        conversationId,
        userMessageId,
        reply,
        trimmed,
        deepStudyRequested,
      );
      await _saveUiState(conversationId, evidence: evidence);
      _sending = false;
      _replyCancelToken = null;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _replyCancelToken?.cancel();
    input.dispose();
    super.dispose();
  }

  Future<void> _openLatestConversation() async {
    final id = await conversations.latestId();
    if (id == null || _disposed) return;
    await _showConversation(id, clearError: false);
  }

  Future<void> _showConversation(int id, {bool clearError = true}) async {
    final messages = await conversations.messages(id);
    final uiState = await _uiStateRepository.load(id);
    if (_disposed) return;
    _conversationId = id;
    if (clearError) _error = null;
    _history
      ..clear()
      ..addAll(
        messages.map(
          (message) => LlmMessage(
            role: message.role,
            content: displayMessageContent(message.content),
          ),
        ),
      );
    _memoryFilters = uiState.filters;
    _attachmentPaths = uiState.attachmentPaths;
    _lastEvidence = uiState.evidence;
    _notify();
  }

  void _fail(ChatError error) {
    _error = error;
    _notify();
  }

  Future<void> _persistReply(
    int conversationId,
    int userMessageId,
    String reply,
    String userMessage,
    bool deepStudy,
  ) async {
    if (reply.isNotEmpty) {
      await conversations.appendMessage(
        conversationId,
        LlmRole.assistant,
        deepStudy ? '$deepStudyMessageMarker\n$reply' : reply,
      );
      return;
    }
    await conversations.deleteMessage(userMessageId);
    if (_disposed || _conversationId != conversationId) return;
    _history
      ..removeLast()
      ..removeLast();
    input.text = userMessage;
    _notify();
  }

  Future<void> _saveUiStateIfOpen() async {
    if (_conversationId case final conversationId?) {
      await _saveUiState(conversationId);
    }
  }

  Future<void> _saveUiState(
    int conversationId, {
    List<MemoryEvidence>? evidence,
  }) => _uiStateRepository.save(
    conversationId,
    ConversationUiState(
      filters: _memoryFilters,
      attachmentPaths: _attachmentPaths,
      evidence: evidence ?? _lastEvidence,
    ),
  );

  void _notify() {
    if (!_disposed) notifyListeners();
  }
}

String displayMessageContent(String content) =>
    content.startsWith(deepStudyMessageMarker)
        ? content.substring(deepStudyMessageMarker.length).trim()
        : content;
