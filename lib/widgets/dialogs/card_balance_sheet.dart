import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:walleett_app/helpers/consts.dart';
import 'package:walleett_app/helpers/functions_helper.dart';

class CardBalanceSheet extends StatelessWidget {
  const CardBalanceSheet({
    super.key,
    required this.uuid,
    required this.balance,
  });
  final String uuid;
  final String balance;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: getSize(context).width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(height: 24),
          QrImageView(
            data: uuid,
            version: QrVersions.auto,
            size: getSize(context).width * 0.66,
          ),

          Text(uuid, style: labelMedium),
          Text(
            "Balance : $balance LYD",
            style: displayMedium.copyWith(color: greenColor),
          ),
          SizedBox(height: 24),
        ],
      ),
    );
  }
}
