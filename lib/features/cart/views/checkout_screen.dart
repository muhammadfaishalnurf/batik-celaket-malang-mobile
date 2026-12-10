import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:batik_celaket/core/config.dart';
import 'package:batik_celaket/core/theme.dart';
import 'package:batik_celaket/features/shared/models/models.dart';
import 'package:batik_celaket/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:batik_celaket/features/cart/viewmodels/cart_viewmodel.dart';
import 'package:batik_celaket/features/orders/viewmodels/orders_viewmodel.dart';
import 'package:batik_celaket/features/account/models/address.dart';
import 'package:batik_celaket/features/account/viewmodels/account_viewmodel.dart';
import 'package:batik_celaket/features/account/views/addresses_screen.dart';
import 'package:batik_celaket/features/shell/viewmodels/shell_viewmodel.dart';
import 'package:batik_celaket/widgets/batik_art.dart';
import 'package:batik_celaket/widgets/common.dart';

class CheckoutScreen extends StatefulWidget {
  final List<CartItem> items;
  const CheckoutScreen({super.key, required this.items});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _method = 0; // 0 kartu, 1 transfer bank
  bool _submitting = false;
  bool _applyingVoucher = false;
  final TextEditingController _voucherController = TextEditingController();
  int? _selectedAddressId;
  String? _voucherCode;
  int _discount = 0;
  String? _voucherMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadCheckoutData());
  }

  @override
  void dispose() {
    _voucherController.dispose();
    super.dispose();
  }

  Future<void> _loadCheckoutData() async {
    final token = context.read<AuthViewModel>().token;
    if (token == null) return;
    final account = context.read<AccountViewModel>();
    await Future.wait([
      account.loadAddresses(token),
      account.loadVouchers(_subtotal, token),
    ]);
    if (!mounted) return;
    if (account.addresses.isEmpty ||
        !account.addresses.any((item) => item.id == _selectedAddressId)) {
      final defaults = account.addresses.where((address) => address.isDefault);
      setState(() {
        _selectedAddressId = account.addresses.isEmpty
            ? null
            : (defaults.isEmpty ? account.addresses.first : defaults.first).id;
      });
    }
  }

  int get _subtotal => widget.items.fold(0, (s, i) => s + i.lineTotal);
  int get _count => widget.items.fold(0, (s, i) => s + i.qty);
  int get _total =>
      (_subtotal + AppConfig.shippingCost - _discount).clamp(0, 1 << 31);

  SavedAddress? get _selectedAddress {
    final addresses = context.read<AccountViewModel>().addresses;
    for (final address in addresses) {
      if (address.id == _selectedAddressId) return address;
    }
    return null;
  }

  Future<void> _applyVoucher() async {
    final token = context.read<AuthViewModel>().token;
    final code = _voucherController.text.trim();
    if (token == null || code.isEmpty || _applyingVoucher) return;
    setState(() {
      _applyingVoucher = true;
      _voucherMessage = null;
    });
    final response = await context
        .read<AccountViewModel>()
        .validateVoucher(code, _subtotal, token);
    if (!mounted) return;
    final voucher = response.data?['voucher'];
    final amount = voucher is Map<String, dynamic>
        ? int.tryParse(voucher['discountAmount']?.toString() ?? '')
        : null;
    setState(() {
      _applyingVoucher = false;
      if (response.ok && amount != null && amount >= 0) {
        _discount = amount;
        _voucherCode = voucher!['code']?.toString() ?? code;
        _voucherMessage =
            'Voucher ${voucher['name']?.toString() ?? _voucherCode} diterapkan.';
      } else {
        _discount = 0;
        _voucherCode = null;
        _voucherMessage = response.ok
            ? 'Respons voucher dari server tidak valid.'
            : response.firstError;
      }
    });
  }

  Future<void> _pay() async {
    if (_submitting) return;
    final auth = context.read<AuthViewModel>();
    final token = auth.token;
    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Silakan masuk kembali sebelum membuat pesanan.')),
      );
      return;
    }

    final address = _selectedAddress;
    if (address == null || address.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Pilih alamat pengiriman terlebih dahulu.')),
      );
      return;
    }
    setState(() => _submitting = true);
    final cart = context.read<CartViewModel>();
    final orders = context.read<OrdersViewModel>();
    final shell = context.read<ShellViewModel>();
    final response = await orders.createOrder(
      items: widget.items,
      token: token,
      recipientName: address.recipientName,
      phone: address.phone,
      address: address.fullAddress,
      paymentMethod: _method == 0 ? 'credit_card' : 'bank_transfer',
      addressId: address.id!,
      voucherCode: _voucherCode,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (!response.ok || response.data == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response.firstError)),
      );
      return;
    }

    cart.removeAll(widget.items);
    final orderData = response.data!['order'];
    final number = orderData is Map<String, dynamic>
        ? orderData['number']?.toString() ?? ''
        : '';
    final payment = response.data!['payment'];
    final paymentUrl = payment is Map<String, dynamic>
        ? payment['redirectUrl']?.toString()
        : null;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialog) => AlertDialog(
        backgroundColor: BC.cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration:
                  const BoxDecoration(color: BC.gold, shape: BoxShape.circle),
              child: const Icon(Icons.check, color: BC.brown, size: 32),
            ),
            const SizedBox(height: 14),
            Text('Pesanan Dibuat', style: serif(21, w: FontWeight.w700)),
          ],
        ),
        content: Text(
          'Pesanan #$number berhasil dibuat. Lanjutkan pembayaran melalui Midtrans Sandbox.',
          textAlign: TextAlign.center,
          style: sans(13, color: BC.muted, height: 1.5),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          BcButton(
            label: 'Lanjut Bayar',
            expand: false,
            style: BcButtonStyle.gold,
            radius: 22,
            onPressed: () async {
              Navigator.of(dialog).pop();
              final uri = Uri.tryParse(paymentUrl ?? '');
              if (uri == null ||
                  !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text(
                            'Pembayaran tersimpan. Buka kembali dari halaman Pesanan.')),
                  );
                }
              }
              if (mounted) {
                shell.goTo(3);
                Navigator.of(context).popUntil((r) => r.isFirst);
              }
            },
          ),
          TextButton(
            onPressed: () {
              shell.goTo(3);
              Navigator.of(dialog).pop();
              Navigator.of(context).popUntil((r) => r.isFirst);
            },
            child: const Text('Lihat Pesanan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AccountViewModel>();
    final selectedAddress = _selectedAddress;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const BcTopBar(),
            PageTitleBar(
                title: 'Checkout', onBack: () => Navigator.of(context).pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                children: [
                  Text('Ringkasan Pesanan',
                      style: serif(17, w: FontWeight.w700)),
                  const SizedBox(height: 10),
                  BcCard(
                    radius: 16,
                    child: Column(
                      children: [
                        for (var i = 0; i < widget.items.length; i++) ...[
                          if (i > 0) const SizedBox(height: 12),
                          _SummaryItem(item: widget.items[i]),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Data Pengiriman', style: serif(17, w: FontWeight.w700)),
                  const SizedBox(height: 10),
                  BcCard(
                    radius: 16,
                    child: Column(
                      children: [
                        if (account.addressesLoading)
                          const LinearProgressIndicator(),
                        if (account.addressesError != null)
                          Row(
                            children: [
                              Expanded(
                                child: Text(account.addressesError!,
                                    style: sans(12, color: BC.danger)),
                              ),
                              TextButton(
                                onPressed: _loadCheckoutData,
                                child: const Text('Coba lagi'),
                              ),
                            ],
                          ),
                        if (selectedAddress != null) ...[
                          DropdownButtonFormField<int>(
                            key: ValueKey(_selectedAddressId),
                            initialValue: _selectedAddressId,
                            decoration:
                                const InputDecoration(labelText: 'Alamat'),
                            items: account.addresses
                                .where((address) => address.id != null)
                                .map(
                                  (address) => DropdownMenuItem(
                                    value: address.id,
                                    child: Text(address.label,
                                        overflow: TextOverflow.ellipsis),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setState(() => _selectedAddressId = value),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: const BoxDecoration(
                                    color: BC.chip, shape: BoxShape.circle),
                                child: const Icon(Icons.person_outline,
                                    color: BC.brown),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(selectedAddress.recipientName,
                                      style: sans(14, w: FontWeight.w700)),
                                  Text(selectedAddress.phone,
                                      style: sans(11.5, color: BC.muted)),
                                ],
                              ),
                            ],
                          ),
                          const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Divider(height: 1, color: BC.border)),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.location_on_outlined,
                                  size: 20, color: BC.gold),
                              const SizedBox(width: 10),
                              Expanded(
                                  child: Text(selectedAddress.fullAddress,
                                      style: sans(12.5, height: 1.5))),
                            ],
                          ),
                        ] else if (!account.addressesLoading) ...[
                          Text(
                            account.addresses.isEmpty
                                ? 'Belum ada alamat pengiriman.'
                                : 'Pilih alamat pengiriman.',
                            style: sans(12.5, color: BC.muted),
                          ),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (_) => const AddressesScreen()),
                              );
                              if (mounted) await _loadCheckoutData();
                            },
                            icon: const Icon(Icons.add_location_alt_outlined),
                            label: const Text('Kelola alamat'),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Voucher', style: serif(17, w: FontWeight.w700)),
                  const SizedBox(height: 10),
                  BcCard(
                    radius: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _voucherController,
                                textCapitalization:
                                    TextCapitalization.characters,
                                decoration: const InputDecoration(
                                  hintText: 'Masukkan kode voucher',
                                ),
                                onChanged: (_) => setState(() {
                                  _voucherCode = null;
                                  _discount = 0;
                                  _voucherMessage = null;
                                }),
                              ),
                            ),
                            const SizedBox(width: 8),
                            TextButton(
                              onPressed:
                                  _applyingVoucher ? null : _applyVoucher,
                              child: _applyingVoucher
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2),
                                    )
                                  : const Text('Gunakan'),
                            ),
                          ],
                        ),
                        if (account.vouchersLoading)
                          const LinearProgressIndicator(),
                        if (account.vouchersError != null)
                          TextButton(
                            onPressed: _loadCheckoutData,
                            child: Text('${account.vouchersError} • Coba lagi'),
                          ),
                        if (account.vouchers.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text('Voucher tersedia',
                              style: sans(12, w: FontWeight.w700)),
                          Wrap(
                            spacing: 8,
                            children: account.vouchers
                                .map((voucher) => ActionChip(
                                      label: Text(voucher.code),
                                      onPressed: () => setState(() {
                                        _voucherController.text = voucher.code;
                                        _voucherMessage = null;
                                      }),
                                    ))
                                .toList(),
                          ),
                        ],
                        if (_voucherMessage != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              _voucherMessage!,
                              style: sans(
                                12,
                                color: _discount > 0 ? Colors.green : BC.danger,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Metode Pembayaran',
                      style: serif(17, w: FontWeight.w700)),
                  const SizedBox(height: 10),
                  BcCard(
                    radius: 16,
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      children: [
                        _PayOption(
                          icon: Icons.credit_card,
                          title: 'Kartu Kredit / Debit',
                          subtitle: 'Visa, Mastercard, GPN',
                          selected: _method == 0,
                          onTap: () => setState(() => _method = 0),
                        ),
                        const SizedBox(height: 6),
                        _PayOption(
                          icon: Icons.payments_outlined,
                          title: 'Transfer Bank',
                          subtitle: 'BCA, Mandiri, BNI',
                          selected: _method == 1,
                          onTap: () => setState(() => _method = 1),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Ringkasan Pembayaran',
                      style: serif(17, w: FontWeight.w700)),
                  const SizedBox(height: 10),
                  BcCard(
                    radius: 16,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _PayRow('Subtotal ($_count item)', rp(_subtotal)),
                        const SizedBox(height: 12),
                        _PayRow('Ongkos Kirim', rp(AppConfig.shippingCost)),
                        const SizedBox(height: 12),
                        if (_discount > 0) ...[
                          _PayRow('Diskon Voucher', '-${rp(_discount)}'),
                          const SizedBox(height: 12),
                        ],
                        const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(height: 1, color: BC.border)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Total Pembayaran',
                                style: serif(14.5, w: FontWeight.w700)),
                            Text(rp(_total),
                                style: serif(14.5,
                                    w: FontWeight.w700, color: BC.gold)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              decoration: const BoxDecoration(
                color: BC.cream,
                border: Border(top: BorderSide(color: BC.border)),
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Total', style: sans(11.5, color: BC.muted)),
                      Text(rp(_total), style: sans(17, w: FontWeight.w800)),
                    ],
                  ),
                  const Spacer(),
                  BcButton(
                    label: 'Bayar Sekarang',
                    trailingIcon: Icons.arrow_forward,
                    style: BcButtonStyle.gold,
                    expand: false,
                    radius: 28,
                    height: 50,
                    fontSize: 14,
                    loading: _submitting,
                    onPressed: _submitting || selectedAddress?.id == null
                        ? null
                        : _pay,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final CartItem item;
  const _SummaryItem({required this.item});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 64,
          height: 64,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ProductImage(product: item.product),
                Positioned(top: 4, left: 4, child: TagChip(item.product.tag)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: sans(13, w: FontWeight.w700)),
              const SizedBox(height: 2),
              Text('Ukuran ${item.size} • ${item.qty} pcs',
                  style: sans(11.5, color: BC.muted)),
              const SizedBox(height: 2),
              Text(rp(item.lineTotal),
                  style: sans(13, w: FontWeight.w800, color: BC.gold)),
            ],
          ),
        ),
      ],
    );
  }
}

class _PayOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  const _PayOption(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF6EFE2) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: selected ? Colors.white : BC.chip,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 22, color: selected ? BC.gold : BC.brown),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: sans(13.5, w: FontWeight.w700)),
                  Text(subtitle, style: sans(11.5, color: BC.muted)),
                ],
              ),
            ),
            if (selected) const Icon(Icons.check, size: 18, color: BC.ink),
          ],
        ),
      ),
    );
  }
}

class _PayRow extends StatelessWidget {
  final String left;
  final String right;
  const _PayRow(this.left, this.right);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(left, style: sans(12.5)),
        Text(right, style: sans(12.5, color: BC.ink)),
      ],
    );
  }
}
