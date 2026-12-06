import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shop_sphere_dashboard/core/app/app_routes.dart';
import 'package:shop_sphere_dashboard/core/service/firestore_service.dart';
import 'package:shop_sphere_dashboard/core/utils/responsive_layout.dart';
import 'package:shop_sphere_dashboard/core/widget/warning.dart';
import 'package:shop_sphere_dashboard/features/products/data/model/product_model.dart';
import 'package:shop_sphere_dashboard/features/products/domain/entity/proudct_entity.dart';
import 'package:shop_sphere_dashboard/features/products/presention/controller/product_cubit/products_cubit.dart';
import 'package:shop_sphere_dashboard/features/products/presention/controller/product_cubit/products_state.dart';
import 'package:shop_sphere_dashboard/features/products/presention/view/widget/custom_add_product_form_widget.dart';
import 'package:shop_sphere_dashboard/features/products/presention/view/widget/custom_product_error_widget.dart';
import 'package:shop_sphere_dashboard/features/products/presention/view/widget/custom_product_loading_widget.dart';
import 'package:shop_sphere_dashboard/features/products/presention/view/widget/custom_product_submit_button_widget.dart';
import 'package:uuid/uuid.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({
    super.key,
    required this.isUpdate,
    this.productEntity,
    this.productId,
  });

  final ProductEntity? productEntity;
  final String? productId;
  final bool isUpdate;

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final String _newProductId = const Uuid().v4();

  String? _selectedCategory;
  int _discount = 0;
  Uint8List? _imageFile;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final product = widget.productEntity;
    if (product != null) {
      _fillForm(product);
    }
    if (widget.isUpdate) {
      final productId = widget.productId ?? product?.pId;
      if (productId != null && productId.isNotEmpty) {
        context.read<ProductsCubit>().getProductById(
          productId: productId,
          initialProduct: product,
        );
      }
    }
  }

  void _fillForm(ProductEntity product) {
    _nameController.text = product.name;
    _quantityController.text = product.stock.toString();
    _priceController.text = product.price.toString();
    _descriptionController.text = product.description;
    _selectedCategory = product.category;
    _discount = product.discount;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitProduct(
    BuildContext context,
    ProductEntity? product,
  ) async {
    if (_isSubmitting || _formKey.currentState?.validate() != true) return;

    if (_selectedCategory == null) {
      Warning.showWarning(
        context,
        message: 'Please Select Product Category',
        isError: true,
      );
      return;
    }

    if (!widget.isUpdate && _imageFile == null) {
      Warning.showWarning(context, message: 'Please Add Image', isError: true);
      return;
    }

    setState(() => _isSubmitting = true);
    final cubit = context.read<ProductsCubit>();

    try {
      final isUpdating = widget.isUpdate;
      final user = isUpdating
          ? null
          : await FirestoreService(
              firestore: FirebaseFirestore.instance,
            ).getUserData();

      if (!mounted) return;

      final currentUserId = FirebaseAuth.instance.currentUser?.uid;
      if (!isUpdating && currentUserId == null) {
        setState(() => _isSubmitting = false);
        Warning.showWarning(
          context,
          message: 'Please Login Again',
          isError: true,
        );
        return;
      }

      final productData = ProductModel(
        discount: _discount,
        staffName: isUpdating ? product!.staffName : user!.name,
        createdAt: isUpdating
            ? (product!.createdAt ?? DateTime.now())
            : DateTime.now(),
        name: _nameController.text.trim(),
        price: double.parse(_priceController.text),
        stock: int.parse(_quantityController.text),
        category: _selectedCategory!,
        description: _descriptionController.text.trim(),
        pId: isUpdating ? product!.pId : _newProductId,
        sId: isUpdating ? product!.sId : currentUserId!,
        imageUrl: isUpdating ? product!.imageUrl : '',
        isFeatured: isUpdating ? product!.isFeatured : false,
      );

      if (isUpdating) {
        await cubit.updateProduct(dId: product!.pId, data: productData);
      } else {
        await cubit.addProduct(product: productData, imageFile: _imageFile!);
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      Warning.showWarning(context, message: error.toString(), isError: true);
    }
  }

  void _handleProductsState(BuildContext context, ProductsState state) {
    if (state is ProductDetailsSuccess) {
      final wasSubmitting = _isSubmitting;
      setState(() {
        _fillForm(state.product);
        _isSubmitting = false;
      });

      if (wasSubmitting) {
        Warning.showWarning(context, message: 'Product Updated Successfully');
        void _handleProductsState(BuildContext context, ProductsState state) {
          if (state is ProductDetailsSuccess) {
            final wasSubmitting = _isSubmitting;

            setState(() {
              _fillForm(state.product);
              _isSubmitting = false;
            });

            if (wasSubmitting) {
              Warning.showWarning(
                context,
                message: 'Product Updated Successfully',
              );

              context.go(AppRoutes.products);
            }
            return;
          }
        }
      }
      return;
    }

    if (state is ProductsFailer && _isSubmitting) {
      setState(() => _isSubmitting = false);
      Warning.showWarning(context, message: state.errMessage, isError: true);
      return;
    }

    if (state is GetProductsSuccess && _isSubmitting) {
      setState(() => _isSubmitting = false);
      Warning.showWarning(context, message: 'Product Added Successfully');
      context.go(AppRoutes.products);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProductsCubit, ProductsState>(
      listenWhen: (_, state) =>
          state is ProductDetailsSuccess ||
          state is ProductsFailer ||
          state is GetProductsSuccess,
      listener: _handleProductsState,
      child: BlocBuilder<ProductsCubit, ProductsState>(
        builder: (context, state) {
          final product =
              widget.productEntity ??
              context.read<ProductsCubit>().currentProduct;

          if (widget.isUpdate && product == null) {
            return _buildProductLoadingOrError(context, state);
          }

          final isDesktop = ResponsiveLayout.isDesktop(context);
          return Scaffold(
            appBar: isDesktop
                ? null
                : AppBar(
                    automaticallyImplyLeading: false,
                    title: Text(
                      widget.isUpdate ? 'Update Product' : 'Add Product',
                    ),
                  ),
            body: CustomAddProductFormWidget(
              formKey: _formKey,
              nameController: _nameController,
              quantityController: _quantityController,
              priceController: _priceController,
              descriptionController: _descriptionController,
              isUpdate: widget.isUpdate,
              product: product,
              selectedCategory: _selectedCategory,
              discount: _discount,
              onCategorySelected: (value) => _selectedCategory = value,
              onDiscountSelected: (value) => _discount = value,
              onImageSelected: (image) => _imageFile = image,
              submitButton: CustomProductSubmitButtonWidget(
                isLoading:
                    _isSubmitting ||
                    state is ProductsLoading ||
                    state is ProductDetailsLoading,
                hasError: state is ProductsFailer,
                isUpdate: widget.isUpdate,
                onPressed: () => _submitProduct(context, product),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductLoadingOrError(
    BuildContext context,
    ProductsState state,
  ) {
    final productId = widget.productId ?? widget.productEntity?.pId;
    final appBar = AppBar(
      automaticallyImplyLeading: false,
      title: const Text('Update Product'),
    );

    if (state is ProductDetailsFailure) {
      return Scaffold(
        appBar: appBar,
        body: CustomProductErrorWidget(
          message: state.errMessage,
          onRetry: productId == null
              ? null
              : () => context.read<ProductsCubit>().getProductById(
                  productId: productId,
                ),
        ),
      );
    }

    if (state is ProductsInitial && productId == null) {
      return const Scaffold(
        body: Center(child: Text('A product ID is required.')),
      );
    }

    return Scaffold(appBar: appBar, body: const CustomProductLoadingWidget());
  }
}
