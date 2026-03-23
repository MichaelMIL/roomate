import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../data/mock_users.dart';
import '../models/app_notification.dart';
import '../models/chat_models.dart';
import '../models/user_model.dart';

const _kUser = 'roommates_current_user';
const _kLoggedIn = 'roommates_logged_in';
const _kOnboarding = 'roommates_onboarding_done';
const _kProfileReady = 'roommates_profile_ready';

class SessionState {
  const SessionState({
    required this.loggedIn,
    required this.onboardingComplete,
    required this.profileSetupComplete,
    required this.currentUser,
  });

  final bool loggedIn;
  final bool onboardingComplete;
  final bool profileSetupComplete;
  final RoommateUser? currentUser;

  SessionState copyWith({
    bool? loggedIn,
    bool? onboardingComplete,
    bool? profileSetupComplete,
    RoommateUser? currentUser,
  }) {
    return SessionState(
      loggedIn: loggedIn ?? this.loggedIn,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      profileSetupComplete: profileSetupComplete ?? this.profileSetupComplete,
      currentUser: currentUser ?? this.currentUser,
    );
  }
}

class DiscoverState {
  const DiscoverState({
    required this.compatibilityByUserId,
    required this.likedIds,
    required this.passedIds,
    required this.bookmarkedIds,
    required this.usersWhoLikedMe,
    required this.matchIds,
    required this.blockedIds,
  });

  final Map<String, int> compatibilityByUserId;
  final Set<String> likedIds;
  final Set<String> passedIds;
  final Set<String> bookmarkedIds;
  final Set<String> usersWhoLikedMe;
  final List<String> matchIds;
  final Set<String> blockedIds;

  DiscoverState copyWith({
    Map<String, int>? compatibilityByUserId,
    Set<String>? likedIds,
    Set<String>? passedIds,
    Set<String>? bookmarkedIds,
    Set<String>? usersWhoLikedMe,
    List<String>? matchIds,
    Set<String>? blockedIds,
  }) {
    return DiscoverState(
      compatibilityByUserId:
          compatibilityByUserId ?? Map<String, int>.from(this.compatibilityByUserId),
      likedIds: likedIds ?? Set<String>.from(this.likedIds),
      passedIds: passedIds ?? Set<String>.from(this.passedIds),
      bookmarkedIds: bookmarkedIds ?? Set<String>.from(this.bookmarkedIds),
      usersWhoLikedMe: usersWhoLikedMe ?? Set<String>.from(this.usersWhoLikedMe),
      matchIds: matchIds ?? List<String>.from(this.matchIds),
      blockedIds: blockedIds ?? Set<String>.from(this.blockedIds),
    );
  }
}

class ChatState {
  const ChatState({
    required this.threads,
    required this.messagesByThreadId,
  });

  final Map<String, ChatThread> threads;
  final Map<String, List<ChatMessage>> messagesByThreadId;

  ChatState copyWith({
    Map<String, ChatThread>? threads,
    Map<String, List<ChatMessage>>? messagesByThreadId,
  }) {
    return ChatState(
      threads: threads ?? Map<String, ChatThread>.from(this.threads),
      messagesByThreadId:
          messagesByThreadId ?? Map<String, List<ChatMessage>>.from(this.messagesByThreadId),
    );
  }
}

class AppState {
  const AppState({
    required this.session,
    required this.discover,
    required this.chat,
    required this.notifications,
  });

  final SessionState session;
  final DiscoverState discover;
  final ChatState chat;
  final List<AppNotificationItem> notifications;

  AppState copyWith({
    SessionState? session,
    DiscoverState? discover,
    ChatState? chat,
    List<AppNotificationItem>? notifications,
  }) {
    return AppState(
      session: session ?? this.session,
      discover: discover ?? this.discover,
      chat: chat ?? this.chat,
      notifications: notifications ?? List<AppNotificationItem>.from(this.notifications),
    );
  }
}

class AppNotifier extends Notifier<AppState> {
  final Random _rng = Random();

  @override
  AppState build() {
    return AppState(
      session: const SessionState(
        loggedIn: false,
        onboardingComplete: false,
        profileSetupComplete: false,
        currentUser: null,
      ),
      discover: _initialDiscover(),
      chat: const ChatState(threads: {}, messagesByThreadId: {}),
      notifications: const [],
    );
  }

  DiscoverState _initialDiscover() {
    final salt = Random().nextInt(1 << 30);
    final compat = <String, int>{};
    for (final u in kMockUsers) {
      compat[u.id] = (u.id.hashCode * 17 + salt).abs() % 101;
    }
    final others = kMockUsers.map((e) => e.id).toList()..shuffle(_rng);
    final whoLiked = others.take(6).toSet();
    return DiscoverState(
      compatibilityByUserId: compat,
      likedIds: {},
      passedIds: {},
      bookmarkedIds: {},
      usersWhoLikedMe: whoLiked,
      matchIds: [],
      blockedIds: {},
    );
  }

  Future<void> loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final loggedIn = prefs.getBool(_kLoggedIn) ?? false;
    final onboarding = prefs.getBool(_kOnboarding) ?? false;
    final profileReady = prefs.getBool(_kProfileReady) ?? false;
    final userJson = prefs.getString(_kUser);
    RoommateUser? user;
    if (userJson != null) {
      try {
        user = RoommateUser.fromJson(
          jsonDecode(userJson) as Map<String, dynamic>,
        );
      } catch (_) {}
    }
    state = state.copyWith(
      session: SessionState(
        loggedIn: loggedIn,
        onboardingComplete: onboarding,
        profileSetupComplete: profileReady,
        currentUser: user,
      ),
    );
  }

  Future<void> _persistSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kLoggedIn, state.session.loggedIn);
    await prefs.setBool(_kOnboarding, state.session.onboardingComplete);
    await prefs.setBool(_kProfileReady, state.session.profileSetupComplete);
    final u = state.session.currentUser;
    if (u != null) {
      await prefs.setString(_kUser, jsonEncode(u.toJson()));
    } else {
      await prefs.remove(_kUser);
    }
  }

  Future<void> login(String username, String password) async {
    // Prototype: accept any non-empty credentials.
    if (username.trim().isEmpty || password.isEmpty) return;
    final existing = state.session.currentUser;
    if (existing != null) {
      state = state.copyWith(
        session: state.session.copyWith(loggedIn: true),
      );
    } else {
      state = state.copyWith(
        session: state.session.copyWith(
          loggedIn: true,
          currentUser: _defaultMe(name: username.trim()),
          profileSetupComplete: true,
        ),
      );
    }
    await _persistSession();
  }

  Future<void> signup(String username, String password) async {
    if (username.trim().isEmpty || password.isEmpty) return;
    state = state.copyWith(
      session: state.session.copyWith(
        loggedIn: true,
        onboardingComplete: false,
        profileSetupComplete: false,
        currentUser: null,
      ),
    );
    await _persistSession();
  }

  RoommateUser _defaultMe({String name = 'Alex'}) {
    return RoommateUser(
      id: AppConstants.currentUserId,
      name: name,
      age: 25,
      gender: Gender.preferNotToSay,
      city: 'Your city',
      photos: ['https://picsum.photos/seed/meprofile/600/800'],
      aboutMe: 'Tell roommates about your lifestyle and what you are looking for.',
      budgetMin: 700,
      budgetMax: 1200,
      occupation: 'Remote',
      smoking: Smoking.no,
      pets: Pets.okayWithPets,
      cleanliness: 7,
      cooking: 5,
      noiseLevel: 4,
    );
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(
      session: state.session.copyWith(onboardingComplete: true),
    );
    await _persistSession();
  }

  Future<void> saveProfile(RoommateUser user) async {
    state = state.copyWith(
      session: state.session.copyWith(
        currentUser: user,
        profileSetupComplete: true,
      ),
    );
    await _persistSession();
  }

  Future<void> logout() async {
    state = state.copyWith(
      session: const SessionState(
        loggedIn: false,
        onboardingComplete: false,
        profileSetupComplete: false,
        currentUser: null,
      ),
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kUser);
    await prefs.setBool(_kLoggedIn, false);
    await prefs.setBool(_kOnboarding, false);
    await prefs.setBool(_kProfileReady, false);
  }

  int compatibilityFor(String userId) =>
      state.discover.compatibilityByUserId[userId] ?? 0;

  /// All users sorted by compatibility (highest first), excluding blocked and self.
  List<RoommateUser> discoverQueue() {
    final blocked = state.discover.blockedIds;
    final me = state.session.currentUser;
    final filtered = kMockUsers
        .where((u) => !blocked.contains(u.id))
        .where((u) => me == null || u.id != me.id)
        .toList();
    filtered.sort(
      (a, b) => compatibilityFor(b.id).compareTo(compatibilityFor(a.id)),
    );
    return filtered;
  }

  /// Cards not yet swiped (left or right) this session.
  List<RoommateUser> swipeStackUsers() {
    final d = state.discover;
    return discoverQueue()
        .where((u) => !d.passedIds.contains(u.id) && !d.likedIds.contains(u.id))
        .toList();
  }

  void toggleBookmark(String userId) {
    final next = Set<String>.from(state.discover.bookmarkedIds);
    if (next.contains(userId)) {
      next.remove(userId);
    } else {
      next.add(userId);
    }
    state = state.copyWith(
      discover: state.discover.copyWith(bookmarkedIds: next),
    );
  }

  bool isBookmarked(String userId) =>
      state.discover.bookmarkedIds.contains(userId);

  /// Returns other user id if mutual match.
  String? swipeRight(String userId) {
    final liked = Set<String>.from(state.discover.likedIds)..add(userId);
    state = state.copyWith(
      discover: state.discover.copyWith(likedIds: liked),
    );

    if (state.discover.usersWhoLikedMe.contains(userId)) {
      return _createMatch(userId);
    }
    return null;
  }

  void swipeLeft(String userId) {
    final passed = Set<String>.from(state.discover.passedIds)..add(userId);
    state = state.copyWith(
      discover: state.discover.copyWith(passedIds: passed),
    );
  }

  String _createMatch(String otherUserId) {
    final matches = List<String>.from(state.discover.matchIds);
    final already = matches.contains(otherUserId);
    if (!already) {
      matches.add(otherUserId);
    }
    final threadId = 't_$otherUserId';
    final threads = Map<String, ChatThread>.from(state.chat.threads);
    final messages = Map<String, List<ChatMessage>>.from(state.chat.messagesByThreadId);

    if (!already) {
      threads[threadId] = ChatThread(
        id: threadId,
        otherUserId: otherUserId,
        lastMessagePreview: 'You matched! Say hi 👋',
        lastMessageAt: DateTime.now(),
        unreadCount: 1,
      );
      messages[threadId] = [
        ChatMessage(
          id: 'm_${threadId}_sys',
          threadId: threadId,
          senderId: otherUserId,
          text: 'Nice to match with you — looking forward to chatting!',
          sentAt: DateTime.now().subtract(const Duration(minutes: 1)),
          status: MessageStatus.read,
          isMine: false,
        ),
      ];

      final notif = AppNotificationItem(
        id: 'n_match_$otherUserId',
        kind: NotificationKind.newMatch,
        title: 'New match!',
        body: 'You and ${_userName(otherUserId)} liked each other.',
        createdAt: DateTime.now(),
        relatedUserId: otherUserId,
        threadId: threadId,
      );

      state = state.copyWith(
        discover: state.discover.copyWith(matchIds: matches),
        chat: state.chat.copyWith(threads: threads, messagesByThreadId: messages),
        notifications: [...state.notifications, notif],
      );
    } else {
      state = state.copyWith(
        discover: state.discover.copyWith(matchIds: matches),
      );
    }
    return otherUserId;
  }

  String _userName(String id) {
    if (id == AppConstants.currentUserId) return 'You';
    return kMockUsers.firstWhere((u) => u.id == id, orElse: () => kMockUsers.first).name;
  }

  RoommateUser? userById(String id) {
    if (id == AppConstants.currentUserId) return state.session.currentUser;
    try {
      return kMockUsers.firstWhere((u) => u.id == id);
    } catch (_) {
      return null;
    }
  }

  void blockUser(String userId) {
    final blocked = Set<String>.from(state.discover.blockedIds)..add(userId);
    state = state.copyWith(
      discover: state.discover.copyWith(blockedIds: blocked),
    );
  }

  void reportUser(String userId) {
    // Prototype: same as block for safety UX.
    blockUser(userId);
  }

  void clearPassHistory() {
    state = state.copyWith(
      discover: state.discover.copyWith(passedIds: <String>{}),
    );
  }

  void addMessage(ChatMessage msg) {
    final list = List<ChatMessage>.from(
      state.chat.messagesByThreadId[msg.threadId] ?? [],
    )..add(msg);
    final threads = Map<String, ChatThread>.from(state.chat.threads);
    final t = threads[msg.threadId];
    if (t != null) {
      threads[msg.threadId] = t.copyWith(
        lastMessagePreview: msg.imageUrl != null ? '📷 Photo' : msg.text,
        lastMessageAt: msg.sentAt,
        unreadCount: msg.isMine ? t.unreadCount : t.unreadCount + 1,
      );
    }
    final messages = Map<String, List<ChatMessage>>.from(state.chat.messagesByThreadId);
    messages[msg.threadId] = list;
    state = state.copyWith(chat: state.chat.copyWith(threads: threads, messagesByThreadId: messages));

    if (!msg.isMine) {
      final notif = AppNotificationItem(
        id: 'n_msg_${msg.id}',
        kind: NotificationKind.newMessage,
        title: _userName(msg.senderId),
        body: msg.text,
        createdAt: msg.sentAt,
        relatedUserId: msg.senderId,
        threadId: msg.threadId,
      );
      state = state.copyWith(notifications: [...state.notifications, notif]);
    }
  }

  void updateMessageStatus(String threadId, String messageId, MessageStatus status) {
    final list = state.chat.messagesByThreadId[threadId];
    if (list == null) return;
    final next = list
        .map((m) => m.id == messageId ? m.copyWith(status: status) : m)
        .toList();
    final messages = Map<String, List<ChatMessage>>.from(state.chat.messagesByThreadId);
    messages[threadId] = next;
    state = state.copyWith(chat: state.chat.copyWith(messagesByThreadId: messages));
  }

  void markThreadRead(String threadId) {
    final threads = Map<String, ChatThread>.from(state.chat.threads);
    final t = threads[threadId];
    if (t == null) return;
    threads[threadId] = t.copyWith(unreadCount: 0);
    state = state.copyWith(chat: state.chat.copyWith(threads: threads));
  }

  void dismissNotification(String id) {
    state = state.copyWith(
      notifications: state.notifications.where((n) => n.id != id).toList(),
    );
  }

  double profileCompleteness(RoommateUser? u) {
    if (u == null) return 0;
    var score = 0.0;
    const total = 8.0;
    if (u.photos.isNotEmpty) score++;
    if (u.aboutMe.length > 20) score++;
    if (u.city.isNotEmpty && u.city != 'Your city') score++;
    if (u.occupation != null && u.occupation!.isNotEmpty) score++;
    if (u.budgetMin != null && u.budgetMax != null) score++;
    if (u.smoking != null) score++;
    if (u.pets != null) score++;
    if (u.cleanliness != null && u.cooking != null && u.noiseLevel != null) score++;
    return (score / total).clamp(0.0, 1.0);
  }
}

final appStateProvider = NotifierProvider<AppNotifier, AppState>(AppNotifier.new);
