import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:walleett_app/helpers/consts.dart';
import 'package:walleett_app/helpers/functions_helper.dart';
import 'package:walleett_app/providers/profile_provider.dart';
import 'package:walleett_app/widgets/inputs/text_field_widget.dart';
import 'package:walleett_app/widgets/statics/shimmer_widget.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController();
    emailController = TextEditingController();
    phoneController = TextEditingController();

    final profileProvider = context.read<ProfileProvider>();
    profileProvider.getProfile().then((_) {
      final user = profileProvider.user;

      nameController.text = user!.name;
      emailController.text = user.email;
      phoneController.text = user.phone;
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.watch<ProfileProvider>();
    final user = profileProvider.user;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Profile"),
        centerTitle: true,
        actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.edit))],
      ),
      body: profileProvider.busy && user == null
          ? SizedBox(
              height: getSize(context).height * 0.1,
              child: ShimmerWidget(),
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        height: 150,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              primaryColor.withValues(alpha: 0.3),
                              primaryColor,
                            ],
                            begin: Alignment.bottomRight,
                            end: Alignment.topLeft,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -50,
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.white,
                          child: CircleAvatar(
                            radius: 46,
                            backgroundColor: Colors.grey.shade300,
                            child: Text(
                              user!.name.isNotEmpty ? user.name[0] : "",
                              style: labelSmall.copyWith(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 60),
                  TextFieldWidget(
                    controller: nameController,
                    label: "Name",
                    validator: (_) => null,
                    enabled: false,
                  ),
                  TextFieldWidget(
                    controller: emailController,
                    label: "Email",
                    validator: (_) => null,
                    enabled: false,
                  ),
                  TextFieldWidget(
                    controller: phoneController,
                    label: "Phone",
                    validator: (_) => null,
                    enabled: false,
                  ),
                ],
              ),
            ),
    );
  }
}
