import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shop_sphere_dashboard/core/app/app_routes.dart';
import 'package:shop_sphere_dashboard/core/funcation/funcations.dart';
import 'package:shop_sphere_dashboard/core/theme/app_color.dart';
import 'package:shop_sphere_dashboard/core/utils/responsive_layout.dart';
import 'package:shop_sphere_dashboard/core/widget/custom_dashboard_product_item.dart';
import 'package:shop_sphere_dashboard/core/widget/custom_error_widget.dart';
import 'package:shop_sphere_dashboard/features/products/domain/entity/proudct_entity.dart';
import 'package:shop_sphere_dashboard/features/products/presention/controller/product_cubit/products_cubit.dart';
import 'package:shop_sphere_dashboard/features/products/presention/controller/product_cubit/products_state.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ProductsCubit>().getProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: () {
              context.push(AppRoutes.search);
            },
            icon: Icon(Icons.search),
          ),
          SizedBox(width: 12),
        ],
        leading: AppFuncations.showDrawer(context),
        automaticallyImplyLeading: false,
        title: BlocBuilder<ProductsCubit, ProductsState>(
          builder: (context, state) {
            final products = context.read<ProductsCubit>().products;
            final productCount = state is GetProductsSuccess
                ? ' (${state.products.length})'
                : products.isEmpty
                ? ''
                : ' (${products.length})';
            return Text('Products$productCount');
          },
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.pushNamed('addProduct'),
        icon: const Icon(Icons.add, color: Colors.white),
        backgroundColor: AppColors.primaryColor,
        label: const Text('Add product', style: TextStyle(color: Colors.white)),
      ),
      body: BlocBuilder<ProductsCubit, ProductsState>(
        builder: (context, state) {
          final cubit = context.read<ProductsCubit>();
          if (state is ProductsFailer && cubit.products.isEmpty) {
            return CustomErrorWidget(
              errorMessage: state.errMessage,
              onpressed: () async {
                await context.read<ProductsCubit>().getProducts();
              },
            );
          }

          final isLoading =
              state is ProductsLoading || state is ProductsInitial;
          final cachedProducts = cubit.products;
          final products = state is GetProductsSuccess
              ? state.products
              : cachedProducts.isNotEmpty
              ? cachedProducts
              : List<ProductEntity>.generate(10, (_) => ProductEntity.empty());

          return Skeletonizer(
            enabled: isLoading,
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: ResponsiveLayout.getCrossAxisCount(context),
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                return CustomDashboardProductItem(product: products[index]);
              },
            ),
          );
        },
      ),
    );
  }
}
