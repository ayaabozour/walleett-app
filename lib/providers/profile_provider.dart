import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:walleett_app/models/user_model.dart';
import 'package:walleett_app/providers/base_provider.dart';

class ProfileProvider extends BaseProvider {
  UserModel? user;

  Future<void> getProfile() async {
    setBusy(true);
    try {
      final response = await api.get("/vendor/me");
      if (response.statusCode == 200) {
        user = UserModel.fromJson(json.decode(response.body)['data']);
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching profile: $e");
      }
    } finally {
      setBusy(false);
      notifyListeners();
    }
  }
}
