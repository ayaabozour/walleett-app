import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:walleett_app/helpers/consts.dart';
import 'package:walleett_app/helpers/functions_helper.dart';
import 'package:walleett_app/providers/invoices_provider.dart';
import 'package:walleett_app/widgets/cickables/main_button.dart';
import 'package:walleett_app/widgets/dialogs/flush_bar.dart';
import 'package:walleett_app/widgets/inputs/text_field_widget.dart';
import 'package:walleett_app/widgets/statics/shimmer_widget.dart';

class PlaceInvoiceSheet extends StatefulWidget {
  const PlaceInvoiceSheet({super.key, required this.cardUid});
  final String cardUid;

  @override
  State<PlaceInvoiceSheet> createState() => _PlaceInvoiceSheetState();
}

class _PlaceInvoiceSheetState extends State<PlaceInvoiceSheet> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return Consumer<InvoicesProvider>(
      builder: (context, invoicesConsumer, _) {
        return AnimatedPadding(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.only(bottom: 16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(height: 30),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text("Add Invoice", style: displaySmall),
                      ),

                      TextFieldWidget(
                        label: "Amount",
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return "Amount is Required";
                          }
                          if (int.parse(v) <= 0) {
                            return "Amount must be positive value";
                          }
                          return null;
                        },
                      ),

                      TextFieldWidget(
                        label: "Description",
                        controller: descriptionController,
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return "Description is Required";
                          }
                          return null;
                        },
                      ),

                      ImageInput(
                        imgUrl: imageUrl,
                        onTap: () async {
                          final pickedFile = await ImagePicker().pickImage(
                            source: ImageSource.gallery,
                          );

                          if (pickedFile == null) return;

                          final uploadResponse = await invoicesConsumer.api
                              .upload(File(pickedFile.path));

                          if (!context.mounted) return;

                          if (uploadResponse.statusCode != 200) {
                            showCustomFlushBar(
                              context,
                              "Upload Failed",
                              "Please try again.",
                              false,
                            );
                          } else {
                            setState(() {
                              imageUrl = json.decode(
                                uploadResponse.body,
                              )["full_path"];
                            });
                          }
                        },
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: MainButton(
                          busy: invoicesConsumer.busy,
                          title: "Add",
                          onTap: () {
                            if (!formKey.currentState!.validate()) {
                              showCustomFlushBar(
                                context,
                                "Missed Data",
                                "Fill the form and add image",
                                false,
                              );
                              return;
                            }

                            invoicesConsumer
                                .placeInvoice({
                                  "amount": amountController.text,
                                  "wallet_uuid": widget.cardUid,
                                  "image": imageUrl,
                                  "description": descriptionController.text,
                                })
                                .then((addResponse) {
                                  if (!context.mounted) return;

                                  showCustomFlushBar(
                                    context,
                                    addResponse.first ? "Success" : "Failed",
                                    addResponse.last,
                                    addResponse.first,
                                  );

                                  if (addResponse.first) {
                                    Timer(const Duration(seconds: 2), () {
                                      Navigator.pop(context);
                                    });
                                  }
                                });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class ImageInput extends StatelessWidget {
  const ImageInput({super.key, this.imgUrl, required this.onTap});
  final String? imgUrl;
  final Function onTap;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        onTap();
      },
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SizedBox(
          height: getSize(context).height * 0.1,
          child: imgUrl != null
              ? CachedNetworkImage(
                  imageUrl: "$imgUrl",

                  placeholder: (context, url) {
                    return SizedBox(
                      height: getSize(context).height * 0.1,
                      width: getSize(context).width,
                      child: ShimmerWidget(),
                    );
                  },

                  errorWidget: (context, url, error) {
                    return Container(
                      height: getSize(context).height * 0.1,
                      width: getSize(context).width,

                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: redColor.withValues(alpha: 0.33),
                        ),
                        color: redColor.withValues(alpha: 0.1),
                      ),

                      child: Center(
                        child: Text(
                          "Image Error",
                          style: labelMedium.copyWith(color: redColor),
                        ),
                      ),
                    );
                  },
                )
              : Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: primaryColor.withValues(alpha: 0.33),
                    ),
                    borderRadius: BorderRadius.circular(12),
                    color: primaryColor.withValues(alpha: 0.1),
                  ),

                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.image,
                        color: primaryColor.withValues(alpha: 0.33),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
