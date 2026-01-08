import 'dart:convert';
import 'package:walleett_app/models/transaction_model.dart';
import 'package:walleett_app/providers/paginated_provider.dart';

class WalletProvider extends PaginatedProvider<TransactionModel> {
  List<TransactionModel> transactions = [];

  Future<void> getTransactions() async {
    setBusy(true);
    try {
      final response = await api.get("/vendor/transactions");

      if (response.statusCode == 200) {
        transactions = List<TransactionModel>.from(
          json
              .decode(response.body)['data']
              .map((e) => TransactionModel.fromJson(e)),
        );
      } else {
        transactions = [];
      }
    } catch (e) {
      transactions = [];
    } finally {
      setBusy(false);
    }
  }

  @override
  String get endpoint => "/vendor/transactions";

  @override
  TransactionModel fromJson(Map<String, dynamic> json) {
    return TransactionModel.fromJson(json);
  }
}
