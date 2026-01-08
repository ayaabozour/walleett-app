import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:walleett_app/helpers/consts.dart';
import 'package:walleett_app/helpers/functions_helper.dart';
import 'package:walleett_app/models/invoice_model.dart';
import 'package:walleett_app/providers/invoices_provider.dart';
import 'package:walleett_app/widgets/statics/shimmer_widget.dart';

class InvoiceDetailsScreen extends StatefulWidget {
  final String invoiceId;

  const InvoiceDetailsScreen({super.key, required this.invoiceId});

  @override
  State<InvoiceDetailsScreen> createState() => _InvoiceDetailsScreenState();
}

class _InvoiceDetailsScreenState extends State<InvoiceDetailsScreen> {
  InvoiceModel? invoice;
  bool loading = true;
  bool error = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchInvoice());
  }

  Future<void> _fetchInvoice() async {
    final provider = context.read<InvoicesProvider>();
    final result = await provider.getInvoice(widget.invoiceId);

    if (!mounted) return;

    setState(() {
      invoice = result;
      loading = false;
      error = result == null;
    });
  }

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'wait_for_approve':
      case 'pending':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  Widget infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: labelSmall.copyWith(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: labelMedium.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget statusRow(String status) {
    final color = statusColor(status);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              "Status",
              style: labelSmall.copyWith(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  status.replaceAll("_", " ").toUpperCase(),
                  style: labelMedium.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget sectionCard({required String title, required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: labelMedium.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(
          invoice?.invoiceNumber ?? "Invoice Details",
          style: labelMedium.copyWith(fontSize: 16),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0.5,
        foregroundColor: Colors.black,
      ),
      body: loading
          ? const ShimmerWidget()
          : error || invoice == null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Failed to load invoice"),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        loading = true;
                        error = false;
                      });
                      _fetchInvoice();
                    },
                    child: const Text("Retry"),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  sectionCard(
                    title: "Invoice Information",
                    child: Column(
                      children: [
                        infoRow("Invoice No", invoice!.invoiceNumber),
                        infoRow("Amount", "${invoice!.amount} LYD"),
                        statusRow(invoice!.status),
                        const Divider(height: 20),
                        infoRow(
                          "Created",
                          invoice!.createdAt
                              .toIso8601String()
                              .substring(0, 10)
                              .replaceAll("-", "/"),
                        ),
                        infoRow(
                          "Updated",
                          invoice!.updatedAt
                              .toIso8601String()
                              .substring(0, 10)
                              .replaceAll("-", "/"),
                        ),
                      ],
                    ),
                  ),
                  sectionCard(
                    title: "Family Information",
                    child: Column(
                      children: [
                        infoRow("Family Name", invoice!.family.name),
                        infoRow("Head", invoice!.family.headOfFamily),
                        infoRow("Phone", invoice!.family.phone),
                        infoRow(
                          "Members",
                          invoice!.family.membersCount.toString(),
                        ),
                      ],
                    ),
                  ),
                  sectionCard(
                    title: "Wallet Information",
                    child: Column(
                      children: [
                        infoRow("Balance", "${invoice!.wallet.balance} LYD"),
                        infoRow("Serial No", invoice!.wallet.serialNumber),
                        infoRow(
                          "Expiry",
                          invoice!.wallet.expiryDate
                              .toIso8601String()
                              .substring(0, 10)
                              .replaceAll("-", "/"),
                        ),
                        infoRow(
                          "Notes",
                          invoice!.wallet.notes.isEmpty
                              ? "N/A"
                              : invoice!.wallet.notes,
                        ),
                      ],
                    ),
                  ),
                  if (invoice!.image.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          invoice!.image,
                          height: getSize(context).height * 0.25,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              height: getSize(context).height * 0.25,
                              color: Colors.grey.shade200,
                              alignment: Alignment.center,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            );
                          },
                          errorBuilder: (_, __, ___) {
                            return Container(
                              height: getSize(context).height * 0.1,
                              width: double.infinity,
                              color: Colors.grey.shade300,
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.broken_image,
                                color: Colors.grey.shade600,
                                size: 40,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
    );
  }
}
