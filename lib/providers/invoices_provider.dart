import 'dart:convert';
import 'package:walleett_app/models/invoice_model.dart';
import 'package:walleett_app/providers/paginated_provider.dart';

class InvoicesProvider extends PaginatedProvider<InvoiceModel> {
  Future<List<dynamic>> validateCard(Map body) async {
    setBusy(true);
    try {
      final response = await api.post("/vendor/wallets/validate", body);
      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        return [true, data['balance']];
      } else {
        final message = json.decode(response.body)['message'] ?? "Invalid card";
        return [false, message];
      }
    } catch (e) {
      return [false, "Error: $e"];
    } finally {
      setBusy(false);
    }
  }

  Future<List<dynamic>> placeInvoice(Map body) async {
    setBusy(true);
    try {
      final response = await api.post("/vendor/invoices", body);
      if (response.statusCode == 201) {
        await fetchPage(refresh: true);
        return [true, "Invoice Added Successfully"];
      } else {
        final message =
            json.decode(response.body)["message"] ?? "Failed to add invoice";
        return [false, message];
      }
    } catch (e) {
      return [false, "Error: $e"];
    } finally {
      setBusy(false);
    }
  }

  Future<InvoiceModel?> getInvoice(String id) async {
    setBusy(true);
    try {
      final response = await api.get("/vendor/invoices/$id");
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return InvoiceModel.fromJson(data);
      }
    } catch (_) {
    } finally {
      setBusy(false);
    }
    return null;
  }

  @override
  String get endpoint => "/vendor/invoices";

  @override
  InvoiceModel fromJson(Map<String, dynamic> json) =>
      InvoiceModel.fromJson(json);
}
