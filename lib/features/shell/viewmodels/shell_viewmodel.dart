import 'package:flutter/foundation.dart';
import 'package:batik_celaket/features/shell/repositories/shell_repository.dart';

/// Menyimpan tab aktif pada navigasi bawah (0 Beranda … 4 Tentang Kami).
class ShellViewModel extends ChangeNotifier {
  ShellViewModel(this._repository);

  final ShellRepository _repository;
  int get index => _repository.index;

  void goTo(int i) {
    if (index == i) return;
    _repository.selectTab(i);
    notifyListeners();
  }
}
