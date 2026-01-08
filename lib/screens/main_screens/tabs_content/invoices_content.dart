import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:walleett_app/helpers/consts.dart';
import 'package:walleett_app/helpers/functions_helper.dart';
import 'package:walleett_app/models/invoice_model.dart';
import 'package:walleett_app/providers/invoices_provider.dart';
import 'package:walleett_app/screens/main_screens/tabs_content/invoice_details_screen.dart';
import 'package:walleett_app/widgets/statics/shimmer_widget.dart';

class InvoicesContent extends StatefulWidget {
  const InvoicesContent({super.key});

  @override
  State<InvoicesContent> createState() => _InvoicesContentState();
}

class _InvoicesContentState extends State<InvoicesContent> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final provider = context.read<InvoicesProvider>();
    provider.fetchPage(refresh: true);

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          provider.canLoadMore &&
          !provider.hasMorePages) {
        provider.fetchPage();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    await context.read<InvoicesProvider>().fetchPage(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InvoicesProvider>();

    return RefreshIndicator(
      onRefresh: _refresh,
      child: provider.items.isEmpty && provider.busy
          ? ListView.builder(
              itemCount: 10,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: SizedBox(
                  height: getSize(context).height * 0.12,
                  child: const ShimmerWidget(),
                ),
              ),
            )
          : ListView.separated(
              controller: _scrollController,
              itemCount: provider.items.length + (provider.canLoadMore ? 1 : 0),
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                if (index == provider.items.length) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final invoice = provider.items[index];
                return AnimatedSwitcher(
                  duration: 300.milliseconds,
                  child: InvoiceCard(
                    invoiceModel: invoice,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => InvoiceDetailsScreen(
                            invoiceId: invoice.id.toString(),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}

class InvoiceCard extends StatelessWidget {
  const InvoiceCard({
    super.key,
    required this.invoiceModel,
    required this.onTap,
  });
  final InvoiceModel invoiceModel;
  final Function() onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          onTap();
        },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                offset: Offset(1, 2),
                blurRadius: 7,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      invoiceModel.createdAt
                          .toIso8601String()
                          .substring(0, 10)
                          .replaceAll("-", "/"),
                      style: labelSmall.copyWith(color: Colors.grey),
                    ),
                    Text(invoiceModel.family.name, style: labelSmall),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      invoiceModel.invoiceNumber,
                      style: labelSmall.copyWith(color: Colors.grey),
                    ),
                    Text(
                      "${invoiceModel.amount} LYD",
                      style: labelMedium.copyWith(color: greenColor),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
