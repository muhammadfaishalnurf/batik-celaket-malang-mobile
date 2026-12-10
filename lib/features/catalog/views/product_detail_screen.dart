import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:batik_celaket/core/theme.dart';
import 'package:batik_celaket/features/account/viewmodels/account_viewmodel.dart';
import 'package:batik_celaket/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:batik_celaket/features/auth/views/login_screen.dart';
import 'package:batik_celaket/features/cart/viewmodels/cart_viewmodel.dart';
import 'package:batik_celaket/features/cart/views/checkout_screen.dart';
import 'package:batik_celaket/features/catalog/viewmodels/catalog_viewmodel.dart';
import 'package:batik_celaket/features/reviews/viewmodels/reviews_viewmodel.dart';
import 'package:batik_celaket/features/shared/models/models.dart';
import 'package:batik_celaket/widgets/batik_art.dart';
import 'package:batik_celaket/widgets/common.dart';

const _productSizes = ['S', 'M', 'L', 'XL', 'XXL'];

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _pageController = PageController();
  int _page = 0;
  String _size = 'L';
  late Product _product;
  bool _loading = true;
  bool _favoriteUpdating = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _product = widget.product;
    _loadProduct();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token = context.read<AuthViewModel>().token;
      if (token != null) {
        context.read<AccountViewModel>().loadFavorites(token);
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadProduct() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final product =
          await context.read<CatalogViewModel>().loadProduct(widget.product.id);
      if (!mounted) return;
      setState(() {
        _product = product;
        final selected = product.variants.where((variant) => variant.size == _size);
        if (selected.isEmpty || selected.first.stock <= 0) {
          final inStock = product.variants.where((variant) => variant.stock > 0);
          if (inStock.isNotEmpty) _size = inStock.first.size;
        }
      });
    } catch (exception) {
      if (mounted) {
        setState(
          () => _error = exception.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _toggleFavorite() async {
    final token = context.read<AuthViewModel>().token;
    if (token == null) {
      await Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const LoginScreen()));
      return;
    }
    if (_favoriteUpdating) return;
    setState(() => _favoriteUpdating = true);
    final account = context.read<AccountViewModel>();
    final isFavorite =
        account.favorites.any((product) => product.id == _product.id);
    final response = isFavorite
        ? await account.removeFavorite(_product.id, token)
        : await account.addFavorite(_product, token);
    if (!mounted) return;
    setState(() => _favoriteUpdating = false);
    if (!response.ok) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(response.firstError)));
    }
  }

  void _addToCart() {
    final variant = _product.variants.where((item) => item.size == _size);
    if (variant.isNotEmpty && variant.first.stock <= 0) {
      showSoon(context, 'Stok ukuran $_size sedang habis.');
      return;
    }
    context.read<CartViewModel>().add(_product, _size);
    showSoon(context, 'Ditambahkan ke keranjang (ukuran $_size).');
  }

  void _checkout() {
    if (!context.read<AuthViewModel>().isLoggedIn) {
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const LoginScreen()));
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) =>
          CheckoutScreen(items: [CartItem(product: _product, size: _size)]),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final product = _product;
    final imageCount = product.images.isEmpty ? 1 : product.images.length;
    final sizes = product.variants.isEmpty
        ? _productSizes
        : product.variants.map((variant) => variant.size).toList();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            BcTopBar(
              trailing: CircleIconButton(
                icon: Icons.close,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  if (_loading || _error != null)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: _loading
                          ? const LinearProgressIndicator()
                          : Row(
                              children: [
                                Expanded(
                                  child: Text(_error!,
                                      style: sans(12, color: BC.danger)),
                                ),
                                TextButton(
                                    onPressed: _loadProduct,
                                    child: const Text('Coba lagi')),
                              ],
                            ),
                    ),
                  SizedBox(
                    height: 400,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        PageView.builder(
                          controller: _pageController,
                          itemCount: imageCount,
                          onPageChanged: (value) => setState(() => _page = value),
                          itemBuilder: (_, index) => ProductImage(
                            product: product,
                            imageUrl: product.images.isEmpty
                                ? null
                                : product.images[index].url,
                          ),
                        ),
                        Positioned(
                            top: 14, left: 14, child: TagChip(product.tag)),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Consumer<AccountViewModel>(
                            builder: (context, account, _) => IconButton(
                              onPressed:
                                  _favoriteUpdating ? null : _toggleFavorite,
                              style: IconButton.styleFrom(
                                  backgroundColor: Colors.white),
                              icon: _favoriteUpdating
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2),
                                    )
                                  : Icon(
                                      account.favorites.any(
                                              (item) => item.id == product.id)
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: BC.danger,
                                    ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 12,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (var index = 0; index < imageCount; index++)
                                Container(
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 3),
                                  width: index == _page ? 8 : 6,
                                  height: index == _page ? 8 : 6,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: index == _page
                                        ? Colors.white
                                        : const Color(0x99FFFFFF),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product.name,
                            style: sans(19, w: FontWeight.w700, height: 1.3)),
                        const SizedBox(height: 4),
                        Text(rp(product.price),
                            style: sans(15,
                                w: FontWeight.w800, color: BC.gold)),
                        const SizedBox(height: 18),
                        Text('Ukuran', style: sans(15.5, w: FontWeight.w700)),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final size in sizes)
                              ChoiceChip(
                                label: Text(size),
                                selected: _size == size,
                                onSelected: product.variants.any(
                                        (variant) =>
                                            variant.size == size &&
                                            variant.stock <= 0)
                                    ? null
                                    : (_) => setState(() => _size = size),
                              ),
                          ],
                        ),
                        if (product.variants.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              'Stok: ${product.variants.firstWhere((variant) => variant.size == _size, orElse: () => const ProductVariant(size: '', stock: 0)).stock}',
                              style: sans(11, color: BC.muted),
                            ),
                          ),
                        const SizedBox(height: 20),
                        Text('Deskripsi',
                            style: sans(15.5, w: FontWeight.w700)),
                        const SizedBox(height: 10),
                        Text(product.description,
                            style: sans(12.5, height: 1.6)),
                        if (product.details.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text('Detail Produk:',
                              style: sans(12.5, w: FontWeight.w700)),
                          for (final detail in product.details)
                            Padding(
                              padding: const EdgeInsets.only(left: 6, top: 3),
                              child: Text('•  $detail',
                                  style: sans(12.5, height: 1.5)),
                            ),
                        ],
                        const SizedBox(height: 22),
                        _ReviewsSection(productId: product.id),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            _BottomBar(
              onChat: () => showSoon(context, 'Chat penjual segera hadir.'),
              onCart: _addToCart,
              onCheckout: _checkout,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewsSection extends StatefulWidget {
  final String productId;

  const _ReviewsSection({required this.productId});

  @override
  State<_ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends State<_ReviewsSection> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final token = context.read<AuthViewModel>().token;
    if (token != null) {
      await context.read<ReviewsViewModel>().load(widget.productId, token);
    }
  }

  @override
  Widget build(BuildContext context) {
    final token = context.watch<AuthViewModel>().token;
    final reviews = context.watch<ReviewsViewModel>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Ulasan Produk', style: sans(15.5, w: FontWeight.w700)),
        const SizedBox(height: 8),
        if (token == null)
          Text('Masuk untuk melihat ulasan.',
              style: sans(12, color: BC.muted))
        else if (reviews.loading)
          const Center(child: CircularProgressIndicator())
        else if (reviews.error != null)
          Row(
            children: [
              Expanded(
                  child:
                      Text(reviews.error!, style: sans(12, color: BC.danger))),
              TextButton(onPressed: _load, child: const Text('Coba lagi')),
            ],
          )
        else if (reviews.reviews.isEmpty)
          Text('Belum ada ulasan untuk produk ini.',
              style: sans(12, color: BC.muted))
        else
          for (final review in reviews.reviews)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: BcCard(
                radius: 12,
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(review.customerName,
                              style: sans(12.5, w: FontWeight.w700)),
                        ),
                        Text('${'★' * review.rating} (${review.rating}/5)',
                            style: sans(12, color: BC.gold)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(review.comment,
                        style: sans(12, color: BC.muted, height: 1.4)),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  final VoidCallback onChat;
  final VoidCallback onCart;
  final VoidCallback onCheckout;

  const _BottomBar({
    required this.onChat,
    required this.onCart,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Container(
      decoration: const BoxDecoration(
        color: BC.cream,
        boxShadow: [
          BoxShadow(
              color: Color(0x14000000), blurRadius: 10, offset: Offset(0, -2)),
        ],
      ),
      child: SizedBox(
        height: 64 + bottom,
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: onChat,
                child: Padding(
                  padding: EdgeInsets.only(bottom: bottom),
                  child: const Center(
                      child: Icon(Icons.chat_bubble_outline,
                          size: 28, color: BC.brown)),
                ),
              ),
            ),
            Expanded(
              child: InkWell(
                onTap: onCart,
                child: Padding(
                  padding: EdgeInsets.only(bottom: bottom),
                  child: const Center(
                      child: Icon(Icons.shopping_cart_outlined,
                          size: 28, color: BC.brown)),
                ),
              ),
            ),
            Expanded(
              child: InkWell(
                onTap: onCheckout,
                child: Container(
                  color: BC.goldSoft,
                  alignment: Alignment.center,
                  padding: EdgeInsets.only(bottom: bottom),
                  child: Text('Checkout', style: sans(16, w: FontWeight.w700)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
