import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:student/models/notice_model.dart';
import 'package:student/services/notice_service.dart';

/// Manages the fetched school notices / circulars state via [ChangeNotifier].
class NoticeProvider extends ChangeNotifier {
  NoticeProvider({
    NoticeService? service,
    List<NoticeModel>? initialNotices,
  }) : _service = service ?? NoticeService(),
       _notices = List<NoticeModel>.from(initialNotices ?? const <NoticeModel>[]),
       _hasLoaded = initialNotices != null;

  final NoticeService _service;
  final List<NoticeModel> _notices;
  bool _isLoading = false;
  String? _errorMessage;
  bool _hasLoaded;

  /// Unmodifiable list of loaded school notices.
  UnmodifiableListView<NoticeModel> get notices =>
      UnmodifiableListView<NoticeModel>(_notices);

  /// Whether a network request is currently in progress.
  bool get isLoading => _isLoading;

  /// Error message from the most recent failed fetch, if any.
  String? get errorMessage => _errorMessage;

  /// Whether notices have been loaded at least once.
  bool get hasLoaded => _hasLoaded;

  /// Loads notices from [NoticeService], skipping if already loaded unless [forceRefresh] is true.
  Future<void> loadNotices({bool forceRefresh = false}) async {
    if (_isLoading) return;
    if (!forceRefresh && _hasLoaded && _errorMessage == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final fetched = await _service.fetchNotices();
      _notices
        ..clear()
        ..addAll(fetched);
      _hasLoaded = true;
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Forces a fresh fetch of notices from the remote endpoint.
  Future<void> refreshNotices() => loadNotices(forceRefresh: true);
}
