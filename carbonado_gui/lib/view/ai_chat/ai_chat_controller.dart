import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/ai_chat_service.dart';
import 'package:carbonado_domain/api/ai_settings_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/ai/ai_answer.dart';
import 'package:carbonado_domain/dto/ai/ai_provider.dart';
import 'package:carbonado_gui/dto/ai_chat_entry.dart';
import 'package:carbonado_ui/controller/page_nav_controller.dart';

class AiChatController extends ChangeNotifier {
  AiChatController({required this.pageId, required this.pageNavController});

  // ---------------------------------------------------------------------------
  // Dependencies
  // ---------------------------------------------------------------------------

  final String pageId;
  final PageNavController pageNavController;
  final AiChatService _chat = GetIt.instance<AiChatService>();
  final AiSettingsService _settings = GetIt.instance<AiSettingsService>();
  final TextEditingController questionController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  late AiProvider _provider = _settings.provider;
  final List<AiChatEntry> _entries = [];
  String? _pendingQuestion;
  bool _ready = false;
  bool _disposed = false;

  // ---------------------------------------------------------------------------
  // Basic getters
  // ---------------------------------------------------------------------------

  AiProvider get provider => _provider;

  List<AiChatEntry> get entries => _entries;

  String? get pendingQuestion => _pendingQuestion;

  bool get busy => _pendingQuestion != null;

  bool get ready => _ready;

  bool get canClear => !busy && _entries.isNotEmpty;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  void init() {
    pageNavController.pageId.addListener(_onPageShow);
    reload();
  }

  @override
  void dispose() {
    _disposed = true;
    pageNavController.pageId.removeListener(_onPageShow);
    questionController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  void reload() {
    if (_disposed) return;

    if (_provider != _settings.provider) {
      if (busy) _chat.cancel();
      _chat.clear();
      _entries.clear();
      _provider = _settings.provider;
    }
    _ready = _settings.apiKey != null && _settings.modelId != null;
    notifyListeners();
  }

  void _onPageShow() {
    if (pageNavController.pageId.value != pageId) return;

    WidgetsBinding.instance.addPostFrameCallback((_) => reload());
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  Future<OpResult<AiAnswer>?> send() async {
    final question = questionController.text.trim();
    if (busy || question.isEmpty) return null;

    _pendingQuestion = question;
    questionController.clear();
    notifyListeners();
    final result = await _chat.ask(question);
    if (_disposed) return null;

    _pendingQuestion = null;
    final answer = result.data;
    if (answer != null) {
      _entries.add(AiChatEntry(question: question, answer: answer));
    } else if (questionController.text.isEmpty) {
      questionController.text = question;
    }
    notifyListeners();
    return result;
  }

  void cancel() => _chat.cancel();

  void clear() {
    _chat.clear();
    _entries.clear();
    notifyListeners();
  }
}
