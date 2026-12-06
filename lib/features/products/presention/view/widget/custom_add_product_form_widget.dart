import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:shop_sphere_dashboard/core/app/app_data.dart';
import 'package:shop_sphere_dashboard/core/utils/responsive_layout.dart';
import 'package:shop_sphere_dashboard/core/widget/custom_dropdown_menu.dart';
import 'package:shop_sphere_dashboard/core/widget/custom_text_form.dart';
import 'package:shop_sphere_dashboard/features/products/domain/entity/proudct_entity.dart';
import 'package:shop_sphere_dashboard/features/products/presention/view/widget/custom_add_image.dart';

class CustomAddProductFormWidget extends StatelessWidget {
  const CustomAddProductFormWidget({
    super.key,
    required this.formKey,
    required this.nameController,
    required this.quantityController,
    required this.priceController,
    required this.descriptionController,
    required this.isUpdate,
    required this.product,
    required this.selectedCategory,
    required this.discount,
    required this.onCategorySelected,
    required this.onDiscountSelected,
    required this.onImageSelected,
    required this.submitButton,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController quantityController;
  final TextEditingController priceController;
  final TextEditingController descriptionController;
  final bool isUpdate;
  final ProductEntity? product;
  final String? selectedCategory;
  final int discount;
  final ValueChanged<String> onCategorySelected;
  final ValueChanged<int> onDiscountSelected;
  final ValueChanged<Uint8List> onImageSelected;
  final Widget submitButton;

  @override
  Widget build(BuildContext context) {
    final horizontalPadding =
        (ResponsiveLayout.getHorizontalLargePadding(context) - 20)
            .clamp(12, double.infinity)
            .toDouble();

    return Form(
      key: formKey,
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: 20,
          ),
          child: Column(
            children: [
              CustomTextForm(
                textController: nameController,
                pIcon: Icons.title,
                text: 'Product Name',
                kType: TextInputType.text,
              ),

              const SizedBox(height: 15),
              CustomTextForm(
                textController: quantityController,
                pIcon: Icons.numbers,
                text: 'Product Quantity',
                kType: TextInputType.number,
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: CustomTextForm(
                      textController: priceController,
                      pIcon: Icons.money_off_rounded,
                      text: 'Price',
                      kType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: CustomDropdown(
                      isUpdate: isUpdate,
                      categories: const [
                        '0',
                        '5',
                        '10',
                        '20',
                        '30',
                        '40',
                        '50',
                        '60',
                        '70',
                        '80',
                        '90',
                        '100',
                      ],
                      onCategorySelected: (value) =>
                          onDiscountSelected(int.parse(value)),
                      text: 'Discount',
                      productCategory: discount.toString(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              CustomDropdown(
                text: 'Product Category',
                productCategory: selectedCategory,
                isUpdate: isUpdate,
                categories: AppData.appCategoryList
                    .map((category) => category.toString().trim())
                    .where((category) => category != 'All')
                    .toList(),
                onCategorySelected: onCategorySelected,
              ),

              const SizedBox(height: 15),
              CustomTextForm(
                textController: descriptionController,
                pIcon: null,
                text: 'Product Description',
                kType: TextInputType.text,
                lines: 4,
              ),
              const SizedBox(height: 15),
              CustomAddImage(
                imageUrl: isUpdate ? product?.imageUrl ?? '' : '',
                onTap: onImageSelected,
              ),
              const SizedBox(height: 20),
              submitButton,
            ],
          ),
        ),
      ),
    );
  }
}
