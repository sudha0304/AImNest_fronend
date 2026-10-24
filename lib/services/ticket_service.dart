import 'auth/token_storage.dart';
import '../models/ticket_model.dart';
import 'api/api_client.dart';

class TicketService {
  TicketService._();

  static final TicketService instance = TicketService._();

  final ApiClient _apiClient = ApiClient();
  final TokenStorage _tokenStorage = TokenStorage();

  List<LearningTicket> _tickets = [];
  bool _hasLoadedTickets = false;

  List<LearningTicket> get cachedTickets => List.unmodifiable(_tickets);

  Future<String> _requireAccessToken() async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.trim().isEmpty) {
      throw Exception('Please log in to view your tickets.');
    }

    return token;
  }

  Future<List<LearningTicket>> getAllTickets({bool forceRefresh = true}) async {
    if (!forceRefresh && _hasLoadedTickets) {
      return List.unmodifiable(_tickets);
    }

    final token = await _requireAccessToken();
    final response = await _apiClient.getTickets(accessToken: token);

    _checkResponse(response, 'Unable to load tickets');

    final dynamic data = response['data'];

    if (data is! List) {
      throw Exception('Invalid tickets response from server.');
    }

    _tickets = data
        .whereType<Map>()
        .map((item) => LearningTicket.fromJson(Map<String, dynamic>.from(item)))
        .where((ticket) => ticket.id.isNotEmpty)
        .toList();

    _hasLoadedTickets = true;

    return List.unmodifiable(_tickets);
  }

  Future<LearningTicket?> getTicketById(String id) async {
    final normalizedId = id.trim();

    if (normalizedId.isEmpty) return null;

    final token = await _requireAccessToken();

    final response = await _apiClient.getTicket(
      ticketId: normalizedId,
      accessToken: token,
    );

    _checkResponse(response, 'Unable to load ticket');

    final dynamic data = response['data'];

    if (data is! Map) {
      throw Exception('Invalid ticket response from server.');
    }

    final ticket = LearningTicket.fromJson(Map<String, dynamic>.from(data));

    _replaceCachedTicket(ticket);

    return ticket;
  }

  Future<List<LearningTicket>> getTicketsByCategory(String category) async {
    final tickets = await getAllTickets();

    final normalized = category.trim().toLowerCase();

    if (normalized.isEmpty || normalized == 'all') {
      return tickets;
    }

    return tickets
        .where((ticket) => ticket.category.trim().toLowerCase() == normalized)
        .toList();
  }

  Future<List<LearningTicket>> searchTickets(String query) async {
    final tickets = await getAllTickets();

    final search = query.trim().toLowerCase();

    if (search.isEmpty) return tickets;

    return tickets.where((ticket) {
      return ticket.id.toLowerCase().contains(search) ||
          ticket.title.toLowerCase().contains(search) ||
          ticket.category.toLowerCase().contains(search) ||
          ticket.subcategory.toLowerCase().contains(search) ||
          ticket.description.toLowerCase().contains(search) ||
          ticket.status.toLowerCase().contains(search) ||
          ticket.priority.toLowerCase().contains(search);
    }).toList();
  }

  Future<List<String>> getCategories() async {
    final tickets = await getAllTickets();

    final categories = tickets
        .map((ticket) => ticket.category.trim())
        .where((category) => category.isNotEmpty)
        .toSet()
        .toList();

    categories.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    return categories;
  }

  Future<LearningTicket> updateTicketProgress({
    required String ticketId,
    required int progress,
  }) async {
    final normalizedProgress = progress.clamp(0, 100);
    final token = await _requireAccessToken();

    final current = _tickets.where((ticket) => ticket.id == ticketId);

    final existing = current.isEmpty ? null : current.first;

    final newStatus = normalizedProgress >= 100
        ? 'completed'
        : normalizedProgress > 0
        ? 'in_progress'
        : 'open';

    final response = await _apiClient.updateTicket(
      ticketId: ticketId,
      accessToken: token,
      progress: normalizedProgress,
      status: newStatus,
    );

    _checkResponse(response, 'Unable to update ticket progress');

    final dynamic data = response['data'];

    final LearningTicket updated;

    if (data is Map && data['id'] != null) {
      updated = LearningTicket.fromJson(Map<String, dynamic>.from(data));
    } else if (existing != null) {
      // Some APIs return a success message instead of the updated record.
      updated = existing.copyWith(
        progressValue: normalizedProgress,
        status: newStatus,
      );
    } else {
      // Fetch the persisted ticket if the API did not return its record.
      final fetched = await getTicketById(ticketId);

      if (fetched == null) {
        throw Exception('Updated ticket could not be reloaded.');
      }

      return fetched;
    }

    _replaceCachedTicket(updated);

    return updated;
  }

  Future<LearningTicket> updateTicketStatus({
    required String ticketId,
    required String status,
  }) async {
    final token = await _requireAccessToken();

    final response = await _apiClient.updateTicket(
      ticketId: ticketId,
      accessToken: token,
      status: status,
    );

    _checkResponse(response, 'Unable to update ticket status');

    final dynamic data = response['data'];

    final existingTickets = _tickets.where((ticket) => ticket.id == ticketId);

    final existing = existingTickets.isEmpty ? null : existingTickets.first;

    final LearningTicket updated;

    if (data is Map && data['id'] != null) {
      updated = LearningTicket.fromJson(Map<String, dynamic>.from(data));
    } else if (existing != null) {
      updated = existing.copyWith(status: status);
    } else {
      final fetched = await getTicketById(ticketId);

      if (fetched == null) {
        throw Exception('Updated ticket could not be reloaded.');
      }

      return fetched;
    }

    _replaceCachedTicket(updated);

    return updated;
  }

  Future<int> getCompletedTicketsCount() async {
    final tickets = await getAllTickets();
    return tickets.where((ticket) => ticket.isCompleted).length;
  }

  Future<int> getTotalTicketsCount() async {
    final tickets = await getAllTickets();
    return tickets.length;
  }

  Future<int> getOverallProgress() async {
    final tickets = await getAllTickets();

    if (tickets.isEmpty) return 0;

    final total = tickets.fold<int>(
      0,
      (sum, ticket) => sum + ticket.progressPercentage,
    );

    return (total / tickets.length).round();
  }

  void clearCache() {
    _tickets = [];
    _hasLoadedTickets = false;
  }

  void _replaceCachedTicket(LearningTicket ticket) {
    final index = _tickets.indexWhere((item) => item.id == ticket.id);

    if (index == -1) {
      _tickets.insert(0, ticket);
    } else {
      _tickets[index] = ticket;
    }

    _hasLoadedTickets = true;
  }

  void _checkResponse(Map<String, dynamic> response, String fallbackMessage) {
    final statusCode = response['statusCode'] as int? ?? 0;

    if (statusCode < 200 || statusCode >= 300) {
      final dynamic data = response['data'];

      final message = data is Map ? data['detail'] ?? data['message'] : null;

      throw Exception(
        message?.toString() ?? '$fallbackMessage (HTTP $statusCode)',
      );
    }
  }
}
