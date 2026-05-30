import 'package:flutter/material.dart';
import '../pages/profile.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool showBackButton;
  final Widget? leading;
  final PreferredSizeWidget? bottom;

  const CustomAppBar({
    super.key,
    required this.title,
    this.actions,
    this.showBackButton = true,
    this.leading,
    this.bottom,
  });

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0.0));

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: Theme.of(context).primaryColor,
      automaticallyImplyLeading: false,
      toolbarHeight: 65,
      leading: IconButton(
        padding: const EdgeInsets.all(16),
        icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 24),
        onPressed: () {
          Scaffold.of(context).openDrawer();
        },
      ),
      title: Row(
        children: [
          const Icon(Icons.apartment_rounded, color: Colors.white, size: 26),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 20,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
      actions:
          actions ??
          [
            IconButton(
              padding: const EdgeInsets.all(16),
              icon: const Icon(
                Icons.notifications_rounded,
                color: Colors.white,
                size: 24,
              ),
              onPressed: () {
              },
            ),
            IconButton(
              padding: const EdgeInsets.all(16),
              icon: const Icon(
                Icons.person_rounded,
                color: Colors.white,
                size: 24,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ResidencePage(),
                  ),
                );
              },
            ),
          ],
      bottom: bottom,
    );
  }
}
