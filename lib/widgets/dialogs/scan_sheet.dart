import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:walleett_app/helpers/consts.dart';
import 'package:walleett_app/providers/invoices_provider.dart';
import 'package:walleett_app/screens/handling_screens/qr_scanner.dart';
import 'package:walleett_app/widgets/cickables/main_button.dart';
import 'package:walleett_app/widgets/dialogs/card_balance_sheet.dart';
import 'package:walleett_app/widgets/dialogs/flush_bar.dart';
import 'package:walleett_app/widgets/dialogs/place_invoice_sheet.dart';

class ScanSheet extends StatelessWidget {
  const ScanSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedPadding(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min, 
            children: [
              Row(
                children: [
                  Text("Operations", style: labelMedium),
                ],
              ),
              const SizedBox(height: 16),

              MainButton(
                horizontalPadding: 0,
                title: "Show Card",
                onTap: () => showCard(context),
              ),

              MainButton(
                horizontalPadding: 0,
                title: "Place Invoice",
                onTap: () => placeInvoice(context),
              ),
            ],
          ),
        ),
      ),
    );
  }


  Future<void> showCard(BuildContext context) async {
    final scannedValue = await Navigator.push(
      context,
      CupertinoPageRoute(builder: (_) => QrScanner()),
    );

    if (scannedValue == null || !context.mounted) return;

    final result =
        await Provider.of<InvoicesProvider>(context, listen: false)
            .validateCard({
      "uuid": scannedValue,
      "amount": "1000",
    });

    if (!context.mounted) return;

    if (result.first) {
      Navigator.pop(context); 

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        builder: (_) => CardBalanceSheet(
          uuid: scannedValue,
          balance: result.last.toString(),
        ),
      );
    } else {
      showCustomFlushBar(context, "Failed", result.last, false);
    }
  }

  Future<void> placeInvoice(BuildContext context) async {
    final scannedValue = await Navigator.push(
      context,
      CupertinoPageRoute(builder: (_) => QrScanner()),
    );

    if (scannedValue == null || !context.mounted) return;

    Navigator.pop(context); 

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PlaceInvoiceSheet(cardUid: scannedValue),
    );
  }
}
