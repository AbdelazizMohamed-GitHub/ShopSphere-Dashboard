import 'package:flutter/material.dart';
import 'package:shop_sphere_dashboard/core/theme/app_color.dart';
import 'package:shop_sphere_dashboard/core/utils/responsive_layout.dart';
import 'package:shop_sphere_dashboard/features/analytics/presention/view/widget/custom_fixed_drawer.dart';

class DashBoardLayout extends StatefulWidget {
  const DashBoardLayout({super.key, required this.child});
  final Widget child;

  static final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  @override
  State<DashBoardLayout> createState() => _DashBoardLayoutState();
}

class _DashBoardLayoutState extends State<DashBoardLayout> {

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context);
  if (isDesktop && (DashBoardLayout.scaffoldKey.currentState?.isDrawerOpen ?? false)) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).maybePop();
    });
  }
    return Scaffold(
      key: DashBoardLayout.scaffoldKey,
      backgroundColor: AppColors.backgroundColor,
      drawer: isDesktop ? null : const CustomFixedDrawer(),
      body: Row(
        children: [
          if (isDesktop) const SizedBox(width: 250, child: CustomFixedDrawer()),
        
              
              Expanded(child: widget.child),
            
          
        ],
      ),
    );
  }
}