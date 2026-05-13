import 'package:flutter/material.dart';
import 'package:portfolio_app/core/constants/app_colors.dart';
import 'package:portfolio_app/core/di/injection_container.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/category.dart';
import '../controllers/ecommerce_controller.dart';

class AdminProductsPage extends StatefulWidget {
  const AdminProductsPage({super.key});

  @override
  State<AdminProductsPage> createState() => _AdminProductsPageState();
}

class _AdminProductsPageState extends State<AdminProductsPage>
    with SingleTickerProviderStateMixin {
  late final EcommerceController _controller;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _controller = sl<EcommerceController>();
    _controller.addListener(_onUpdate);
    if (_controller.products.isEmpty && !_controller.isLoading) {
      _controller.loadData();
    }
  }

  void _onUpdate() => setState(() {});

  @override
  void dispose() {
    _controller.removeListener(_onUpdate);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Administrar Tienda'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.onBackground,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.onBackground,
          unselectedLabelColor: AppColors.onBackgroundMuted,
          indicatorColor: AppColors.onBackground,
          tabs: const [
            Tab(icon: Icon(Icons.inventory_2), text: 'Productos'),
            Tab(icon: Icon(Icons.category), text: 'Categorías'),
          ],
        ),
      ),
      body: _controller.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.onBackground),
            )
          : TabBarView(
              controller: _tabController,
              children: [_buildProductsTab(), _buildCategoriesTab()],
            ),
    );
  }

  Widget _buildProductsTab() {
    final products = _controller.products;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _showAddProductDialog,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                'Agregar Producto',
                style: TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade800,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: products.isEmpty
              ? Center(
                  child: Text(
                    'No hay productos',
                    style: TextStyle(
                      color: AppColors.onBackground.withValues(alpha: 0.6),
                      fontSize: 16,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    final category = _controller.getCategoryById(
                      product.categoryId,
                    );
                    return _ProductAdminTile(
                      product: product,
                      categoryName: category?.name ?? 'Sin categoría',
                      onDelete: () =>
                          _confirmDeleteProduct(product.id, product.name),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildCategoriesTab() {
    final categories = _controller.categories;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _showAddCategoryDialog,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                'Agregar Categoría',
                style: TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple.shade800,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: categories.isEmpty
              ? Center(
                  child: Text(
                    'No hay categorías',
                    style: TextStyle(
                      color: AppColors.onBackground.withValues(alpha: 0.6),
                      fontSize: 16,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final cat = categories[index];
                    return _CategoryAdminTile(
                      category: cat,
                      onDelete: () => _confirmDeleteCategory(cat.id, cat.name),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _showAddProductDialog() async {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final emojiCtrl = TextEditingController(text: '📦');
    String? selectedCategoryId = _controller.categories.isNotEmpty
        ? _controller.categories.first.id
        : null;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text(
            'Agregar Producto',
            style: TextStyle(color: AppColors.onBackground),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _DialogTextField(
                  controller: nameCtrl,
                  label: 'Nombre',
                  hint: 'ej. Laptop Pro',
                ),
                const SizedBox(height: 12),
                _DialogTextField(
                  controller: descCtrl,
                  label: 'Descripción',
                  hint: 'ej. Laptop de alto rendimiento',
                ),
                const SizedBox(height: 12),
                _DialogTextField(
                  controller: priceCtrl,
                  label: 'Precio',
                  hint: 'ej. 199.99',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                const SizedBox(height: 12),
                _DialogTextField(
                  controller: emojiCtrl,
                  label: 'Emoji del producto',
                  hint: '📦',
                ),
                const SizedBox(height: 12),
                if (_controller.categories.isNotEmpty)
                  DropdownButtonFormField<String>(
                    initialValue: selectedCategoryId,
                    decoration: InputDecoration(
                      labelText: 'Categoría',
                      labelStyle: const TextStyle(
                        color: AppColors.onBackgroundMuted,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: const BorderSide(
                          color: AppColors.borderMuted,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    dropdownColor: AppColors.surface,
                    style: const TextStyle(color: AppColors.onBackground),
                    items: _controller.categories
                        .map(
                          (c) => DropdownMenuItem(
                            value: c.id,
                            child: Text('${c.emoji} ${c.name}'),
                          ),
                        )
                        .toList(),
                    onChanged: (val) =>
                        setStateDialog(() => selectedCategoryId = val),
                  )
                else
                  Text(
                    'Primero agrega una categoría',
                    style: TextStyle(
                      color: AppColors.onBackground.withValues(alpha: 0.6),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(
                'Cancelar',
                style: TextStyle(color: AppColors.onBackgroundMuted),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Agregar',
                style: TextStyle(color: Colors.blue),
              ),
            ),
          ],
        ),
      ),
    );

    if (result != true || !mounted) return;
    final name = nameCtrl.text.trim();
    final desc = descCtrl.text.trim();
    final price = double.tryParse(priceCtrl.text.trim());
    final emoji = emojiCtrl.text.trim();

    if (name.isEmpty ||
        price == null ||
        price <= 0 ||
        selectedCategoryId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Completa todos los campos correctamente'),
          ),
        );
      }
      return;
    }

    await _controller.addNewProduct(
      name: name,
      description: desc,
      price: price,
      categoryId: selectedCategoryId!,
      emoji: emoji.isEmpty ? '📦' : emoji,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Producto agregado exitosamente')),
      );
    }
  }

  Future<void> _showAddCategoryDialog() async {
    final nameCtrl = TextEditingController();
    final emojiCtrl = TextEditingController(text: '🏷️');

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Agregar Categoría',
          style: TextStyle(color: AppColors.onBackground),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DialogTextField(
              controller: nameCtrl,
              label: 'Nombre',
              hint: 'ej. Electrónica',
            ),
            const SizedBox(height: 12),
            _DialogTextField(
              controller: emojiCtrl,
              label: 'Emoji',
              hint: '🏷️',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: AppColors.onBackgroundMuted),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Agregar',
              style: TextStyle(color: Colors.purple),
            ),
          ),
        ],
      ),
    );

    if (result != true || !mounted) return;
    final name = nameCtrl.text.trim();
    final emoji = emojiCtrl.text.trim();

    if (name.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ingresa un nombre para la categoría')),
        );
      }
      return;
    }

    await _controller.addNewCategory(
      name: name,
      emoji: emoji.isEmpty ? '🏷️' : emoji,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Categoría agregada exitosamente')),
      );
    }
  }

  Future<void> _confirmDeleteProduct(String id, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Eliminar Producto',
          style: TextStyle(color: AppColors.onBackground),
        ),
        content: Text(
          '¿Eliminar "$name"?',
          style: const TextStyle(color: AppColors.onBackgroundMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: AppColors.onBackgroundMuted),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) await _controller.deleteProduct(id);
  }

  Future<void> _confirmDeleteCategory(String id, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Eliminar Categoría',
          style: TextStyle(color: AppColors.onBackground),
        ),
        content: Text(
          '¿Eliminar "$name"? Los productos de esta categoría quedarán sin categoría.',
          style: const TextStyle(color: AppColors.onBackgroundMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: AppColors.onBackgroundMuted),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) await _controller.deleteCategory(id);
  }
}

class _ProductAdminTile extends StatelessWidget {
  final Product product;
  final String categoryName;
  final VoidCallback onDelete;

  const _ProductAdminTile({
    required this.product,
    required this.categoryName,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.borderMuted),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Text(product.imageEmoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    color: AppColors.onBackground,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  '$categoryName · \$${product.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: AppColors.onBackgroundMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22),
          ),
        ],
      ),
    );
  }
}

class _CategoryAdminTile extends StatelessWidget {
  final Category category;
  final VoidCallback onDelete;

  const _CategoryAdminTile({required this.category, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.borderMuted),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Text(category.emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              category.name,
              style: const TextStyle(
                color: AppColors.onBackground,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22),
          ),
        ],
      ),
    );
  }
}

class _DialogTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType? keyboardType;

  const _DialogTextField({
    required this.controller,
    required this.label,
    required this.hint,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: AppColors.onBackground),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.onBackgroundMuted),
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.borderMuted),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.borderMuted),
          borderRadius: BorderRadius.circular(8),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.onBackground),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
