import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

class CustomProductLoadingWidget extends StatelessWidget {
  const CustomProductLoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Skeletonizer(
      enabled: true,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Product name'),
            SizedBox(height: 20),
            Text('Product description'),
          ],
        ),
      ),
    );
  }
}
