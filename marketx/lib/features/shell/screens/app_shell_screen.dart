import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/utils/responsive_layout.dart';
import '../widgets/sidebar.dart';
import '../widgets/top_navigation.dart';

class AppShellScreen extends StatefulWidget {
  final String currentPath;
  final Widget child;

  const AppShellScreen({
    super.key,
    required this.currentPath,
    required this.child,
  });

  @override
  State<AppShellScreen> createState() => _AppShellScreenState();
}

class _AppShellScreenState extends State<AppShellScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundBeige,
      drawer: isDesktop
          ? null
          : Drawer(
              backgroundColor: AppColors.sidebarBackground,
              child: Sidebar(currentPath: widget.currentPath),
            ),
      body: Row(
        children: [
          if (isDesktop) Sidebar(currentPath: widget.currentPath),
          Expanded(
            child: Column(
              children: [
                TopNavigation(
                  currentPath: widget.currentPath,
                  onMobileMenuPressed: isDesktop
                      ? null
                      : () => _scaffoldKey.currentState?.openDrawer(),
                ),
                Expanded(
                  child: widget.child,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
