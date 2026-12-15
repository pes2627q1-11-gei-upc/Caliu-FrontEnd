import 'chat_filters.dart';
import 'chat_plan.dart';
import 'event.dart';

enum ChatRole { user, assistant }

enum ChatMessageStatus { sent, failed }

/// A chat message (H.U #11). Immutable: the controller creates copies.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    this.events = const [],
    this.filters,
    this.plan,
    this.status = ChatMessageStatus.sent,
    this.retryOf,
  });

  final String id;
  final ChatRole role;
  final String text;

  /// Event cards to show under the answer (task #134).
  final List<Event> events;

  /// Interpreted filters to show under the answer (task #138).
  final ChatFilters? filters;

  /// Itinerary to show with the steps widget (task #141).
  final ChatPlan? plan;
  final ChatMessageStatus status;

  /// Alternative answer (task #144): the assistant could not answer and
  /// the backend sent a fixed text. Stores the id of the user's message
  /// that can be sent again; null in a normal answer.
  final String? retryOf;

  bool get isFallback => retryOf != null;

  bool get isUser => role == ChatRole.user;
  bool get failed => status == ChatMessageStatus.failed;

  ChatMessage copyWith({ChatMessageStatus? status}) => ChatMessage(
    id: id,
    role: role,
    text: text,
    events: events,
    filters: filters,
    plan: plan,
    status: status ?? this.status,
    retryOf: retryOf,
  );
}
