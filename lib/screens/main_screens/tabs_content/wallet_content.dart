import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:walleett_app/helpers/consts.dart';
import 'package:walleett_app/helpers/functions_helper.dart';
import 'package:walleett_app/models/wallet_model.dart';
import 'package:walleett_app/providers/auth_provider.dart';
import 'package:walleett_app/providers/wallet_provider.dart';
import 'package:walleett_app/widgets/cards/transaction_item.dart';
import 'package:walleett_app/widgets/statics/shimmer_widget.dart';

class WalletContent extends StatefulWidget {
  const WalletContent({super.key});

  @override
  State<WalletContent> createState() => _WalletContentState();
}

class _WalletContentState extends State<WalletContent> {
  final ScrollController controller = ScrollController();

  @override
  void initState() {
    super.initState();
    initData();
    scrollListener();
  }

  void initData() {
    context.read<AuthProvider>().getWallet();
    context.read<WalletProvider>().fetchPage(refresh: true);
  }

  void scrollListener() {
    final provider = context.read<WalletProvider>();
    controller.addListener(() {
      if (controller.position.pixels >=
              controller.position.maxScrollExtent - 200 &&
          provider.canLoadMore &&
          !provider.hasMorePages) {
        provider.fetchPage();
      }
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final walletProvider = context.watch<WalletProvider>();
    final authProvider = context.watch<AuthProvider>();

    return SafeArea(
      child: Column(
        children: [
          AnimatedSwitcher(
            duration: 300.ms,
            child: authProvider.busy || authProvider.walletModel == null
                ? SizedBox(
                    height: getSize(context).height * 0.24,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: ShimmerWidget(),
                    ),
                  )
                : DigitalCard(walletModel: authProvider.walletModel!),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.topLeft,
              child: Text(
                "Transactions",
                style: labelMedium.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await walletProvider.fetchPage(refresh: true);
              },
              child: ListView.separated(
                controller: controller,
                itemCount: walletProvider.busy
                    ? 5
                    : walletProvider.items.length +
                          (walletProvider.canLoadMore ? 1 : 0),
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  if (walletProvider.busy) {
                    return Padding(
                      padding: EdgeInsets.all(8.0),
                      child: SizedBox(
                        height: getSize(context).height * 0.1,
                        child: ShimmerWidget(),
                      ),
                    );
                  }

                  if (index == walletProvider.items.length) {
                    return const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  return TransactionItem(
                    transactionModel: walletProvider.items[index],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DigitalCard extends StatelessWidget {
  const DigitalCard({super.key, required this.walletModel});
  final WalletModel walletModel;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [primaryColor, Color(0xFF2d6974)],
            begin: Alignment.bottomRight,
            end: Alignment.topLeft,
          ),

          borderRadius: BorderRadius.circular(16),
        ),

        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset(
                    "assets/chip.png",
                    width: getSize(context).width * 0.15,
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      walletModel.name,
                      style: labelMedium.copyWith(color: whiteColor),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 70),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    DateTime.now()
                        .add(Duration(days: 365))
                        .toString()
                        .substring(2, 7)
                        .replaceAll("-", "/"),
                    style: labelMedium.copyWith(color: whiteColor),
                  ),

                  Text(
                    "${walletModel.balance} LYD",
                    style: labelMedium.copyWith(color: whiteColor),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
