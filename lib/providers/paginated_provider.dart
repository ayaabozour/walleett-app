import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:walleett_app/providers/base_provider.dart';

abstract class PaginatedProvider<T> extends BaseProvider {
  final List<T> items = [];
  int currentPage = 1;
  int lastPage = 1;
  bool hasMorePages = false;

  bool get canLoadMore => currentPage < lastPage;
  String get endpoint;

  T fromJson(Map<String, dynamic> json);

  Future<void> fetchPage({bool refresh = false}) async {
    if (hasMorePages) return;

    if (refresh) {
      currentPage = 1;
      lastPage = 1;
      items.clear();
    }

    hasMorePages = true;
    setBusy(true);

    try {
      final response = await api.get("$endpoint?page=$currentPage");
      final decoded = json.decode(response.body);

      final List data = decoded['data'] ?? [];
      currentPage = decoded['current_page'] ?? currentPage;
      lastPage = decoded['last_page'] ?? lastPage;

      items.addAll(data.map((e) => fromJson(e)));
      currentPage++;
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching paginated data: $e");
      }
    } finally {
      hasMorePages = false;
      setBusy(false);
      notifyListeners();
    }
  }
}
