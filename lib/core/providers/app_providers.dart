import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:dio/dio.dart';

import '../data/mock_data.dart';
import '../models/auth_tokens.dart';
import '../models/chat_message.dart';
import '../models/feature.dart';
import '../models/genre.dart';
import '../models/movie.dart';
import '../models/plan.dart';
import '../models/plan_feature.dart';
import '../models/title/title.dart';
import '../models/user.dart';
import '../models/vocab_term.dart';
import '../services/auth_api_service.dart';
import '../services/auth_service.dart';
import '../services/chat_api_service.dart';
import '../services/feature_api_service.dart';
import '../services/plan_api_service.dart';
import '../services/title_api_service.dart';
import '../services/user_api_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Discover / mock data providers
// ─────────────────────────────────────────────────────────────────────────────

final featuredMovieProvider = Provider<Movie>((_) => MockData.featuredMovie);

final trendingMoviesProvider = Provider<List<Movie>>(
  (_) => MockData.trendingMovies,
);

final selectedGenreProvider = StateProvider<Genre>((ref) => Genre.all);

final filteredMoviesProvider = Provider<List<Movie>>((ref) {
  final genre = ref.watch(selectedGenreProvider);
  return MockData.moviesByGenre(genre);
});

// ─────────────────────────────────────────────────────────────────────────────
// Deck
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
    _init();
  }

  final _authService = AuthApiService();

  /// On cold start — check if stored tokens exist.
  Future<void> _init() async {
    final hasToken = await TokenStorage.hasTokens();
    final userId = await TokenStorage.userId();
    state = AuthState(
      status: hasToken ? AuthStatus.authenticated : AuthStatus.unauthenticated,
      userId: userId,
    );
  }

  Future<void> login({required String email, required String password}) async {
    state = state.copyWith(status: AuthStatus.unknown, error: null);
    try {
      final tokens = await _authService.login(email: email, password: password);
      state = AuthState(
        status: AuthStatus.authenticated,
        userId: tokens.userId,
      );
    } catch (e) {
      // DioException wraps ApiException — e.toString() gives the clean message
      final msg = e is DioException && e.error != null
          ? e.error.toString()
          : e.toString();
      state = AuthState(status: AuthStatus.unauthenticated, error: msg);
      rethrow;
    }
  }

  Future<void> register({
    required String email,
    required String password,
    String? name,
  }) async {
    state = state.copyWith(status: AuthStatus.unknown, error: null);
    try {
      await _authService.register(email: email, password: password, name: name);
      // Auto-login after register
      await login(email: email, password: password);
    } catch (e) {
      final msg = e is DioException && e.error != null
          ? e.error.toString()
          : e.toString();
      state = AuthState(status: AuthStatus.unauthenticated, error: msg);
      rethrow;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (_) => AuthNotifier(),
);

// ─────────────────────────────────────────────────────────────────────────────
// Agent chat panel
// ─────────────────────────────────────────────────────────────────────────────

final agentChatOpenProvider = StateProvider<bool>((_) => false);

// ─────────────────────────────────────────────────────────────────────────────
// Agent chat messages — wired to real SSE backend
// ─────────────────────────────────────────────────────────────────────────────

class AgentChatState {
  final List<ChatMessage> messages;
  final bool isTyping;
  final String? activeChatUid;
  final String? error;
  final String? lastUserMessage; // Store for retry
  final String? lastMessageUid; // Store for idempotent retry

  const AgentChatState({
    required this.messages,
    this.isTyping = false,
    this.activeChatUid,
    this.error,
    this.lastUserMessage,
    this.lastMessageUid,
  });

  AgentChatState copyWith({
    List<ChatMessage>? messages,
    bool? isTyping,
    String? activeChatUid,
    String? error,
    String? lastUserMessage,
    String? lastMessageUid,
  }) => AgentChatState(
    messages: messages ?? this.messages,
    isTyping: isTyping ?? this.isTyping,
    activeChatUid: activeChatUid ?? this.activeChatUid,
    error: error,
    lastUserMessage: lastUserMessage ?? this.lastUserMessage,
    lastMessageUid: lastMessageUid ?? this.lastMessageUid,
  );
}

class AgentChatNotifier extends StateNotifier<AgentChatState> {
  AgentChatNotifier() : super(AgentChatState(messages: [_welcomeMessage()]));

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

  // ── Ensure a chat session exists on the server ──────────────────────────

  Future<String> _ensureChatSession() async {
    if (state.activeChatUid != null) return state.activeChatUid!;
    final uid = await _chatService.createChat(title: 'Phrase Assistant');
    state = state.copyWith(activeChatUid: uid);
    return uid;
  }

  // ── Load an existing chat session ────────────────────────────────────────

  Future<void> loadChat(String chatUid) async {
    try {
      final messages = await _chatService.getMessages(chatUid);

      // Convert backend messages to ChatMessage objects
      final chatMessages = messages.map((m) {
        final role = m['role'] == 'user' ? MessageRole.user : MessageRole.agent;
        final timestamp = m['created_at'] != null
            ? DateTime.tryParse(m['created_at'].toString()) ?? DateTime.now()
            : DateTime.now();

        return ChatMessage(
          id: m['uid']?.toString() ?? _uuid.v4(),
          text: m['content']?.toString() ?? '',
          role: role,
          timestamp: timestamp,
        );
      }).toList();

      state = AgentChatState(
        messages: chatMessages.isEmpty ? [_welcomeMessage()] : chatMessages,
        activeChatUid: chatUid,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
      rethrow;
    }
  }

  // ── Delete a chat session ────────────────────────────────────────────────

  Future<void> deleteChat(String chatUid) async {
    await _chatService.deleteChat(chatUid);

    // If the deleted chat was the active one, clear it
    if (state.activeChatUid == chatUid) {
      clear();
    }
  }

  // ── Send message ────────────────────────────────────────────────────────

  Future<void> sendMessage(String text, {String? reuseMessageUid}) async {
    if (text.trim().isEmpty) return;

    final msgUid = reuseMessageUid ?? _uuid.v4();

    // 1. Append user bubble immediately (only if not retrying)
    if (reuseMessageUid == null) {
      final userMsg = ChatMessage(
        id: 'u_${DateTime.now().millisecondsSinceEpoch}',
        text: text.trim(),
        role: MessageRole.user,
        timestamp: DateTime.now(),
      );
      state = state.copyWith(
        messages: [...state.messages, userMsg],
        isTyping: true,
        error: null,
        lastUserMessage: text.trim(),
        lastMessageUid: msgUid,
      );
    } else {
      // Retrying - just set typing state
      state = state.copyWith(isTyping: true, error: null);
    }

    try {
      // 2. Get/create chat session
      final chatUid = await _ensureChatSession();

      // 3. Stream SSE chunks — add agent bubble only when first chunk arrives
      final sseStream = _chatService.sendMessage(
        chatUid: chatUid,
        messageUid: msgUid,
        content: text.trim(),
      );

      String accumulated = '';
      String? agentId;
      bool firstChunk = true;

      await for (final event in sseStream) {
        if (event.chunk != null && event.chunk!.isNotEmpty) {
          accumulated += event.chunk!;

          // Add agent bubble on first chunk
          if (firstChunk) {
            agentId = 'a_${DateTime.now().millisecondsSinceEpoch}';
            final agentMsg = ChatMessage(
              id: agentId,
              text: accumulated,
              role: MessageRole.agent,
              timestamp: DateTime.now(),
            );
            state = state.copyWith(
              messages: [...state.messages, agentMsg],
              isTyping: true,
            );
            firstChunk = false;
          } else {
            // Update the agent message with accumulated text
            final updated = state.messages.map((m) {
              if (m.id == agentId) {
                return ChatMessage(
                  id: m.id,
                  text: accumulated,
                  role: m.role,
                  timestamp: m.timestamp,
                );
              }
              return m;
            }).toList();
            state = state.copyWith(messages: updated, isTyping: true);
          }
        }

        if (event.status == 'error') {
          // Handle error status from stream
          throw Exception(event.chunk ?? 'An error occurred');
        }

        if (event.status == 'success' || event.status == 'error') {
          break;
        }
      }

      state = state.copyWith(isTyping: false);
    } catch (e) {
      // Show error message with retry capability
      final errMsg = ChatMessage(
        id: 'err_${DateTime.now().millisecondsSinceEpoch}',
        text: _formatErrorMessage(e),
        role: MessageRole.agent,
        timestamp: DateTime.now(),
        isError: true,
        messageUid: msgUid,
      );
      state = state.copyWith(
        messages: [...state.messages, errMsg],
        isTyping: false,
        error: e.toString(),
      );
    }
  }

  // ── Retry last failed message ───────────────────────────────────────────

  Future<void> retryLastMessage() async {
    if (state.lastUserMessage == null || state.lastMessageUid == null) return;

    // Remove the error message
    final messagesWithoutError = state.messages
        .where((m) => m.messageUid != state.lastMessageUid || !m.isError)
        .toList();

    state = state.copyWith(messages: messagesWithoutError);

    // Retry with the same message UID for idempotency
    await sendMessage(
      state.lastUserMessage!,
      reuseMessageUid: state.lastMessageUid,
    );
  }

  // ── Format error message ────────────────────────────────────────────────

  String _formatErrorMessage(dynamic error) {
    final errorStr = error.toString();

    if (errorStr.contains('SocketException') ||
        errorStr.contains('Failed host lookup')) {
      return 'Unable to connect to server. Please check your internet connection.';
    } else if (errorStr.contains('TimeoutException')) {
      return 'Request timed out. Please try again.';
    } else if (errorStr.contains('401') || errorStr.contains('Unauthorized')) {
      return 'Authentication failed. Please log in again.';
    } else if (errorStr.contains('429') ||
        errorStr.contains('Too Many Requests')) {
      return 'Too many requests. Please wait a moment and try again.';
    } else if (errorStr.contains('500') ||
        errorStr.contains('Internal Server Error')) {
      return 'Server error occurred. Please try again later.';
    } else {
      return 'Something went wrong. Please try again.';
    }
  }

  // ── Clear conversation ──────────────────────────────────────────────────

  void clear() {
    state = AgentChatState(
      messages: [
        _welcomeMessage(id: 'welcome_${DateTime.now().millisecondsSinceEpoch}'),
      ],
      activeChatUid: null,
    );
  }
}

final agentChatProvider =
    StateNotifierProvider<AgentChatNotifier, AgentChatState>(
      (_) => AgentChatNotifier(),
    );

// ─────────────────────────────────────────────────────────────────────────────
// Chat history — list of all chat sessions
// ─────────────────────────────────────────────────────────────────────────────

final chatHistoryProvider = FutureProvider<List<ChatSession>>((ref) async {
  final chatService = ChatApiService();
  final sessions = await chatService.getChats();

  // Sort by updated_at descending (most recent first)
  sessions.sort((a, b) {
    if (a.updatedAt == null && b.updatedAt == null) return 0;
    if (a.updatedAt == null) return 1;
    if (b.updatedAt == null) return -1;
    return b.updatedAt!.compareTo(a.updatedAt!);
  });

  return sessions;
});

// ─────────────────────────────────────────────────────────────────────────────
// Current User Provider
// ─────────────────────────────────────────────────────────────────────────────

final currentUserProvider = FutureProvider<User?>((ref) async {
  final auth = ref.watch(authProvider);

  if (!auth.isAuthenticated) {
    return null;
  }

  try {
    final userService = UserApiService();
    return await userService.getProfile();
  } catch (e) {
    // If fetching profile fails, return null
    return null;
  }
});

// ─────────────────────────────────────────────────────────────────────────────
// Feature Providers - StateNotifier version (existing)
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
    if (isLoading) {
      return loading?.call() ?? data(this);
    }
    if (this.error != null) {
      return error?.call(this.error!, StackTrace.current) ?? data(this);
    }
    return data(this);
  }
}

class FeatureNotifier extends StateNotifier<FeatureState> {
  FeatureNotifier() : super(const FeatureState());

  final _featureService = FeatureApiService();

  Future<void> loadFeatures() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final features = await _featureService.getFeatures();
      state = state.copyWith(features: features, isLoading: false);
    } catch (e) {
      final msg = e is DioException && e.error != null
          ? e.error.toString()
          : e.toString();
      state = state.copyWith(isLoading: false, error: msg);
      rethrow;
    }
  }

  Future<void> createFeature({
    required String title,
    required String description,
    required bool isActive,
    String? imageUrl,
  }) async {
    try {
      final feature = await _featureService.createFeature(
        title: title,
        description: description,
        isActive: isActive,
        imageUrl: imageUrl,
      );
      state = state.copyWith(features: [...state.features, feature]);
    } catch (e) {
      state = state.copyWith(error: e.toString());
      rethrow;
    }
  }

  Future<void> updateFeature({
    required String id,
    String? title,
    String? description,
    bool? isActive,
    String? imageUrl,
  }) async {
    try {
      final feature = await _featureService.updateFeature(
        id: id,
        title: title,
        description: description,
        isActive: isActive,
        imageUrl: imageUrl,
      );
      state = state.copyWith(
        features: state.features.map((f) => f.id == id ? feature : f).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
      rethrow;
    }
  }

  Future<void> deleteFeature(String id) async {
    try {
      await _featureService.deleteFeature(id);
      state = state.copyWith(
        features: state.features.where((f) => f.id != id).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
      rethrow;
    }
  }
}

final featureProvider = StateNotifierProvider<FeatureNotifier, FeatureState>(
  (_) => FeatureNotifier(),
);

// ─────────────────────────────────────────────────────────────────────────────
// Feature Providers - FutureProvider versions (new)
// ─────────────────────────────────────────────────────────────────────────────

final featuresProvider = FutureProvider<List<Feature>>((ref) async {
  final featureService = FeatureApiService();
  return await featureService.getFeatures();
});

final featureByIdProvider = FutureProvider.family<Feature?, String>((
  ref,
  id,
) async {
  final featureService = FeatureApiService();
  return await featureService.getFeatureById(id);
});

// ─────────────────────────────────────────────────────────────────────────────
// Plan Providers - StateNotifier version (existing)
// ─────────────────────────────────────────────────────────────────────────────

class PlanState {
  final List<Plan> plans;
  final bool isLoading;
  final String? error;

  const PlanState({this.plans = const [], this.isLoading = false, this.error});

  PlanState copyWith({List<Plan>? plans, bool? isLoading, String? error}) =>
      PlanState(
        plans: plans ?? this.plans,
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );

  R when<R>({
    required R Function(PlanState state) data,
    R Function()? loading,
    R Function(Object error, StackTrace stackTrace)? error,
  }) {
    if (isLoading) {
      return loading?.call() ?? data(this);
    }
    if (this.error != null) {
      return error?.call(this.error!, StackTrace.current) ?? data(this);
    }
    return data(this);
  }
}

class PlanNotifier extends StateNotifier<PlanState> {
  PlanNotifier() : super(const PlanState());

  final _planService = PlanApiService();

  Future<void> loadPlans() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final plans = await _planService.getPlans();
      state = state.copyWith(plans: plans, isLoading: false);
    } catch (e) {
      final msg = e is DioException && e.error != null
          ? e.error.toString()
          : e.toString();
      state = state.copyWith(isLoading: false, error: msg);
      rethrow;
    }
  }

  Future<void> createPlan({
    required String name,
    required double price,
    required String description,
    required List<String> features,
    bool isActive = true,
  }) async {
    try {
      final plan = await _planService.createPlan(
        name: name,
        price: price,
        description: description,
        features: features,
        isActive: isActive,
      );
      state = state.copyWith(plans: [...state.plans, plan]);
    } catch (e) {
      state = state.copyWith(error: e.toString());
      rethrow;
    }
  }

  Future<void> updatePlan({
    required String id,
    String? name,
    double? price,
    String? description,
    List<String>? features,
    bool? isActive,
  }) async {
    try {
      final plan = await _planService.updatePlan(
        id: id,
        name: name,
        price: price,
        description: description,
        features: features,
        isActive: isActive,
      );
      state = state.copyWith(
        plans: state.plans.map((p) => p.id == id ? plan : p).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
      rethrow;
    }
  }

  Future<void> deletePlan(String id) async {
    try {
      await _planService.deletePlan(id);
      state = state.copyWith(
        plans: state.plans.where((p) => p.id != id).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
      rethrow;
    }
  }

  Future<void> addFeatureToPlan(String planId, String featureId) async {
    try {
      await _planService.addFeatureToPlan(planId, featureId);
      await loadPlans(); // Refresh plans to update features list
    } catch (e) {
      state = state.copyWith(error: e.toString());
      rethrow;
    }
  }

  Future<void> removeFeatureFromPlan(String planId, String featureId) async {
    try {
      await _planService.removeFeatureFromPlan(planId, featureId);
      await loadPlans(); // Refresh plans to update features list
    } catch (e) {
      state = state.copyWith(error: e.toString());
      rethrow;
    }
  }
}

final planProvider = StateNotifierProvider<PlanNotifier, PlanState>(
  (_) => PlanNotifier(),
);

// ─────────────────────────────────────────────────────────────────────────────
// Plan Providers - FutureProvider versions (new)
// ─────────────────────────────────────────────────────────────────────────────

final plansProvider = FutureProvider<List<Plan>>((ref) async {
  final planService = PlanApiService();
  return await planService.getPlans();
});

final planByIdProvider = FutureProvider.family<Plan?, String>((ref, id) async {
  final planService = PlanApiService();
  return await planService.getPlanById(id);
});

final planFeaturesProvider = FutureProvider.family<List<PlanFeature>, String>((
  ref,
  planId,
) async {
  final planService = PlanApiService();
  return await planService.getPlanFeatures(planId);
});

// ─────────────────────────────────────────────────────────────────────────────
// Title Providers - wired to real backend
// ─────────────────────────────────────────────────────────────────────────────

final discoverProvider = FutureProvider<List<Title>>((ref) async {
  final titleService = TitleApiService();
  return await titleService.discover();
});

final searchProvider = FutureProvider<List<Title>>((ref) async {
  final titleService = TitleApiService();
  return await titleService.search(query: ref.watch(searchQueryProvider) ?? '');
});

final searchQueryProvider = StateProvider<String?>((_) => null);
