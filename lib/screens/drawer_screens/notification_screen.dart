import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:walleett_app/helpers/functions_helper.dart';
import 'package:walleett_app/providers/notification_provider.dart';
import 'package:walleett_app/widgets/cards/notification_item.dart';
import 'package:walleett_app/widgets/dialogs/notification_details_sheet.dart';
import 'package:walleett_app/widgets/statics/shimmer_widget.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final provider = context.read<NotificationProvider>();
    provider.fetchPage(refresh: true);

    scrollController.addListener(() {
      if (scrollController.position.pixels >=
              scrollController.position.maxScrollExtent - 200 &&
          provider.canLoadMore &&
          !provider.hasMorePages) {
        provider.fetchPage();
      }
    });
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    await context.read<NotificationProvider>().fetchPage(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final notificationProvider = context.watch<NotificationProvider>();

    return Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text("Notifications")),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: ListView.separated(
            controller: scrollController,
            itemCount: notificationProvider.busy
                ? 5
                : notificationProvider.items.length +
                      (notificationProvider.canLoadMore ? 1 : 0),
            separatorBuilder: (_, __) => const SizedBox(height: 15),
            itemBuilder: (context, index) {
              if (notificationProvider.busy) {
                return Padding(
                  padding: EdgeInsets.all(8),
                  child: SizedBox(
                    height: getSize(context).height * 0.1,
                    child: ShimmerWidget(),
                  ),
                );
              }

              if (index == notificationProvider.items.length) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              return NotificationItem(
                notificationModel: notificationProvider.items[index],
                onTap: () {
                  notificationProvider.markAsRead(
                    notificationProvider.items[index],
                  );
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => NotificationDetailsSheet(
                      title: notificationProvider.items[index].title,
                      message: notificationProvider.items[index].message,
                      date: notificationProvider.items[index].createdAt,
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
