import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:batik_celaket/core/theme.dart';
import 'package:batik_celaket/features/account/models/address.dart';
import 'package:batik_celaket/features/account/viewmodels/account_viewmodel.dart';
import 'package:batik_celaket/features/account/views/location_picker_screen.dart';
import 'package:batik_celaket/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:batik_celaket/widgets/common.dart';

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});

  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final token = context.read<AuthViewModel>().token;
    if (token != null) {
      await context.read<AccountViewModel>().loadAddresses(token);
    }
  }

  Future<void> _editAddress([SavedAddress? address]) async {
    final token = context.read<AuthViewModel>().token;
    if (token == null) return;
    final formKey = GlobalKey<FormState>();
    final fields = <String, TextEditingController>{
      'label': TextEditingController(text: address?.label ?? ''),
      'recipientName':
          TextEditingController(text: address?.recipientName ?? ''),
      'phone': TextEditingController(text: address?.phone ?? ''),
      'province': TextEditingController(text: address?.province ?? ''),
      'city': TextEditingController(text: address?.city ?? ''),
      'postalCode': TextEditingController(text: address?.postalCode ?? ''),
      'address': TextEditingController(text: address?.address ?? ''),
    };
    var isDefault = address?.isDefault ?? false;
    final result = await showDialog<SavedAddress>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: BC.cream,
          title: Text(address == null ? 'Tambah Alamat' : 'Ubah Alamat',
              style: serif(19, w: FontWeight.w700)),
          content: SizedBox(
            width: 420,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final selected = await Navigator.of(dialogContext)
                              .push<SelectedAddressLocation>(
                            MaterialPageRoute(
                              builder: (_) => const LocationPickerScreen(),
                            ),
                          );
                          if (selected == null) return;
                          setDialogState(() {
                            fields['address']!.text = selected.address;
                            fields['city']!.text = selected.city;
                            fields['province']!.text = selected.province;
                            fields['postalCode']!.text = selected.postalCode;
                          });
                          if (selected.postalCode.isEmpty &&
                              dialogContext.mounted) {
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Alamat terisi, tetapi kode pos tidak ditemukan otomatis. Silakan isi kode pos secara manual.',
                                ),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.map_outlined),
                        label: const Text('Pilih titik di peta'),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Pilih titik alamat untuk mengisi daerah dan kode pos otomatis.',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                    for (final entry in fields.entries)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: TextFormField(
                          controller: entry.value,
                          maxLines: entry.key == 'address' ? 3 : 1,
                          decoration: InputDecoration(
                            labelText: switch (entry.key) {
                              'label' => 'Label (Rumah/Kantor)',
                              'recipientName' => 'Nama penerima',
                              'phone' => 'Nomor telepon',
                              'province' => 'Provinsi',
                              'city' => 'Kota/Kabupaten',
                              'postalCode' => 'Kode pos',
                              _ => 'Alamat lengkap',
                            },
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Wajib diisi'
                                  : null,
                        ),
                      ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Jadikan alamat utama'),
                      value: isDefault,
                      onChanged: (value) =>
                          setDialogState(() => isDefault = value ?? false),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.pop(
                  dialogContext,
                  SavedAddress(
                    id: address?.id,
                    label: fields['label']!.text.trim(),
                    recipientName: fields['recipientName']!.text.trim(),
                    phone: fields['phone']!.text.trim(),
                    province: fields['province']!.text.trim(),
                    city: fields['city']!.text.trim(),
                    postalCode: fields['postalCode']!.text.trim(),
                    address: fields['address']!.text.trim(),
                    isDefault: isDefault,
                  ),
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    for (final controller in fields.values) {
      controller.dispose();
    }
    if (result == null || !mounted) return;
    setState(() => _saving = true);
    final response = await context
        .read<AccountViewModel>()
        .saveAddress(result, token, id: address?.id);
    if (!mounted) return;
    setState(() => _saving = false);
    if (!response.ok) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(response.firstError)));
    }
  }

  Future<void> _deleteAddress(SavedAddress address) async {
    final id = address.id;
    final token = context.read<AuthViewModel>().token;
    if (id == null || token == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus alamat?'),
        content: const Text('Alamat ini akan dihapus dari akun Anda.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    setState(() => _saving = true);
    final response =
        await context.read<AccountViewModel>().deleteAddress(id, token);
    if (!mounted) return;
    setState(() => _saving = false);
    if (!response.ok) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(response.firstError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AccountViewModel>();
    return Scaffold(
      backgroundColor: BC.page,
      appBar: AppBar(
        title: Text('Alamat Tersimpan', style: serif(19, w: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: 'Tambah alamat',
            onPressed: _saving || account.addressesLoading
                ? null
                : () => _editAddress(),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (account.addressesLoading || _saving)
              const LinearProgressIndicator(),
            if (account.addressesError != null)
              _LoadError(message: account.addressesError!, onRetry: _load),
            if (!account.addressesLoading &&
                account.addressesError == null &&
                account.addresses.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 36),
                child: Center(
                  child: Text('Belum ada alamat tersimpan.',
                      style: sans(13, color: BC.muted)),
                ),
              ),
            for (final address in account.addresses)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: BcCard(
                  radius: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(address.label,
                                style: sans(14, w: FontWeight.w700)),
                          ),
                          if (address.isDefault)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF6EFE2),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text('UTAMA',
                                  style: sans(10,
                                      w: FontWeight.w800, color: BC.gold)),
                            ),
                          PopupMenuButton<String>(
                            onSelected: (value) => value == 'edit'
                                ? _editAddress(address)
                                : _deleteAddress(address),
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'edit', child: Text('Ubah')),
                              PopupMenuItem(
                                  value: 'delete', child: Text('Hapus')),
                            ],
                          ),
                        ],
                      ),
                      Text(address.recipientName,
                          style: sans(13, w: FontWeight.w600)),
                      Text(address.phone, style: sans(12, color: BC.muted)),
                      const SizedBox(height: 8),
                      Text(address.fullAddress,
                          style: sans(12, color: BC.ink, height: 1.5)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed:
            _saving || account.addressesLoading ? null : () => _editAddress(),
        backgroundColor: BC.brown,
        foregroundColor: BC.goldLight,
        icon: const Icon(Icons.add),
        label: const Text('Tambah alamat'),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _LoadError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(message, style: sans(13, color: BC.danger)),
          TextButton(onPressed: onRetry, child: const Text('Coba lagi')),
        ],
      );
}
