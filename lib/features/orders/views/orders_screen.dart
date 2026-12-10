import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:batik_celaket/core/theme.dart';
import 'package:batik_celaket/core/api_client.dart';
import 'package:batik_celaket/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:batik_celaket/features/shared/models/models.dart';
import 'package:batik_celaket/features/orders/viewmodels/orders_viewmodel.dart';
import 'package:batik_celaket/features/orders/models/order.dart';
import 'package:batik_celaket/features/reviews/viewmodels/reviews_viewmodel.dart';
import 'package:batik_celaket/widgets/batik_art.dart';
import 'package:batik_celaket/widgets/common.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key, this.initialFilter});

  final OrderStatus? initialFilter;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen>
    with WidgetsBindingObserver {
  OrderStatus? _filter;
  final Set<int> _updatingOrders = {};

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refreshOrders();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshOrders();
  }

  static const _chips = <(String, OrderStatus?)>[
    ('Semua', null),
    ('Menunggu Pembayaran', OrderStatus.menungguPembayaran),
    ('Diproses', OrderStatus.diproses),
    ('Dikirim', OrderStatus.dikirim),
    ('Selesai', OrderStatus.selesai),
    ('Dibatalkan', OrderStatus.dibatalkan),
  ];

  Future<void> _refreshOrders() async {
    final token = context.read<AuthViewModel>().token;
    if (token == null) return;
    final error = await context.read<OrdersViewModel>().load(token);
    if (error != null && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _openPayment(Order order) async {
    final uri = Uri.tryParse(order.paymentUrl ?? '');
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Tautan pembayaran tidak tersedia. Coba muat ulang pesanan.')),
        );
      }
    }
  }

  Future<void> _changeOrder({
    required Order order,
    required String confirmation,
    required Future<ApiResponse> Function(int id, String token) action,
  }) async {
    final id = order.id;
    final token = context.read<AuthViewModel>().token;
    if (id == null || token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Data pesanan tidak lengkap. Muat ulang pesanan.')),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        backgroundColor: BC.cream,
        title: Text('Konfirmasi', style: serif(19, w: FontWeight.w700)),
        content:
            Text(confirmation, style: sans(13, color: BC.muted, height: 1.5)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Kembali')),
          TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Ya, lanjutkan')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _updatingOrders.add(id));
    final response = await action(id, token);
    if (!mounted) return;
    if (!response.ok) {
      setState(() => _updatingOrders.remove(id));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response.firstError)),
      );
      return;
    }
    final error = await context.read<OrdersViewModel>().load(token);
    if (!mounted) return;
    setState(() => _updatingOrders.remove(id));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Status pesanan berhasil diperbarui.')),
    );
  }

  Future<void> _cancelOrder(Order order) => _changeOrder(
        order: order,
        confirmation:
            'Batalkan pesanan #${order.number}? Pembatalan hanya bisa dilakukan sebelum pembayaran berhasil.',
        action: (id, token) =>
            context.read<OrdersViewModel>().cancelOrder(id, token),
      );

  Future<void> _confirmReceived(Order order) => _changeOrder(
        order: order,
        confirmation:
            'Konfirmasi bahwa pesanan #${order.number} sudah diterima? Status pesanan akan menjadi Selesai.',
        action: (id, token) =>
            context.read<OrdersViewModel>().confirmReceived(id, token),
      );

  Future<void> _reviewProduct(OrderLine line) async {
    final orderItemId = line.orderItemId;
    final token = context.read<AuthViewModel>().token;
    if (orderItemId == null || token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Data produk pesanan tidak lengkap. Muat ulang.')),
      );
      return;
    }
    final controller = TextEditingController();
    var rating = 5;
    var submitting = false;
    String? error;
    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: BC.cream,
          title: Text('Ulas ${line.product.name}',
              style: serif(18, w: FontWeight.w700)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var value = 1; value <= 5; value++)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: submitting
                          ? null
                          : () => setDialogState(() => rating = value),
                      icon: Icon(
                        value <= rating ? Icons.star : Icons.star_border,
                        color: BC.gold,
                      ),
                    ),
                ],
              ),
              TextField(
                controller: controller,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Ceritakan pengalamanmu',
                  alignLabelWithHint: true,
                ),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(error!, style: sans(12, color: BC.danger)),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: submitting ? null : () => Navigator.pop(dialog, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: submitting
                  ? null
                  : () async {
                      if (controller.text.trim().isEmpty) {
                        setDialogState(
                            () => error = 'Tulis ulasan sebelum mengirim.');
                        return;
                      }
                      setDialogState(() {
                        submitting = true;
                        error = null;
                      });
                      final response =
                          await context.read<ReviewsViewModel>().submit(
                                orderItemId: orderItemId,
                                rating: rating,
                                comment: controller.text.trim(),
                                token: token,
                              );
                      if (!dialog.mounted) return;
                      if (response.ok) {
                        Navigator.pop(dialog, true);
                      } else {
                        setDialogState(() {
                          submitting = false;
                          error = response.firstError;
                        });
                      }
                    },
              child: submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Kirim'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (submitted != true || !mounted) return;
    await context.read<OrdersViewModel>().load(token);
  }

  void _showDetail(Order o) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: BC.cream,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pesanan #${o.number}',
                  style: serif(19, w: FontWeight.w700)),
              const SizedBox(height: 2),
              Text('${o.dateText}  •  ${o.status.label}',
                  style: sans(12, color: BC.muted)),
              const SizedBox(height: 16),
              for (final l in o.lines)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                                '${l.product.name}\nUkuran ${l.size} • ${l.qty} pcs',
                                style: sans(12.5, height: 1.5)),
                          ),
                          Text(rp(l.product.price * l.qty),
                              style: sans(12.5,
                                  w: FontWeight.w700, color: BC.gold)),
                        ],
                      ),
                      if (o.status == OrderStatus.selesai) ...[
                        const SizedBox(height: 4),
                        Align(
                          alignment: Alignment.centerRight,
                          child: l.reviewed
                              ? Text('Sudah diulas',
                                  style: sans(11, color: BC.muted))
                              : TextButton.icon(
                                  onPressed: () => _reviewProduct(l),
                                  icon: const Icon(Icons.rate_review_outlined,
                                      size: 16),
                                  label: const Text('Beri ulasan'),
                                ),
                        ),
                      ],
                    ],
                  ),
                ),
              if (o.shipment != null) ...[
                const Divider(color: BC.border),
                Text('Pengiriman', style: sans(13, w: FontWeight.w700)),
                const SizedBox(height: 5),
                Text(
                  '${o.shipment!.carrier} • ${o.shipment!.trackingNumber}',
                  style: sans(12, color: BC.ink),
                ),
                if (o.shipment!.shippedAt != null)
                  Text(
                    'Dikirim ${_formatShipmentDate(o.shipment!.shippedAt!)}',
                    style: sans(11, color: BC.muted),
                  ),
              ],
              const Divider(color: BC.border),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total', style: serif(15, w: FontWeight.w700)),
                  Text(rp(o.total),
                      style: serif(15, w: FontWeight.w700, color: BC.gold)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<OrdersViewModel>();
    final list = _filter == null
        ? ctrl.orders
        : ctrl.orders.where((o) => o.status == _filter).toList();
    return Column(
      children: [
        if (ctrl.loading) const LinearProgressIndicator(),
        if (ctrl.error != null)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: BC.dangerBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                    child:
                        Text(ctrl.error!, style: sans(12, color: BC.danger))),
                TextButton(
                  onPressed: _refreshOrders,
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        const BcTopBar(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refreshOrders,
            child: Container(
              color: BC.page,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                children: [
                  Text('Pesanan Saya', style: serif(24, w: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(
                      'Pantau status pembelian dan pengiriman produk batik favoritmu.',
                      style: sans(12.5, color: BC.muted, height: 1.5)),
                  const SizedBox(height: 14),
                  BcCard(
                    radius: 16,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Total Pesanan',
                                style: sans(13.5, w: FontWeight.w700)),
                            const SizedBox(height: 2),
                            Text('${ctrl.total}',
                                style: serif(28,
                                    w: FontWeight.w700, color: BC.gold)),
                          ],
                        ),
                        const Spacer(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                  color: const Color(0xFFF8EFD2),
                                  borderRadius: BorderRadius.circular(14)),
                              child: Text(
                                  '${ctrl.shippingCount} Sedang Dikirim',
                                  style: sans(11,
                                      w: FontWeight.w700,
                                      color: const Color(0xFFB8861B))),
                            ),
                            const SizedBox(height: 14),
                            Text('Terakhir diperbarui hari ini',
                                style: sans(11, color: BC.muted)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 42,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _chips.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, i) {
                        final selected = _filter == _chips[i].$2;
                        return GestureDetector(
                          onTap: () => setState(() => _filter = _chips[i].$2),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected ? BC.gold : Colors.white,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                  color: selected ? BC.gold : BC.border),
                            ),
                            child: Text(_chips[i].$1,
                                style: sans(13, w: FontWeight.w700)),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (list.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                          child: Text('Belum ada pesanan di kategori ini.',
                              style: sans(13, color: BC.muted))),
                    ),
                  for (final o in list) ...[
                    _OrderCard(
                      order: o,
                      onDetail: () => _showDetail(o),
                      onPayment: () => _openPayment(o),
                      onCancel: () => _cancelOrder(o),
                      onConfirmReceived: () => _confirmReceived(o),
                      busy: o.id != null && _updatingOrders.contains(o.id),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback onDetail;
  final VoidCallback onPayment;
  final VoidCallback onCancel;
  final VoidCallback onConfirmReceived;
  final bool busy;
  const _OrderCard({
    required this.order,
    required this.onDetail,
    required this.onPayment,
    required this.onCancel,
    required this.onConfirmReceived,
    required this.busy,
  });

  @override
  Widget build(BuildContext context) {
    if (order.lines.isEmpty) {
      return BcCard(
        radius: 16,
        child: Text('Data produk pesanan tidak tersedia.',
            style: sans(12, color: BC.muted)),
      );
    }
    final first = order.lines.first;
    final extra = order.lines.length - 1;
    late List<Widget> actions;
    switch (order.status) {
      case OrderStatus.dikirim:
        actions = [
          BcButton(
              label: busy ? 'Memproses...' : 'Pesanan Diterima',
              style: BcButtonStyle.gold,
              expand: false,
              height: 38,
              radius: 20,
              fontSize: 12,
              onPressed: busy ? null : onConfirmReceived),
          BcButton(
              label: 'Detail',
              style: BcButtonStyle.light,
              expand: false,
              height: 38,
              radius: 20,
              fontSize: 12,
              onPressed: busy ? null : onDetail),
        ];
        break;
      case OrderStatus.menungguPembayaran:
        actions = [
          BcButton(
              label: busy ? 'Memproses...' : 'Bayar Sekarang',
              style: BcButtonStyle.gold,
              expand: false,
              height: 38,
              radius: 20,
              fontSize: 12,
              onPressed: busy ? null : onPayment),
          BcButton(
              label: 'Batalkan',
              style: BcButtonStyle.light,
              expand: false,
              height: 38,
              radius: 20,
              fontSize: 12,
              onPressed: busy ? null : onCancel),
          BcButton(
              label: 'Detail',
              style: BcButtonStyle.light,
              expand: false,
              height: 38,
              radius: 20,
              fontSize: 12,
              onPressed: busy ? null : onDetail),
        ];
        break;
      case OrderStatus.diproses:
      case OrderStatus.selesai:
      case OrderStatus.dibatalkan:
        actions = [
          BcButton(
              label: 'Detail',
              style: BcButtonStyle.light,
              expand: false,
              height: 38,
              radius: 20,
              fontSize: 12,
              onPressed: onDetail),
        ];
        break;
    }

    return BcCard(
      radius: 16,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Pesanan #${order.number}',
                        style: sans(12.5, w: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(order.dateText, style: sans(11.5, color: BC.muted)),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                    color: const Color(0xFFF6EFE2),
                    borderRadius: BorderRadius.circular(14)),
                child: Text(order.status.label,
                    style: sans(11,
                        w: FontWeight.w700, color: const Color(0xFFB8861B))),
              ),
            ],
          ),
          if (order.shipment != null) ...[
            const SizedBox(height: 6),
            Text(
              'Kurir ${order.shipment!.carrier} • Resi ${order.shipment!.trackingNumber}',
              style: sans(11, color: BC.muted),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ProductImage(product: first.product),
                      Positioned(
                          top: 4, left: 4, child: TagChip(first.product.tag)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(first.product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: sans(13, w: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(
                      'Ukuran ${first.size} • ${first.qty} pcs${extra > 0 ? '  (+$extra produk lain)' : ''}',
                      style: sans(11.5, color: BC.muted),
                    ),
                    const SizedBox(height: 2),
                    Text(rp(first.product.price),
                        style: sans(13, w: FontWeight.w800, color: BC.gold)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text('Total ${rp(order.total)}',
                    style: sans(12, color: BC.muted)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: actions,
            ),
          ),
        ],
      ),
    );
  }
}

String _formatShipmentDate(DateTime date) {
  final local = date.toLocal();
  return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year}';
}
