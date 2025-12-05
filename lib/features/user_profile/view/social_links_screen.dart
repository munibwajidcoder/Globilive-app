import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // for rootBundle
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';

class SocialLinksScreen extends StatefulWidget {
  final Map<String, String>? existingLinks; // <-- Added parameter

  const SocialLinksScreen({super.key, this.existingLinks});

  @override
  SocialLinksScreenState createState() => SocialLinksScreenState();
}

class SocialLinksScreenState extends State<SocialLinksScreen> {
  final List<Map<String, String>> socialLinks = [
    {'name': 'Facebook', 'icon': AppImages.facebook},
    {'name': 'Instagram', 'icon': AppImages.insta},
    {'name': 'Pinterest', 'icon': AppImages.pintrest},
    {'name': 'YouTube', 'icon': AppImages.youtube},
    {'name': 'Snapchat', 'icon': AppImages.snapchat},
    {'name': 'Twitter', 'icon': AppImages.twitter},
    {'name': 'LinkedIn', 'icon': AppImages.linkedin},
  ];

  final Map<String, TextEditingController> controllers = {};

  @override
  void initState() {
    super.initState();
    for (var link in socialLinks) {
      final platform = link['name']!;
      final existingValue = widget.existingLinks != null
          ? widget.existingLinks![platform] ?? ''
          : '';
      controllers[platform] = TextEditingController(text: existingValue);
    }
  }

  @override
  void dispose() {
    for (var controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Map<String, String> getEnteredLinks() {
    final Map<String, String> result = {};
    controllers.forEach((key, controller) {
      if (controller.text.trim().isNotEmpty) {
        result[key] = controller.text.trim();
      }
    });
    return result;
  }

  Widget buildSocialIcon(String assetPath) {
    return FutureBuilder(
      // ignore: invalid_return_type_for_catch_error
      future: rootBundle.load(assetPath).catchError((_) => null),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return Image.asset(
            assetPath,
            width: 40,
            height: 40,
            fit: BoxFit.cover,
          );
        } else {
          return const Icon(Icons.broken_image, size: 24, color: Colors.grey);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        foregroundColor: colorScheme(context).onPrimary,
        backgroundColor: colorScheme(context).primary,
        title: const Text("Social Links"),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: () {
              final enteredLinks = getEnteredLinks();
              Navigator.pop(context, enteredLinks);
            },
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: socialLinks.length,
        itemBuilder: (context, index) {
          final link = socialLinks[index];
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.grey.shade200,
              child: ClipOval(child: buildSocialIcon(link['icon']!)),
            ),
            title: TextFormField(
              controller: controllers[link['name']],
              decoration: InputDecoration(
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: colorScheme(context).onSurface.withOpacity(0.1),
                  ),
                ),
                hintText: "Enter ${link['name']} link",
              ),
            ),
          );
        },
      ),
    );
  }
}
