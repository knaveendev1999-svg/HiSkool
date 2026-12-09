import 'package:flutter/foundation.dart';

import '../models/notice_model.dart';
import '../services/api_service.dart';

/// Represents the three UI states for fetching school notices.
enum NoticeLoadState {
  loading,
  success,
  error,
}

/// Manages REST API notice fetching and loading/success/error states.
class NoticeProvider extends ChangeNotifier {
  final ApiService _apiService;

  NoticeLoadState _state = NoticeLoadState.loading;
  List<NoticeModel> _notices = const <NoticeModel>[];
  String _errorMessage = '';

  NoticeProvider({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  /// Current fetch state (loading, success, or error).
  NoticeLoadState get state => _state;

  /// List of fetched notices when [state] is [NoticeLoadState.success].
  List<NoticeModel> get notices => List.unmodifiable(_notices);

  /// User-friendly error message when [state] is [NoticeLoadState.error].
  String get errorMessage => _errorMessage;

  /// Fetches notices from the REST API and updates UI state accordingly.
  Future<void> fetchNotices() async {
    _state = NoticeLoadState.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      final List<NoticeModel> fetched = await _apiService.fetchNotices();
      _notices = fetched;
      _state = NoticeLoadState.success;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _state = NoticeLoadState.error;
    } catch (_) {
      _errorMessage = 'Failed to load notices. Please try again.';
      _state = NoticeLoadState.error;
    }

    notifyListeners();
  }

  /// Retries fetching notices after an error.
  Future<void> retry() => fetchNotices();

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}
