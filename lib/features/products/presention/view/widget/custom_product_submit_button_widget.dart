import 'package:flutter/material.dart';
import 'package:shop_sphere_dashboard/core/widget/custom_button.dart';

class CustomProductSubmitButtonWidget extends StatelessWidget {
  const CustomProductSubmitButtonWidget({
    super.key,
    required this.isLoading,
    required this.hasError,
    required this.isUpdate,
    required this.onPressed,
  });

  final bool isLoading;
  final bool hasError;
  final bool isUpdate;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return CustomButton(
      onPressed: onPressed,
      text: hasError
          ? 'Retry'
          : isUpdate
          ? 'Update Product'
          : 'Add Product',
    );
  }
}
