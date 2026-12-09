import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kangoos_app/capture/capture_settings_repository.dart';
import 'package:kangoos_app/home/chat_controller.dart';
import 'package:kangoos_app/home/conversation_ui_state_repository.dart';
import 'package:kangoos_app/home/timeline_service.dart';
import 'package:kangoos_app/secure_credential_store.dart';
import 'package:kangoos_app/settings_repository.dart';
import 'package:kangoos_core/kangoos_core.dart';
import 'package:kangoos_core/kangoos_core_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_services.dart';

const _pollInterval = Duration(milliseconds: 10);
const _maxPolls = 300;

class _MemorySecureStore implements SecureCredentialStore {
  final _values = <String, String>{};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;

  @override
  Future<void> delete(String key) async => _values.remove(key);
}

class _Reply {
  const _Reply(this.chunks, {this.fails = false});

  final List<String> chunks;
  final bool fails;
}

class _ScriptedProvider extends LlmProvider {
  _ScriptedProvider([this.replies = const []]);

  final List<_Reply> replies;
  var calls = 0;

  @override
  String get id => 'scripted';

  @override
  Stream<String> chat(List<LlmMessage> messages) async* {
    final reply = replies[calls++];
    for (final chunk in reply.chunks) {
      yield chunk;
    }
    if (reply.fails) throw StateError('stream died');
  }
}

class _StallingProvider extends LlmProvider {
  final _chunks = StreamController<String>();

  @override
  String get id => 'stalling';

  @override
  Stream<String> chat(List<LlmMessage> messages) => _chunks.stream;

  void emit(String chunk) => _chunks.add(chunk);
}

Future<void> _until(bool Function() condition) async {
  for (var poll = 0; poll < _maxPolls; poll++) {
    if (condition()) return;
    await Future<void>.delayed(_pollInterval);
  }
  throw TimeoutException('condition never became true');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late KangoosDatabase database;
  late TestServices services;
  late SettingsRepository settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    database = KangoosDatabase.memory();
    services = TestServices(database);
    settings = SettingsRepository(secureStore: _MemorySecureStore());
    await settings.save(
      const LlmSettings(provider: LlmProviderKind.ollama, model: 'llama3'),
    );
  });
  tearDown(() => database.close());

  ChatController controller(
    LlmProvider provider, {
    void Function()? onAdvanced,
  }) {
    final chat = ChatController(
      snippets: services.snippets,
      memory: services.memory,
      conversations: services.conversations,
      settingsRepository: settings,
      captureSettingsRepository: CaptureSettingsRepository(),
      requestConnectorApproval: (_) async => false,
      providerBuilder: (_) => provider,
      attachmentContextBuilder: (_) async => null,
      onHistoryAdvanced: onAdvanced,
    );
    addTearDown(chat.dispose);
    return chat;
  }

  Future<List<String>> stored() async {
    final id = await database.latestConversationId();
    if (id == null) return const [];
    return [
      for (final message in await database.messagesForConversation(id))
        message.content,
    ];
  }

  group('send', () {
    test('asks for a model before creating a conversation', () async {
      await settings.save(
        const LlmSettings(provider: LlmProviderKind.ollama, model: ''),
      );
      final chat = controller(_ScriptedProvider());

      await chat.send('olá');

      expect(chat.error, isA<ChatMissingModel>());
      expect(chat.history, isEmpty);
      expect(await database.latestConversationId(), isNull);
    });

    test('asks for an API key when the provider needs one', () async {
      await settings.save(
        const LlmSettings(provider: LlmProviderKind.anthropic, model: 'gpt'),
      );
      final chat = controller(_ScriptedProvider());

      await chat.send('olá');

      expect(chat.error, isA<ChatMissingApiKey>());
    });

    test(
      'streams the reply, persists both turns and clears the draft',
      () async {
        var advanced = 0;
        final chat = controller(
          _ScriptedProvider(const [
            _Reply(['Tudo ', 'certo']),
          ]),
          onAdvanced: () => advanced++,
        );
        chat.input.text = 'como estou?';

        await chat.send(chat.input.text);

        expect(chat.history.map((message) => message.content), [
          'como estou?',
          'Tudo certo',
        ]);
        expect(chat.sending, isFalse);
        expect(chat.input.text, isEmpty);
        expect(chat.error, isNull);
        expect(await stored(), ['como estou?', 'Tudo certo']);
        expect(advanced, greaterThan(1));
      },
    );

    test(
      'a reply that never starts restores the draft and the database',
      () async {
        final chat = controller(
          _ScriptedProvider(const [_Reply([], fails: true)]),
        );

        await chat.send('alguém aí?');

        expect(chat.history, isEmpty);
        expect(chat.input.text, 'alguém aí?');
        expect(chat.error, isA<ChatRequestFailed>());
        expect(await stored(), isEmpty);
      },
    );

    test(
      'DeepStudy replies are stored with the marker and shown without it',
      () async {
        final chat = controller(
          _ScriptedProvider(const [
            _Reply(['estudado']),
          ]),
        );
        chat.setDeepStudy(true);

        await chat.send('kango');

        expect(await stored(), ['kango', '$deepStudyMessageMarker\nestudado']);
        final reopened = controller(_ScriptedProvider());
        await reopened.initialize();
        expect(reopened.history.last.content, 'estudado');
      },
    );
  });

  group('in-flight replies', () {
    test('stopping keeps the text that already arrived', () async {
      final provider = _StallingProvider();
      final chat = controller(provider);

      final sending = chat.send('conte tudo');
      await _until(() => chat.sending);
      provider.emit('a primeira metade');
      await _until(() => chat.history.last.content == 'a primeira metade');
      chat.stopReply();
      await sending;

      expect(chat.sending, isFalse);
      expect(await stored(), ['conte tudo', 'a primeira metade']);
    });

    test('switching conversations never moves the reply', () async {
      final other = await services.conversations.create();
      await services.conversations.appendMessage(
        other,
        LlmRole.user,
        'Conversa B',
      );
      final provider = _StallingProvider();
      final chat = controller(provider);

      final sending = chat.send('Pergunta A');
      await _until(() => chat.sending);
      final first = chat.conversationId!;
      provider.emit('Resposta parcial A');
      await _until(() => chat.history.last.content == 'Resposta parcial A');
      await chat.openConversation(other);
      await sending;

      expect(chat.conversationId, other);
      expect(chat.history.map((message) => message.content), ['Conversa B']);
      final firstMessages = await services.conversations.messages(first);
      expect(firstMessages.last.content, 'Resposta parcial A');
    });

    test('disposing mid-reply stays silent', () async {
      final provider = _StallingProvider();
      final chat = ChatController(
        snippets: services.snippets,
        memory: services.memory,
        conversations: services.conversations,
        settingsRepository: settings,
        captureSettingsRepository: CaptureSettingsRepository(),
        requestConnectorApproval: (_) async => false,
        providerBuilder: (_) => provider,
        attachmentContextBuilder: (_) async => null,
      );

      final sending = chat.send('pergunta');
      await _until(() => chat.sending);
      provider.emit('parcial');
      chat.dispose();

      await expectLater(sending, completes);
    });

    test('retry sends the last question again', () async {
      final provider = _ScriptedProvider(const [
        _Reply(['meia'], fails: true),
        _Reply(['inteira']),
      ]);
      final chat = controller(provider);

      await chat.send('de novo');
      expect(chat.error, isA<ChatRequestFailed>());
      await chat.retryLast();

      expect(provider.calls, 2);
      expect(chat.error, isNull);
      expect(chat.history.last.content, 'inteira');
    });
  });

  group('conversation state', () {
    test('attachments are deduplicated, capped and restored', () async {
      final chat = controller(_ScriptedProvider());
      await chat.ensureConversation();

      await chat.addAttachments([
        'C:/a',
        'C:/a',
        '  ',
        for (var index = 0; index < maxChatAttachmentRoots; index++)
          'C:/extra-$index',
      ]);
      await chat.removeAttachment('C:/a');

      expect(chat.attachmentPaths, hasLength(maxChatAttachmentRoots - 1));
      expect(chat.attachmentPaths, isNot(contains('C:/a')));
      final reopened = controller(_ScriptedProvider());
      await reopened.openConversation(chat.conversationId!);
      expect(reopened.attachmentPaths, chat.attachmentPaths);
    });

    test('memory filters are saved with the conversation', () async {
      final chat = controller(_ScriptedProvider());
      await chat.ensureConversation();

      await chat.updateMemoryFilters(
        const MemorySearchFilters(applications: {'Code'}),
      );

      expect(chat.hasMemoryFilters, isTrue);
      final reopened = controller(_ScriptedProvider());
      await reopened.openConversation(chat.conversationId!);
      expect(reopened.memoryFilters.applications, {'Code'});
    });

    test('an empty conversation is discarded', () async {
      final chat = controller(_ScriptedProvider());
      await chat.ensureConversation();

      await chat.discardEmptyConversation();

      expect(chat.conversationId, isNull);
    });

    test('a new chat clears the conversation state', () async {
      final chat = controller(
        _ScriptedProvider(const [
          _Reply(['ok']),
        ]),
      );
      await chat.send('oi');
      await chat.addAttachments(['C:/a']);

      chat.startNewChat();

      expect(chat.started, isFalse);
      expect(chat.conversationId, isNull);
      expect(chat.attachmentPaths, isEmpty);
      expect(chat.lastEvidence, isEmpty);
    });
  });
}
