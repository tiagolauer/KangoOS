// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'KangoOS';

  @override
  String get workspaceSubtitle => 'Memória de trabalho local';

  @override
  String get memoryReady => 'MEMÓRIA PRONTA';

  @override
  String get memorySources => 'SNIPPETS + ATIVIDADE + LTM';

  @override
  String get quickActions => 'ATALHOS';

  @override
  String get nowLabel => 'AGORA';

  @override
  String get personalArchive => 'ARQUIVO PESSOAL';

  @override
  String get localMemory => 'Memória local';

  @override
  String get captureActiveStatus => 'Captura ativa';

  @override
  String get capturePausedStatus => 'Captura pausada';

  @override
  String get ptBrStatus => 'Respostas em PT-BR';

  @override
  String get commonSave => 'Salvar';

  @override
  String chatRequestFailed(String error) {
    return 'Falha na requisição: $error';
  }

  @override
  String get commonUndo => 'Desfazer';

  @override
  String get activityDeleted => 'Registro de atividade excluído.';

  @override
  String get deleteSnippetTitle => 'Excluir este snippet?';

  @override
  String deleteSnippetBody(String title) {
    return '\"$title\" vai embora de vez, a menos que você tenha uma exportação.';
  }

  @override
  String get deleteConversationTitle => 'Excluir esta conversa?';

  @override
  String deleteConversationBody(String preview) {
    return '\"$preview\" e todas as mensagens dela serão excluídas.';
  }

  @override
  String get discardChangesTitle => 'Descartar suas alterações?';

  @override
  String get discardChangesBody =>
      'Este snippet tem edições que você ainda não salvou.';

  @override
  String get discardChangesConfirm => 'Descartar';

  @override
  String get snippetTitleRequired => 'O título é obrigatório.';

  @override
  String get snippetContentRequired => 'O código é obrigatório.';

  @override
  String get startupErrorTitle => 'O KangoOS não conseguiu iniciar';

  @override
  String get startupErrorBody =>
      'Algo falhou antes de a janela abrir: o cofre de credenciais do sistema, o banco criptografado ou o ícone da bandeja. Os detalhes abaixo dizem qual.';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonDelete => 'Excluir';

  @override
  String get commonBack => 'Voltar';

  @override
  String get commonClear => 'Limpar';

  @override
  String get commonEnable => 'Ativar';

  @override
  String get commonNotNow => 'Agora não';

  @override
  String get settingsSaved => 'Configurações salvas';

  @override
  String get tabSnippets => 'Snippets';

  @override
  String get tabActivity => 'Atividade';

  @override
  String get tabTimeline => 'Linha do tempo';

  @override
  String get newSnippet => 'Novo snippet';

  @override
  String get editSnippet => 'Editar snippet';

  @override
  String get generateDayRecap => 'Gerar resumo do dia';

  @override
  String get filterSnippets => 'Filtrar snippets';

  @override
  String get filterSnippetsSemantic => 'Filtrar snippets (semântico)';

  @override
  String get switchToKeywordSearch => 'Mudar para busca por palavra-chave';

  @override
  String get switchToSemanticSearch => 'Mudar para busca semântica';

  @override
  String get noSnippetsYet => 'Nenhum snippet ainda. Toque em + para criar.';

  @override
  String get noActivityYet => 'Nenhuma atividade capturada ainda.';

  @override
  String get noSummariesYet =>
      'Nenhum resumo ainda. Resumos automáticos aparecem aqui a cada 20 minutos de atividade capturada, ou toque na estrela para gerar um agora.';

  @override
  String get summaryAutoRecap => 'Resumo automático';

  @override
  String get summaryDayRecap => 'Resumo do dia';

  @override
  String get summaryMemory => 'Memória';

  @override
  String get dayRecapGenerated => 'Resumo do dia gerado.';

  @override
  String get dayRecapNoActivity => 'Nenhuma atividade capturada hoje ainda.';

  @override
  String get dayRecapLlmFailed =>
      'Falha ao gerar o resumo: não foi possível acessar o LLM.';

  @override
  String get dayRecapCancelled => 'Geração do resumo interrompida.';

  @override
  String llmTimedOut(int seconds) {
    return 'o modelo não respondeu em $seconds segundos';
  }

  @override
  String get stopGenerating => 'Interromper geração';

  @override
  String get thinking => 'Pensando…';

  @override
  String get copyToClipboard => 'Copiar para a área de transferência';

  @override
  String get copiedToClipboard => 'Copiado para a área de transferência.';

  @override
  String semanticSearchFailed(String error) {
    return 'Falha na busca semântica: $error';
  }

  @override
  String get snippetTitle => 'Título';

  @override
  String get snippetLanguage => 'Linguagem (opcional)';

  @override
  String get snippetTags => 'Tags (separadas por vírgula)';

  @override
  String get snippetCode => 'Código';

  @override
  String get suggestTagsViaLlm => 'Sugerir tags via LLM';

  @override
  String get noTagsSuggested => 'Nenhuma tag sugerida.';

  @override
  String tagSuggestionFailed(String error) {
    return 'Falha ao sugerir tags: $error';
  }

  @override
  String get setModelFirst =>
      'Defina um modelo nas configurações de LLM primeiro.';

  @override
  String get setApiKeyFirst =>
      'Defina uma chave de API nas configurações de LLM primeiro.';

  @override
  String get llmSettings => 'Configurações de LLM';

  @override
  String get llmProvider => 'Provedor';

  @override
  String get llmModel => 'Modelo';

  @override
  String get llmApiKey => 'Chave de API';

  @override
  String get llmBaseUrl => 'URL base (opcional)';

  @override
  String get embeddingModel => 'Modelo de embedding';

  @override
  String get embeddingModelHint =>
      'Usado na busca semântica. Roda no servidor Ollama acima; o modelo precisa estar baixado lá.';

  @override
  String get llmReasoningMode => 'Modo de raciocínio';

  @override
  String get llmReasoningHint =>
      'Só tem efeito em modelos com suporte a raciocínio, como as séries o/gpt-5, Claude com thinking e Gemini 2.5.';

  @override
  String get providerOllama => 'Ollama (local)';

  @override
  String get providerAnthropic => 'Anthropic';

  @override
  String get providerOpenAi => 'OpenAI';

  @override
  String get providerGemini => 'Gemini';

  @override
  String get reasoningFast => 'Rápido';

  @override
  String get reasoningBalanced => 'Equilibrado';

  @override
  String get reasoningExtraThinking => 'Raciocínio extra';

  @override
  String get serverSync => 'Sincronização com servidor';

  @override
  String get serverSyncDescription =>
      'Sincroniza snippets com um servidor KangoOS auto-hospedado. Apenas snippets: atividade capturada e histórico de conversas ficam neste dispositivo.';

  @override
  String get serverUrl => 'URL do servidor';

  @override
  String get serverApiToken => 'Token de API';

  @override
  String get syncNow => 'Sincronizar agora';

  @override
  String get syncInvalidUrl =>
      'Isso não é uma URL de servidor válida. Use algo como https://kango.exemplo.com.';

  @override
  String get syncUnsupportedScheme =>
      'Só há suporte para URLs de servidor http e https.';

  @override
  String get syncInsecureTitle => 'Enviar o token por HTTP puro?';

  @override
  String syncInsecureBody(String host) {
    return '$host não está nesta máquina, e http envia seu token de API e todos os snippets em texto puro. Qualquer um no caminho da rede pode ler. Use https, ou um túnel como Tailscale ou WireGuard.';
  }

  @override
  String get syncInsecureContinue => 'Sincronizar mesmo assim';

  @override
  String get syncSetUrlAndTokenFirst =>
      'Defina a URL do servidor e o token de API primeiro.';

  @override
  String syncSucceeded(int pushed, int pulled, int updated, int deleted) {
    return 'Sincronizado: $pushed enviados, $pulled recebidos, $updated atualizados, $deleted excluídos.';
  }

  @override
  String syncFailed(String error) {
    return 'Falha na sincronização: $error';
  }

  @override
  String get activityCapture => 'Captura de atividade';

  @override
  String get captureConsentBody =>
      'O KangoOS pode registrar o app e o título da janela em foco, para montar uma linha do tempo do seu trabalho.';

  @override
  String get captureConsentPrivacy =>
      'Os dados capturados ficam neste dispositivo por padrão. Enviar atividade a um modelo remoto para resumos automáticos exige uma permissão separada nas configurações de captura.';

  @override
  String get launchAtStartup => 'Iniciar o KangoOS junto com o sistema';

  @override
  String get launchAtStartupDescription =>
      'Inicia o KangoOS minimizado na bandeja quando você faz login, para a captura rodar sem abrir a janela.';

  @override
  String get captureActiveWindow => 'Capturar janela ativa';

  @override
  String get captureActiveWindowDescription =>
      'Registra o app e o título da janela a cada poucos segundos enquanto o KangoOS estiver aberto.';

  @override
  String get captureBrowserUrls => 'Capturar URLs do navegador';

  @override
  String get captureBrowserUrlsDescription =>
      'Também registra a URL da aba ativa no Chrome/Edge/Brave/Safari. Isso é conteúdo, não apenas metadado: desativado por padrão. No Windows/Linux, lê a barra de endereços via APIs de acessibilidade (melhor esforço, pode não funcionar sempre); no macOS, exige conceder permissão de Acessibilidade ao KangoOS.';

  @override
  String get captureVisibleText => 'Capturar texto visível (experimental)';

  @override
  String get captureVisibleTextDescription =>
      'Também registra o texto em foco (por exemplo, o conteúdo de um campo de texto), via Windows UI Automation. Roda em um processo auxiliar separado, então uma falha nele nunca afeta o KangoOS — mas isso significa que pode capturar nada silenciosamente em alguns sistemas.';

  @override
  String get captureClipboard => 'Capturar área de transferência';

  @override
  String get captureClipboardDescription =>
      'Também registra tudo que você copia. Esta é a fonte de captura mais sensível. Padrões comuns de credenciais são ocultados antes do armazenamento, mas o filtro não é completo. Desativada por padrão; apps excluídos continuam sendo ignorados, mas a área de transferência pode sobreviver ao app de onde você copiou.';

  @override
  String get allowRemoteSummaries => 'Permitir resumos automáticos remotos';

  @override
  String get allowRemoteSummariesDescription =>
      'Envia a atividade capturada ao LLM remoto configurado a cada 20 minutos. Desativado por padrão. Ollama no próprio dispositivo continua local e não exige esta permissão.';

  @override
  String get redactCapturedPii => 'Ocultar dados pessoais';

  @override
  String get redactCapturedPiiDescription =>
      'Ocultação best effort de e-mails, telefones e CPFs brasileiros e padrões de cartões antes de armazenar a captura. Desativada por padrão.';

  @override
  String get keepHistoryFor => 'Manter histórico por';

  @override
  String get keepHistoryDescription =>
      'Atividade mais antiga é removida automaticamente.';

  @override
  String get retentionForever => 'Para sempre';

  @override
  String retentionDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get excludedApps => 'Apps excluídos';

  @override
  String get excludedAppsDescription =>
      'Nunca capturados, por exemplo um gerenciador de senhas ou app de banco.';

  @override
  String get excludedAppHint => 'nome do processo, ex.: keepass.exe';

  @override
  String get clearAllActivity => 'Apagar toda a atividade capturada';

  @override
  String get clearAllActivityTitle => 'Apagar toda a atividade capturada?';

  @override
  String get clearAllActivityBody =>
      'Isso exclui permanentemente as atividades, os episódios e os resumos automáticos. Memórias manuais e duráveis serão preservadas.';

  @override
  String clearedEntries(int entries, int recaps) {
    return '$entries registros e $recaps resumos apagados.';
  }

  @override
  String get chatHistory => 'Histórico de conversas';

  @override
  String get newChat => 'Nova conversa';

  @override
  String get indexSnippets => 'Indexar snippets para busca semântica';

  @override
  String get captureSettings => 'Configurações de captura de atividade';

  @override
  String get more => 'Mais';

  @override
  String get exportSnippets => 'Exportar snippets…';

  @override
  String get importSnippets => 'Importar snippets…';

  @override
  String get snippetsExported => 'Snippets exportados.';

  @override
  String exportFailed(String error) {
    return 'Falha ao exportar: $error';
  }

  @override
  String importSucceeded(int imported, int skipped) {
    return '$imported importados, $skipped ignorados.';
  }

  @override
  String importFailed(String error) {
    return 'Falha ao importar: $error';
  }

  @override
  String indexedSnippets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count snippets indexados.',
      one: '1 snippet indexado.',
      zero: 'Nenhum snippet indexado.',
    );
    return '$_temp0';
  }

  @override
  String indexingFailed(String error) {
    return 'Falha ao indexar: $error';
  }

  @override
  String failedSnippetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count snippets falharam',
      one: '1 snippet falhou',
    );
    return '$_temp0';
  }

  @override
  String failedItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens falharam',
      one: '1 item falhou',
    );
    return '$_temp0';
  }

  @override
  String get semanticSearchUnavailable =>
      'Busca semântica indisponível — usando busca por palavra-chave. Verifique se o Ollama está rodando.';

  @override
  String get noSavedConversations => 'Nenhuma conversa salva ainda.';

  @override
  String get untitledChat => 'Conversa sem título';

  @override
  String messageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensagens',
      one: '1 mensagem',
    );
    return '$_temp0';
  }

  @override
  String get askAboutSnippets => 'Pergunte sobre seus snippets ou atividade';

  @override
  String get databaseErrorTitle => 'Não foi possível abrir seu banco de dados';

  @override
  String get databaseErrorBody =>
      'O KangoOS criptografa o banco com uma chave guardada no cofre de credenciais do sistema. Se essa chave foi removida, ou o banco foi copiado de outra máquina, ele não pode mais ser lido.';

  @override
  String databaseErrorPath(String path) {
    return 'Banco: $path';
  }

  @override
  String get timeNow => 'agora';

  @override
  String timeMinutesAgo(int minutes) {
    return 'há ${minutes}min';
  }

  @override
  String timeHoursAgo(int hours) {
    return 'há ${hours}h';
  }

  @override
  String timeDaysAgo(int days) {
    return 'há ${days}d';
  }

  @override
  String get dayToday => 'Hoje';

  @override
  String get dayYesterday => 'Ontem';

  @override
  String get greeting => 'O que vamos recuperar hoje?';

  @override
  String greetingNamed(String name) {
    return 'O que vamos recuperar hoje, $name?';
  }

  @override
  String get homeSubtitle =>
      'Pergunte, recupere contexto e conecte o que você fez sem tirar os dados deste dispositivo.';

  @override
  String get sectionSingleClickSummaries => 'AÇÕES DE MEMÓRIA';

  @override
  String get sectionFreeformChat => 'PERGUNTAS RÁPIDAS';

  @override
  String get todayActivity => 'ATIVIDADE DE HOJE';

  @override
  String get activityEmptyHint =>
      'Sua linha de atividade aparece aqui enquanto você trabalha.';

  @override
  String get deepStudyLabel => 'Investigação profunda';

  @override
  String get shuffleSuggestions => 'Embaralhar sugestões';

  @override
  String get actionDayRecapTitle => 'Resumo do dia';

  @override
  String get actionDayRecapDescription => 'Resumo da atividade capturada hoje';

  @override
  String get actionDayRecapPrompt =>
      'Resuma no que eu trabalhei hoje com base na minha atividade capturada.';

  @override
  String get actionStandupTitle => 'Atualização de daily';

  @override
  String get actionStandupDescription =>
      'O que você fez, o que vem depois, impedimentos';

  @override
  String get actionStandupPrompt =>
      'Me dê uma atualização de daily: no que trabalhei, o que vem a seguir e quaisquer impedimentos, com base na minha atividade capturada e nos meus snippets.';

  @override
  String get actionRecentSnippetsTitle => 'Snippets recentes';

  @override
  String get actionRecentSnippetsDescription =>
      'Visão geral do que você salvou por último';

  @override
  String get actionRecentSnippetsPrompt =>
      'Resuma meus snippets salvos mais recentemente.';

  @override
  String get actionMissingTagsTitle => 'Tags faltando';

  @override
  String get actionMissingTagsDescription =>
      'Encontre snippets que precisam de tags';

  @override
  String get actionMissingTagsPrompt =>
      'Quais dos meus snippets estão sem linguagem ou sem tags? Sugira algumas.';

  @override
  String get actionTopOfMindTitle => 'O que está em pauta';

  @override
  String get actionTopOfMindDescription =>
      'Temas recorrentes nos seus snippets';

  @override
  String get actionTopOfMindPrompt =>
      'Analise meus snippets e me diga quais temas ou tópicos aparecem mais.';

  @override
  String get actionTimeBreakdownTitle => 'Distribuição do tempo';

  @override
  String get actionTimeBreakdownDescription =>
      'Para onde foi seu tempo hoje, por app';

  @override
  String get actionTimeBreakdownPrompt =>
      'Detalhe como gastei meu tempo hoje por app ou atividade, com base na minha atividade capturada.';

  @override
  String get freeform1 => 'Resuma meus snippets desta semana';

  @override
  String get freeform2 => 'Quais linguagens eu mais uso?';

  @override
  String get freeform3 => 'Quais snippets eu não mexo há um tempo?';

  @override
  String get freeform4 =>
      'Escreva uma mensagem de commit para minha última mudança';

  @override
  String get freeform5 => 'O que devo limpar ou refatorar em seguida?';

  @override
  String explainSnippet(String title) {
    return 'Explique \"$title\"';
  }

  @override
  String get captureScreenText => 'Capturar texto da tela (OCR)';

  @override
  String get captureScreenTextDescription =>
      'Roda OCR somente na janela ativa quando ela muda. A captura é descartada se o foco mudar, o Windows for bloqueado ou a fonte estiver bloqueada. Desativado por padrão.';

  @override
  String get captureAudio => 'Transcrever áudio do microfone (Whisper)';

  @override
  String captureAudioDescription(int seconds) {
    return 'Enquanto ativado, grava blocos de $seconds segundos do microfone e usa detecção de voz antes de transcrever localmente com Whisper. Blocos sem voz são ignorados e todo arquivo de áudio é apagado logo após o processamento. Verifique se gravar é legal e aceitável onde você está antes de ativar.';
  }

  @override
  String get whisperModelMissing =>
      'Modelo de fala ainda não baixado (~140 MB).';

  @override
  String get whisperModelReady => 'Modelo de fala pronto.';

  @override
  String get downloadWhisperModel => 'Baixar modelo de fala';

  @override
  String downloadingWhisperModel(int percent) {
    return 'Baixando… $percent%';
  }

  @override
  String get deepStudyEnabled =>
      'DeepStudy ativado: investigar memórias com trilha de evidências';

  @override
  String get deepStudyDisabled =>
      'Ativar DeepStudy para uma investigação mais profunda com evidências';

  @override
  String whisperModelDownloadFailed(String error) {
    return 'Falha ao baixar o modelo: $error';
  }

  @override
  String get pauseCaptureTemporarily => 'Pausar temporariamente';

  @override
  String get pauseFor15Minutes => '15 minutos';

  @override
  String get pauseForOneHour => '1 hora';

  @override
  String get pauseForEightHours => '8 horas';

  @override
  String get resumeCaptureNow => 'Retomar agora';

  @override
  String capturePausedUntil(String time) {
    return 'A captura será retomada automaticamente às $time.';
  }

  @override
  String get knownCaptureSources => 'Fontes conhecidas';

  @override
  String get knownCaptureSourcesDescription =>
      'Novas aplicações ficam desativadas até você permitir a captura individualmente.';

  @override
  String get noKnownCaptureSources => 'Nenhuma aplicação detectada ainda.';

  @override
  String get blockCaptureSource => 'Bloquear esta fonte';

  @override
  String get unblockCaptureSource => 'Desbloquear esta fonte';

  @override
  String get captureSourceNeverCaptured => 'Nunca capturada';

  @override
  String captureSourceLastCaptured(String date, String time) {
    return 'Última captura em $date às $time';
  }

  @override
  String get captureSourceNoModalities => 'nenhuma modalidade observada';

  @override
  String get captureModalityMetadata => 'metadados';

  @override
  String get captureModalityClipboard => 'área de transferência';

  @override
  String get captureModalityBrowser => 'navegador';

  @override
  String get captureModalityVisibleText => 'texto visível';

  @override
  String get captureModalityScreenText => 'OCR';

  @override
  String get captureModalityAudio => 'áudio';

  @override
  String get microphoneCaptureActive => 'Microfone em captura';

  @override
  String get ocrCaptureActive => 'OCR da janela ativo';

  @override
  String get captureSuspendedLocked => 'Captura suspensa: Windows bloqueado';

  @override
  String get captureIdleMode => 'Captura em modo ocioso';

  @override
  String get privacyLifecycleTitle => 'Privacidade e ciclo de vida';

  @override
  String get privacyLifecycleDescription =>
      'Revise o impacto antes de excluir dados ou crie uma cópia completa e criptografada da LTM.';

  @override
  String get manageMemoryDeletion => 'Excluir dados por filtro';

  @override
  String get createLtmBackup => 'Criar backup com senha';

  @override
  String get restoreLtmBackup => 'Restaurar backup';

  @override
  String ltmBackupCreated(String path) {
    return 'Backup com senha salvo em $path';
  }

  @override
  String ltmBackupFailed(String error) {
    return 'Não foi possível criar o backup: $error';
  }

  @override
  String get ltmRestoreTitle => 'Restaurar toda a LTM?';

  @override
  String get ltmRestoreBody =>
      'O banco atual será substituído pelo backup criptografado. O KangoOS será reiniciado para concluir com segurança.';

  @override
  String get ltmRestoreConfirm => 'Restaurar e reiniciar';

  @override
  String get ltmRestoreStaged =>
      'Backup validado. Reinicie o KangoOS para concluir a restauração.';

  @override
  String ltmRestoreFailed(String error) {
    return 'Não foi possível restaurar o backup: $error';
  }

  @override
  String get ltmPassphraseTitle => 'Senha do backup';

  @override
  String get ltmPassphraseCreateBody =>
      'O backup é criptografado com esta senha, não com a chave deste computador, e por isso abre em qualquer instalação do KangoOS. Guarde a senha no seu gerenciador de senhas: sem ela, o backup não abre.';

  @override
  String get ltmPassphraseRestoreBody =>
      'Este backup foi criado com senha. Digite a senha usada ao criá-lo.';

  @override
  String get ltmPassphraseField => 'Senha';

  @override
  String get ltmPassphraseConfirmField => 'Repita a senha';

  @override
  String get ltmPassphraseContinue => 'Continuar';

  @override
  String ltmPassphraseTooShort(int count) {
    return 'Use pelo menos $count caracteres.';
  }

  @override
  String get ltmPassphraseMismatch => 'As senhas não conferem.';

  @override
  String get ltmPassphraseWrong => 'A senha não abre este backup.';

  @override
  String get memoryDeletionTitle => 'Exclusão granular da LTM';

  @override
  String get memoryDeletionDescription =>
      'Combine período, aplicações, modalidades e tipos. O preview inclui todos os derivados contaminados.';

  @override
  String get memoryDeletionAllHistory => 'Todo o histórico';

  @override
  String get memoryDeletionDateRange => 'Período';

  @override
  String get memoryDeletionApplications => 'Aplicações';

  @override
  String get memoryDeletionModalities => 'Modalidades';

  @override
  String get memoryDeletionTypes => 'Tipos de memória';

  @override
  String get memoryDeletionEmptyMeansAll => 'Sem seleção significa todos.';

  @override
  String get memoryDeletionNoApplications =>
      'Nenhuma aplicação capturada neste período.';

  @override
  String get memoryDeletionProtectedHint =>
      'Memórias manuais e duráveis ficam protegidas até serem selecionadas explicitamente.';

  @override
  String get memoryModalityVision => 'Visão (texto e OCR)';

  @override
  String get memoryTypeActivity => 'Atividades';

  @override
  String get memoryTypeEpisode => 'Episódios';

  @override
  String get memoryTypeAutomaticSummary => 'Resumos automáticos';

  @override
  String get memoryTypeManualSummary => 'Resumos manuais';

  @override
  String get memoryTypeDurable => 'Memórias duráveis';

  @override
  String get memoryDeletionPreview => 'Calcular impacto';

  @override
  String get memoryDeletionDelete => 'Excluir permanentemente';

  @override
  String get memoryDeletionConfirmTitle => 'Confirmar exclusão permanente?';

  @override
  String memoryDeletionPreviewCounts(
    int activities,
    int episodes,
    int summaries,
    int embeddings,
  ) {
    return '$activities atividades • $episodes episódios • $summaries resumos • $embeddings embeddings';
  }

  @override
  String memoryDeletionCompleted(int count) {
    return 'Exclusão concluída: $count registros afetados.';
  }
}
