import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:uuid/uuid.dart';

import '../data/mock_data.dart';
import '../models/auth_tokens.dart';
import '../models/chat_message.dart';
import '../models/feature.dart';
import '../models/genre.dart';
import '../models/movie.dart';
import '../models/plan.dart';
import '../models/plan_feature.dart';
import '../models/subscription.dart';
import '../models/title/title.dart';
import '../models/translation.dart';
import '../models/user.dart';
import '../models/vocab_term.dart';
import '../network/dio_client.dart';
import '../services/auth_api_service.dart';
import '../services/auth_service.dart';
import '../services/billing_api_service.dart';
import '../services/chat_api_service.dart';
import '../services/feature_api_service.dart';
import '../services/plan_api_service.dart';
import '../services/title_api_service.dart';
import '../services/user_api_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Discover providers
// ─────────────────────────────────────────────────────────────────────────────

/// Provider-side filters are state so they can drive the UI chips.
final discoverTypeProvider = StateProvider<String>((_) => 'popular');
final discoverFeatureTypeProvider = StateProvider<String>((_) => 'movie');
final discoverLanguageProvider = StateProvider<String>((_) => 'all');

Movie _titleToMovie(Title title) {
  final attr = title.attributes;
  final isTv = title.type == 'tvshow';
  return Movie(
    id: title.id,
    title: attr.title,
    year: attr.year?.toString() ?? '',
    director: isTv ? 'Series' : 'Various',
    genres: [Genre.all],
    synopsis: isTv
        ? '${attr.title} · ${attr.seasonsCount} seasons · '
              '${attr.subtitlesCount} subtitle tracks'
        : '${attr.title} · ${attr.subtitlesCount} subtitle tracks',
    posterUrl: attr.imgUrl,
    backdropUrl: attr.imgUrl,
    difficulty: _difficultyFor(attr.subtitlesCount),
    cefrLevel: CefrLevel.b2,
    termCount: attr.subtitlesCount,
    rating: 0,
    duration: isTv ? '${attr.seasonsCount} seasons' : 'Feature film',
    vocabTag: isTv ? 'Series' : 'Movie',
  );
}

DifficultyBand _difficultyFor(int subtitlesCount) {
  if (subtitlesCount >= 20) return DifficultyBand.mastery;
  if (subtitlesCount >= 5) return DifficultyBand.advanced;
  return DifficultyBand.intermediate;
}

final discoverProvider = FutureProvider<List<Title>>((ref) async {
  final service = TitleApiService();
  return service.discover(
    discoverType: ref.watch(discoverTypeProvider),
    featureType: ref.watch(discoverFeatureTypeProvider),
    languageCode: ref.watch(discoverLanguageProvider),
  );
});

final featuredMovieProvider = Provider<Movie?>((ref) {
  final discoverAsync = ref.watch(discoverProvider);
  if (discoverAsync.isLoading || discoverAsync.hasError) return null;
  final titles = discoverAsync.value ?? const <Title>[];
  if (titles.isEmpty) return null;
  return _titleToMovie(titles.first);
});

final trendingMoviesProvider = Provider<List<Movie>>((ref) {
  final discoverAsync = ref.watch(discoverProvider);
  if (discoverAsync.isLoading || discoverAsync.hasError) return const [];
  return (discoverAsync.value ?? const <Title>[])
      .take(6)
      .map(_titleToMovie)
      .toList();
});

final selectedGenreProvider = StateProvider<Genre>((ref) => Genre.all);

final filteredMoviesProvider = Provider<List<Movie>>((ref) {
  final genre = ref.watch(selectedGenreProvider);
  return MockData.moviesByGenre(genre);
});

// ─────────────────────────────────────────────────────────────────────────────
// Search
// ─────────────────────────────────────────────────────────────────────────────

final searchQueryProvider = StateProvider<String>((_) => '');
final searchTypeProvider = StateProvider<String?>((_) => null);
final searchYearProvider = StateProvider<int?>((_) => null);

final searchResultsProvider = FutureProvider<List<Title>>((ref) async {
  final query = ref.watch(searchQueryProvider).trim();
  if (query.length < 3) return const [];
  final service = TitleApiService();
  return service.search(
    query: query,
    type: ref.watch(searchTypeProvider),
    year: ref.watch(searchYearProvider),
  );
});

// ─────────────────────────────────────────────────────────────────────────────
// Deck (local only — no backend endpoints exist)
// ─────────────────────────────────────────────────────────────────────────────

class DeckNotifier extends StateNotifier<List<VocabTerm>> {
  DeckNotifier() : super([]);

  void toggleSave(VocabTerm term) {
    final exists = state.any((t) => t.id == term.id);
    if (exists) {
      state = state.where((t) => t.id != term.id).toList();
    } else {
      state = [...state, term.copyWith(isSaved: true)];
    }
  }

  bool isSaved(String termId) => state.any((t) => t.id == termId);

  void remove(String termId) =>
      state = state.where((t) => t.id != termId).toList();
}

final deckProvider = StateNotifierProvider<DeckNotifier, List<VocabTerm>>(
  (_) => DeckNotifier(),
);

final deckSearchQueryProvider = StateProvider<String>((_) => '');

final filteredDeckProvider = Provider<List<VocabTerm>>((ref) {
  final deck = ref.watch(deckProvider);
  final q = ref.watch(deckSearchQueryProvider).toLowerCase().trim();
  if (q.isEmpty) return deck;
  return deck
      .where(
        (t) =>
            t.term.toLowerCase().contains(q) ||
            t.definition.toLowerCase().contains(q) ||
            t.typeLabel.toLowerCase().contains(q),
      )
      .toList();
});

// ─────────────────────────────────────────────────────────────────────────────
// Auth
// ─────────────────────────────────────────────────────────────────────────────

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final int? userId;
  final String? error;

  const AuthState({this.status = AuthStatus.unknown, this.userId, this.error});

  AuthState copyWith({AuthStatus? status, int? userId, String? error}) =>
      AuthState(
        status: status ?? this.status,
        userId: userId ?? this.userId,
        error: error,
      );

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isLoading => status == AuthStatus.unknown;
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState()) {
    DioClient.onSessionExpired = _handleSessionExpired;
    _init();
  }

  final _authService = AuthApiService();

  void _handleSessionExpired() {
    if (!mounted) return;
    state = const AuthState(
      status: AuthStatus.unauthenticated,
      error: 'Your session expired. Please sign in again.',
    );
  }

  /// On cold start — check if stored tokens exist.
  Future<void> _init() async {
    final hasToken = await TokenStorage.hasTokens();
    final userId = await TokenStorage.userId();
    if (!mounted) return;
    state = AuthState(
      status: hasToken ? AuthStatus.authenticated : AuthStatus.unauthenticated,
      userId: userId,
    );
  }

  Future<void> login({required String email, required String password}) async {
    state = state.copyWith(status: AuthStatus.unknown, error: null);
    try {
      final tokens = await _authService.login(email: email, password: password);
      if (!mounted) return;
      state = AuthState(
        status: AuthStatus.authenticated,
        userId: tokens.userId,
      );
    } catch (e) {
      if (!mounted) return;
      state = AuthState(
        status: AuthStatus.unauthenticated,
        error: _errorMessage(e),
      );
      rethrow;
    }
  }

  Future<void> register({
    required String email,
    required String password,
    String? name,
    String nativeLanguage = 'en',
  }) async {
    state = state.copyWith(status: AuthStatus.unknown, error: null);
    try {
      await _authService.register(
        email: email,
        password: password,
        name: name,
        nativeLanguage: nativeLanguage,
      );
      // Auto-login after register
      await login(email: email, password: password);
    } catch (e) {
      if (!mounted) return;
      state = AuthState(
        status: AuthStatus.unauthenticated,
        error: _errorMessage(e),
      );
      rethrow;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    if (!mounted) return;
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> generateOtp(String email) => _authService.generateOtp(email);

  Future<void> validateOtp(String email, int otp) =>
      _authService.validateOtp(email, otp);

  Future<void> requestPasswordReset(String email) =>
      _authService.requestPasswordReset(email);

  Future<void> verifyPasswordReset({
    required String email,
    required int otp,
    required String password,
  }) => _authService.verifyPasswordReset(
    email: email,
    otp: otp,
    password: password,
  );
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (_) => AuthNotifier(),
);

// ─────────────────────────────────────────────────────────────────────────────
// Agent chat panel
// ─────────────────────────────────────────────────────────────────────────────

final agentChatOpenProvider = StateProvider<bool>((_) => false);

class AgentChatState {
  final List<ChatMessage> messages;
  final bool isTyping;
  final bool isLoadingChat;
  final String? activeChatUid;
  final String? error;
  final String? lastUserMessage;
  final String? lastMessageUid;
  final bool hasMoreMessages;
  final bool isLoadingOlder;
  final String? oldestAfterUid;
  final double? oldestAfterDate;

  const AgentChatState({
    required this.messages,
    this.isTyping = false,
    this.isLoadingChat = false,
    this.activeChatUid,
    this.error,
    this.lastUserMessage,
    this.lastMessageUid,
    this.hasMoreMessages = false,
    this.isLoadingOlder = false,
    this.oldestAfterUid,
    this.oldestAfterDate,
  });

  AgentChatState copyWith({
    List<ChatMessage>? messages,
    bool? isTyping,
    bool? isLoadingChat,
    String? activeChatUid,
    String? error,
    String? lastUserMessage,
    String? lastMessageUid,
    bool? hasMoreMessages,
    bool? isLoadingOlder,
    String? oldestAfterUid,
    double? oldestAfterDate,
    bool clearActiveChatUid = false,
    bool clearError = false,
  }) => AgentChatState(
    messages: messages ?? this.messages,
    isTyping: isTyping ?? this.isTyping,
    isLoadingChat: isLoadingChat ?? this.isLoadingChat,
    activeChatUid: clearActiveChatUid
        ? null
        : (activeChatUid ?? this.activeChatUid),
    error: clearError ? null : (error ?? this.error),
    lastUserMessage: lastUserMessage ?? this.lastUserMessage,
    lastMessageUid: lastMessageUid ?? this.lastMessageUid,
    hasMoreMessages: hasMoreMessages ?? this.hasMoreMessages,
    isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
    oldestAfterUid: oldestAfterUid ?? this.oldestAfterUid,
    oldestAfterDate: oldestAfterDate ?? this.oldestAfterDate,
  );
}

class AgentChatNotifier extends StateNotifier<AgentChatState> {
  AgentChatNotifier(this._ref) : super(AgentChatState(messages: [_welcomeMessage()]));

  final Ref _ref;
  final _chatService = ChatApiService();
  final _uuid = const Uuid();

  static ChatMessage _welcomeMessage({String id = 'welcome'}) => ChatMessage(
    id: id,
    text:
        "Hi! I'm your Phrase assistant. "
        "Ask me anything about a word, phrase, idiom, or scene.",
    role: MessageRole.agent,
    timestamp: DateTime.now(),
  );

  // ── Load an existing chat session ────────────────────────────────────────

  Future<void> loadChat(String chatUid) async {
    state = state.copyWith(isLoadingChat: true, clearError: true);
    try {
      final page = await _chatService.getMessages(chatUid, limit: 50);
      final messages = _decodeMessages(page.items, newestFirst: true);

      state = AgentChatState(
        messages: messages.isEmpty ? [_welcomeMessage()] : messages,
        activeChatUid: chatUid,
        isLoadingChat: false,
        hasMoreMessages: page.hasMore,
        oldestAfterUid: page.afterUid,
        oldestAfterDate: page.afterDate,
      );
    } catch (e) {
      if (!mounted) return;
      state = AgentChatState(
        messages: [_welcomeMessage()],
        activeChatUid: chatUid,
        isLoadingChat: false,
        error: _errorMessage(e),
      );
      rethrow;
    }
  }

  void clearError() => state = state.copyWith(clearError: true);

  /// Fetch the previous page of messages (keyset pagination).
  Future<void> loadOlderMessages() async {
    final chatUid = state.activeChatUid;
    if (chatUid == null || state.isLoadingOlder || !state.hasMoreMessages) {
      return;
    }
    state = state.copyWith(isLoadingOlder: true, clearError: true);
    try {
      final page = await _chatService.getMessages(
        chatUid,
        afterUid: state.oldestAfterUid,
        afterDate: state.oldestAfterDate,
        limit: 50,
      );
      final older = _decodeMessages(page.items, newestFirst: true);
      state = state.copyWith(
        messages: [...older, ...state.messages],
        isLoadingOlder: false,
        hasMoreMessages: page.hasMore,
        oldestAfterUid: page.afterUid ?? state.oldestAfterUid,
        oldestAfterDate: page.afterDate ?? state.oldestAfterDate,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoadingOlder: false,
        error: _errorMessage(e),
      );
    }
  }

  // ── Delete a chat session ────────────────────────────────────────────────

  Future<void> deleteChat(String chatUid) async {
    await _chatService.deleteChat(chatUid);
    _ref.read(chatHistoryProvider.notifier).refresh();
    if (state.activeChatUid == chatUid) clear();
  }

  // ── Send message ────────────────────────────────────────────────────────

  Future<void> sendMessage(String text, {String? reuseMessageUid}) async {
    final content = text.trim();
    if (content.isEmpty) return;

    final msgUid = reuseMessageUid ?? _uuid.v4();

    if (reuseMessageUid == null) {
      final userMsg = ChatMessage(
        id: 'u_${DateTime.now().microsecondsSinceEpoch}',
        text: content,
        role: MessageRole.user,
        timestamp: DateTime.now(),
        messageUid: msgUid,
      );
      state = state.copyWith(
        messages: [...state.messages, userMsg],
        isTyping: true,
        clearError: true,
        lastUserMessage: content,
        lastMessageUid: msgUid,
      );
    } else {
      state = state.copyWith(isTyping: true, clearError: true);
    }

    var accumulated = '';

    try {
      // 1. Create the session on first send. The same message_uid + content is
      //    used so the backend can treat this as the first turn.
      var chatUid = state.activeChatUid;
      if (chatUid == null) {
        chatUid = await _chatService.createChat(
          messageUid: msgUid,
          content: content,
        );
        if (!mounted) return;
        state = state.copyWith(activeChatUid: chatUid);
        _ref.read(chatHistoryProvider.notifier).refresh();
      }

      // 2. Stream the assistant answer.
      final sseStream = _chatService.sendMessage(
        chatUid: chatUid,
        messageUid: msgUid,
        content: content,
      );

      String? agentId;
      var finished = false;

      await for (final event in sseStream) {
        final chunk = event.content ?? '';

        if (event.isCached) {
          // Full answer arrived at once.
          accumulated = chunk;
          if (agentId == null) {
            agentId = _appendAgentMessage(accumulated);
          } else {
            _updateAgentMessage(agentId, accumulated);
          }
          finished = true;
          continue;
        }

        if (event.status == 'error') {
          throw ApiException(
            chunk.isEmpty ? 'The assistant could not answer.' : chunk,
          );
        }

        if (chunk.isNotEmpty) {
          accumulated += chunk;
          if (agentId == null) {
            agentId = _appendAgentMessage(accumulated);
          } else {
            _updateAgentMessage(agentId, accumulated);
          }
        }

        if (event.status == 'success') {
          finished = true;
        }
      }

      if (!mounted) return;
      state = state.copyWith(
        isTyping: false,
        // A cached event has no explicit success frame.
        hasMoreMessages: state.hasMoreMessages,
      );
      if (!finished && accumulated.isEmpty) {
        throw const ApiException('The assistant returned no answer.');
      }
      _ref.read(chatHistoryProvider.notifier).refresh();
    } catch (e) {
      if (!mounted) return;
      final errMsg = ChatMessage(
        id: 'err_${DateTime.now().microsecondsSinceEpoch}',
        text: accumulated.isEmpty
            ? _errorMessage(e)
            : 'The answer above was delivered, but the server could not '
                  'save it. It may be lost after reloading this chat.',
        role: MessageRole.agent,
        timestamp: DateTime.now(),
        isError: true,
        messageUid: msgUid,
      );
      state = state.copyWith(
        messages: [...state.messages, errMsg],
        isTyping: false,
        error: _errorMessage(e),
      );
    }
  }

  String _appendAgentMessage(String text) {
    final id = 'a_${DateTime.now().microsecondsSinceEpoch}';
    state = state.copyWith(
      messages: [
        ...state.messages,
        ChatMessage(
          id: id,
          text: text,
          role: MessageRole.agent,
          timestamp: DateTime.now(),
        ),
      ],
      isTyping: true,
    );
    return id;
  }

  void _updateAgentMessage(String id, String text) {
    state = state.copyWith(
      messages: state.messages
          .map(
            (m) => m.id == id
                ? ChatMessage(
                    id: m.id,
                    text: text,
                    role: m.role,
                    timestamp: m.timestamp,
                  )
                : m,
          )
          .toList(),
      isTyping: true,
    );
  }

  // ── Retry last failed message ───────────────────────────────────────────

  Future<void> retryLastMessage() async {
    if (state.lastUserMessage == null || state.lastMessageUid == null) return;

    final messagesWithoutError = state.messages
        .where((m) => m.messageUid != state.lastMessageUid || !m.isError)
        .toList();

    state = state.copyWith(messages: messagesWithoutError);
    await sendMessage(
      state.lastUserMessage!,
      reuseMessageUid: state.lastMessageUid,
    );
  }

  // ── Clear conversation ──────────────────────────────────────────────────

  void clear() {
    state = AgentChatState(
      messages: [
        _welcomeMessage(id: 'welcome_${DateTime.now().microsecondsSinceEpoch}'),
      ],
    );
  }

  List<ChatMessage> _decodeMessages(
    List<Map<String, dynamic>> items, {
    required bool newestFirst,
  }) {
    final decoded = items
        .map((m) {
          final role = m['role'] == 'user'
              ? MessageRole.user
              : MessageRole.agent;
          final timestamp =
              DateTime.tryParse(m['created_at']?.toString() ?? '')?.toLocal() ??
              DateTime.now();
          final serverId = m['id']?.toString() ?? m['message_uid']?.toString();
          return ChatMessage(
            id: 'srv_${serverId ?? _uuid.v4()}',
            text: (m['content'] ?? '').toString(),
            role: role,
            timestamp: timestamp,
            isError: m['status'] == 'error',
            messageUid: m['message_uid']?.toString(),
          );
        })
        .where((m) => m.text.trim().isNotEmpty)
        .toList();

    return newestFirst ? decoded.reversed.toList() : decoded;
  }
}

final agentChatProvider =
    StateNotifierProvider<AgentChatNotifier, AgentChatState>(
      (ref) => AgentChatNotifier(ref),
    );

// ─────────────────────────────────────────────────────────────────────────────
// Chat history — list of all chat sessions
// ─────────────────────────────────────────────────────────────────────────────

class ChatHistoryState {
  final List<ChatSession> chats;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final String? afterUid;
  final double? afterDate;
  final String? error;

  const ChatHistoryState({
    this.chats = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = false,
    this.afterUid,
    this.afterDate,
    this.error,
  });

  ChatHistoryState copyWith({
    List<ChatSession>? chats,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    String? afterUid,
    double? afterDate,
    String? error,
    bool clearError = false,
  }) => ChatHistoryState(
    chats: chats ?? this.chats,
    isLoading: isLoading ?? this.isLoading,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    hasMore: hasMore ?? this.hasMore,
    afterUid: afterUid ?? this.afterUid,
    afterDate: afterDate ?? this.afterDate,
    error: clearError ? null : (error ?? this.error),
  );
}

class ChatHistoryNotifier extends StateNotifier<ChatHistoryState> {
  ChatHistoryNotifier() : super(const ChatHistoryState()) {
    Future.microtask(refresh);
  }

  final _service = ChatApiService();
  static const _pageSize = 30;

  Future<void> refresh() async {
    if (!mounted) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final page = await _service.getChats(limit: _pageSize);
      if (!mounted) return;
      state = ChatHistoryState(
        chats: page.items,
        hasMore: page.hasMore,
        afterUid: page.afterUid,
        afterDate: page.afterDate,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(isLoading: false, error: _errorMessage(e));
    }
  }

  Future<void> loadMore() async {
    if (!mounted || state.isLoadingMore || !state.hasMore) return;
    state = state.copyWith(isLoadingMore: true, clearError: true);
    try {
      final page = await _service.getChats(
        afterUid: state.afterUid,
        afterDate: state.afterDate,
        limit: _pageSize,
      );
      if (!mounted) return;
      state = state.copyWith(
        chats: [...state.chats, ...page.items],
        isLoadingMore: false,
        hasMore: page.hasMore,
        afterUid: page.afterUid ?? state.afterUid,
        afterDate: page.afterDate ?? state.afterDate,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(isLoadingMore: false, error: _errorMessage(e));
    }
  }
}

final chatHistoryProvider =
    StateNotifierProvider<ChatHistoryNotifier, ChatHistoryState>(
      (_) => ChatHistoryNotifier(),
    );

// ─────────────────────────────────────────────────────────────────────────────
// Current user & billing
// ─────────────────────────────────────────────────────────────────────────────

final currentUserProvider = FutureProvider<User?>((ref) async {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated) return null;

  // Let failures surface to the screen so an API/network error is not
  // misreported as "not signed in". The router still redirects on auth loss.
  return UserApiService().getProfile();
});

final userSubscriptionsProvider = FutureProvider<List<Subscription>>((
  ref,
) async {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated) return const [];
  return UserApiService().getSubscriptions();
});

final pricingProvider = FutureProvider<List<PlanWithFeatures>>((ref) async {
  return BillingApiService().getPricing();
});

// ─────────────────────────────────────────────────────────────────────────────
// Feature Providers (admin)
// ─────────────────────────────────────────────────────────────────────────────

class FeatureState {
  final List<Feature> features;
  final bool isLoading;
  final String? error;

  const FeatureState({
    this.features = const [],
    this.isLoading = false,
    this.error,
  });

  FeatureState copyWith({
    List<Feature>? features,
    bool? isLoading,
    String? error,
  }) => FeatureState(
    features: features ?? this.features,
    isLoading: isLoading ?? this.isLoading,
    error: error,
  );

  R when<R>({
    required R Function(FeatureState state) data,
    R Function()? loading,
    R Function(Object error, StackTrace stackTrace)? error,
  }) {
    if (isLoading) return loading?.call() ?? data(this);
    if (this.error != null) {
      return error?.call(this.error!, StackTrace.current) ?? data(this);
    }
    return data(this);
  }
}

class FeatureNotifier extends StateNotifier<FeatureState> {
  FeatureNotifier(this._ref) : super(const FeatureState()) {
    Future.microtask(loadFeatures);
  }

  final Ref _ref;
  final _featureService = FeatureApiService();

  Future<void> loadFeatures() async {
    if (!mounted) return;
    state = state.copyWith(isLoading: true, error: null);
    try {
      final features = await _featureService.getFeatures();
      if (!mounted) return;
      state = state.copyWith(features: features, isLoading: false);
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(isLoading: false, error: _errorMessage(e));
    }
  }

  Future<void> createFeature({
    required String name,
    required String description,
    required int quantity,
    required String unit,
  }) async {
    await _featureService.createFeature(
      name: name,
      description: description,
      quantity: quantity,
      unit: unit,
    );
    // `POST /feature` returns `FeatureSchema` (no id), so re-fetch the
    // list to obtain the server-assigned identifiers before plans can use them.
    await loadFeatures();
    _ref.invalidate(featuresProvider);
  }
}

final featureProvider = StateNotifierProvider<FeatureNotifier, FeatureState>(
  (ref) => FeatureNotifier(ref),
);

final featureStateProvider = featureProvider;

final featuresProvider = FutureProvider<List<Feature>>((ref) async {
  return FeatureApiService().getFeatures();
});

// ─────────────────────────────────────────────────────────────────────────────
// Plan Providers (admin)
// ─────────────────────────────────────────────────────────────────────────────

class PlanState {
  final List<Plan> plans;
  final bool isLoading;
  final String? error;
  final String statusFilter;

  const PlanState({
    this.plans = const [],
    this.isLoading = false,
    this.error,
    this.statusFilter = 'active',
  });

  PlanState copyWith({
    List<Plan>? plans,
    bool? isLoading,
    String? error,
    String? statusFilter,
  }) => PlanState(
    plans: plans ?? this.plans,
    isLoading: isLoading ?? this.isLoading,
    error: error,
    statusFilter: statusFilter ?? this.statusFilter,
  );

  R when<R>({
    required R Function(PlanState state) data,
    R Function()? loading,
    R Function(Object error, StackTrace stackTrace)? error,
  }) {
    if (isLoading) return loading?.call() ?? data(this);
    if (this.error != null) {
      return error?.call(this.error!, StackTrace.current) ?? data(this);
    }
    return data(this);
  }
}

class PlanNotifier extends StateNotifier<PlanState> {
  PlanNotifier(this._ref) : super(const PlanState()) {
    Future.microtask(loadPlans);
  }

  final Ref _ref;
  final _planService = PlanApiService();

  Future<void> loadPlans({String? status}) async {
    final filter = status ?? state.statusFilter;
    if (!mounted) return;
    state = state.copyWith(
      isLoading: true,
      error: null,
      statusFilter: filter,
    );
    try {
      final plans = await _planService.getPlans(status: filter);
      if (!mounted) return;
      state = state.copyWith(plans: plans, isLoading: false);
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(isLoading: false, error: _errorMessage(e));
    }
  }

  Future<void> createPlan({
    required String name,
    required double priceAmount,
    required String benefit,
    required String status,
    required String planBillingType,
  }) async {
    await _planService.createPlan(
      name: name,
      priceAmount: priceAmount,
      benefit: benefit,
      status: status,
      planBillingType: planBillingType,
    );
    await loadPlans();
    _invalidateReferenceData();
  }

  Future<void> updatePlan({
    required int id,
    double? priceAmount,
    String? benefit,
    String? status,
  }) async {
    await _planService.updatePlan(
      id: id,
      priceAmount: priceAmount,
      benefit: benefit,
      status: status,
    );
    await loadPlans();
    _invalidateReferenceData();
  }

  Future<void> deletePlan(int id) async {
    await _planService.deletePlan(id);
    if (!mounted) return;
    state = state.copyWith(
      plans: state.plans.where((p) => p.id != id).toList(),
      error: null,
    );
    _invalidateReferenceData();
  }

  Future<void> addFeatureToPlan({
    required int planId,
    required int featureId,
    required int usageLimit,
  }) async {
    await _planService.addFeatureToPlan(
      planId: planId,
      featureId: featureId,
      usageLimit: usageLimit,
    );
    _invalidateReferenceData();
  }

  Future<void> removeFeatureFromPlan(int planFeatureId) async {
    await _planService.removeFeatureFromPlan(planFeatureId);
    _invalidateReferenceData();
  }

  void _invalidateReferenceData() {
    _ref.invalidate(planFeaturesProvider);
    _ref.invalidate(plansProvider);
    _ref.invalidate(pricingProvider);
  }
}

final planProvider = StateNotifierProvider<PlanNotifier, PlanState>(
  (ref) => PlanNotifier(ref),
);

final planStateProvider = planProvider;

final plansProvider = FutureProvider<List<Plan>>((ref) async {
  return PlanApiService().getPlans();
});

final planFeaturesProvider = FutureProvider<List<PlanWithFeatures>>((
  ref,
) async {
  return PlanApiService().getPlanFeatures();
});

// ─────────────────────────────────────────────────────────────────────────────
// Title details
// ─────────────────────────────────────────────────────────────────────────────

class TitleDetailsParams {
  final String id;
  final String language;
  final bool byImdb;

  const TitleDetailsParams({
    required this.id,
    required this.language,
    this.byImdb = false,
  });

  @override
  bool operator ==(Object other) =>
      other is TitleDetailsParams &&
      other.id == id &&
      other.language == language &&
      other.byImdb == byImdb;

  @override
  int get hashCode => Object.hash(id, language, byImdb);
}

class TitleDetailsData {
  final Title title;
  final List<Translation> translations;
  final String? translationsError;

  const TitleDetailsData({
    required this.title,
    required this.translations,
    this.translationsError,
  });
}

/// Resolves a title and its extracted phrases.
///
/// Discover/search returns a `feature_id` while the translations endpoint needs
/// an IMDb id. We therefore resolve metadata first (unless [byImdb] is set) and
/// then request translations for the requested subtitle language.
final titleDetailsProvider =
    FutureProvider.family<TitleDetailsData, TitleDetailsParams>((
      ref,
      params,
    ) async {
      final service = TitleApiService();

      List<Title> results;
      if (params.byImdb) {
        results = await service.search(imdbId: params.id);
      } else {
        final featureId = int.tryParse(params.id);
        results = featureId == null
            ? const []
            : await service.search(featureId: featureId);
        if (results.isEmpty) {
          results = await service.search(imdbId: params.id);
        }
      }

      if (results.isEmpty) {
        throw ApiException('Title "${params.id}" was not found.');
      }

      final title = results.first;
      final imdbId = title.attributes.imdbIdString;
      if (imdbId == null || imdbId.isEmpty) {
        return TitleDetailsData(
          title: title,
          translations: const [],
          translationsError: 'This title has no IMDb id, so phrases cannot be '
              'loaded.',
        );
      }

      try {
        final translations = await service.getTranslations(
          imdbId,
          params.language,
        );
        return TitleDetailsData(title: title, translations: translations);
      } catch (e) {
        return TitleDetailsData(
          title: title,
          translations: const [],
          translationsError: _errorMessage(e),
        );
      }
    });

// ─────────────────────────────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────────────────────────────

/// Public wrapper so widgets can render the same clean message as providers.
String uiErrorMessage(Object error) => _errorMessage(error);

String _errorMessage(Object error) {
  if (error is DioException) {
    final inner = error.error;
    if (inner is ApiException) return inner.message;
    if (inner != null) return inner.toString();
    return error.message ?? 'Request failed';
  }
  if (error is ApiException) return error.message;
  final text = error.toString();
  return text.replaceFirst('Exception: ', '');
}
