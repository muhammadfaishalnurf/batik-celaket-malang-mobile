import 'package:flutter/widgets.dart';
import 'package:batik_celaket/features/store_logo/repositories/store_logo_repository.dart';

class StoreLogoViewModel extends ChangeNotifier with WidgetsBindingObserver {
  StoreLogoViewModel(this._repository) {
    WidgetsBinding.instance.addObserver(this);
  }

  final StoreLogoRepository _repository;
  String? logoUrl;
  bool loading = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) load();
  }

  Future<void> load() async {
    if (loading) return;
    loading = true;
    try {
      logoUrl = await _repository.getLogoUrl();
    } catch (exception) {
      debugPrint('Gagal memuat logo toko: $exception');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
