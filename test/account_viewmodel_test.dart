import 'package:flutter_test/flutter_test.dart';
import 'package:batik_celaket/core/api_client.dart';
import 'package:batik_celaket/features/account/models/address.dart';
import 'package:batik_celaket/features/account/repositories/account_repository.dart';
import 'package:batik_celaket/features/account/viewmodels/account_viewmodel.dart';

class _AddressRepository extends AccountRepository {
  _AddressRepository(this.response);

  final ApiResponse response;
  bool loaded = false;

  @override
  Future<ApiResponse> saveAddress(
    SavedAddress address,
    String token, {
    int? id,
  }) async =>
      response;

  @override
  Future<List<SavedAddress>> loadAddresses(String token) async {
    loaded = true;
    return [];
  }
}

void main() {
  test('saved address appears immediately and only one address is primary',
      () async {
    final repository = _AddressRepository(
      const ApiResponse(
        ok: true,
        status: 201,
        message: 'Alamat berhasil disimpan.',
        data: {
          'address': {
            'id': 8,
            'label': 'Kantor',
            'recipientName': 'Dewi',
            'phone': '08123456789',
            'province': 'Jawa Timur',
            'city': 'Malang',
            'postalCode': '65112',
            'address': 'Jl. Celaket',
            'isDefault': true,
          },
        },
      ),
    );
    final viewModel = AccountViewModel(repository)
      ..addresses = [
        const SavedAddress(
          id: 4,
          label: 'Rumah',
          recipientName: 'Dewi',
          phone: '08123456789',
          province: 'Jawa Timur',
          city: 'Malang',
          postalCode: '65112',
          address: 'Jl. Rumah',
          isDefault: true,
        ),
      ];

    final result = await viewModel.saveAddress(
      const SavedAddress(
        label: 'Kantor',
        recipientName: 'Dewi',
        phone: '08123456789',
        province: 'Jawa Timur',
        city: 'Malang',
        postalCode: '65112',
        address: 'Jl. Celaket',
        isDefault: true,
      ),
      'token',
    );

    expect(result.ok, isTrue);
    expect(repository.loaded, isFalse);
    expect(viewModel.addresses, hasLength(2));
    expect(viewModel.addresses.where((address) => address.isDefault),
        hasLength(1));
    expect(viewModel.addresses.first.id, 8);
  });
}
