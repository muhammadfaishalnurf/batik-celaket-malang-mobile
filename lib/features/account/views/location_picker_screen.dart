import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

class SelectedAddressLocation {
  final String address;
  final String city;
  final String province;
  final String postalCode;

  const SelectedAddressLocation({
    required this.address,
    required this.city,
    required this.province,
    required this.postalCode,
  });
}

class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key});

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  static const _malang = LatLng(-7.9666, 112.6326);

  final MapController _mapController = MapController();
  LatLng _center = _malang;
  bool _locating = false;
  bool _resolving = false;
  String? _error;

  Future<void> _useCurrentLocation() async {
    setState(() {
      _locating = true;
      _error = null;
    });
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw Exception('Aktifkan layanan lokasi/GPS pada perangkat.');
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        throw Exception(
            'Izin lokasi ditolak. Anda masih dapat memilih titik pada peta.');
      }
      if (permission == LocationPermission.deniedForever) {
        throw Exception(
            'Izin lokasi dinonaktifkan. Aktifkan dari pengaturan aplikasi.');
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 20),
      );
      final point = LatLng(position.latitude, position.longitude);
      if (!mounted) return;
      setState(() => _center = point);
      _mapController.move(point, 17);
      await _useSelectedPoint();
    } catch (error) {
      if (mounted) {
        setState(
            () => _error = error.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _useSelectedPoint() async {
    setState(() {
      _resolving = true;
      _error = null;
    });
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'format': 'jsonv2',
        'lat': _center.latitude.toStringAsFixed(7),
        'lon': _center.longitude.toStringAsFixed(7),
        'zoom': '18',
        'addressdetails': '1',
      });
      final response = await http.get(uri, headers: {
        'User-Agent': 'BatikCelaketMobile/1.6.0 (com.batikcelaket.batik_celaket)',
        'Accept': 'application/json',
      }).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw Exception(
            'Pencarian alamat gagal (HTTP ${response.statusCode}). Coba lagi.');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> || decoded['address'] is! Map) {
        throw Exception(
            'Alamat untuk titik ini tidak ditemukan. Geser pin ke lokasi lain.');
      }
      final address = Map<String, dynamic>.from(decoded['address'] as Map);
      final street = _firstNonEmpty([
        [address['house_number'], address['road']]
            .whereType<String>()
            .where((part) => part.trim().isNotEmpty)
            .join(' '),
        address['pedestrian'],
        address['footway'],
        address['path'],
        address['building'],
        address['amenity'],
      ]);
      final area = _firstNonEmpty([
        address['neighbourhood'],
        address['suburb'],
        address['quarter'],
        address['city_district'],
        address['village'],
      ]);
      final fullAddress =
          [street, area].where((part) => part.isNotEmpty).join(', ');
      final city = _firstNonEmpty([
        address['city'],
        address['town'],
        address['municipality'],
        address['village'],
        address['county'],
      ]);
      final province = _firstNonEmpty([
        address['state'],
        address['province'],
        address['region'],
      ]);
      final postalCode = _firstNonEmpty([address['postcode']]);
      if (fullAddress.isEmpty && city.isEmpty && province.isEmpty) {
        throw Exception(
            'Alamat administratif tidak tersedia untuk titik ini. Geser pin atau isi alamat manual.');
      }

      if (!mounted) return;
      Navigator.of(context).pop(SelectedAddressLocation(
        address: fullAddress.isEmpty
            ? (decoded['display_name']?.toString() ?? '')
            : fullAddress,
        city: city,
        province: province,
        postalCode: postalCode,
      ));
    } catch (error) {
      if (mounted) {
        setState(
            () => _error = error.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _resolving = false);
    }
  }

  String _firstNonEmpty(Iterable<dynamic> values) {
    for (final value in values) {
      if (value is String && value.trim().isNotEmpty) return value.trim();
    }
    return '';
  }

  Future<void> _openOpenStreetMapCopyright() async {
    final uri = Uri.parse('https://www.openstreetmap.org/copyright');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
        mounted) {
      setState(() =>
          _error = 'Tidak dapat membuka informasi atribusi OpenStreetMap.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Titik Alamat'),
        actions: [
          IconButton(
            tooltip: 'Gunakan lokasi saat ini',
            onPressed: _locating || _resolving ? null : _useCurrentLocation,
            icon: _locating
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _center,
                    initialZoom: 15,
                    onPositionChanged: (position, hasGesture) {
                      if (hasGesture && position.center != null) {
                        _center = position.center!;
                      }
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.batikcelaket.batik_celaket',
                    ),
                  ],
                ),
                const IgnorePointer(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 34),
                      child: Icon(
                        Icons.location_pin,
                        color: Color(0xFF9A2F24),
                        size: 52,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 8,
                  left: 8,
                  child: Material(
                    color: const Color.fromRGBO(255, 255, 255, 0.9),
                    borderRadius: BorderRadius.circular(4),
                    child: InkWell(
                      onTap: _openOpenStreetMapCopyright,
                      child: const Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        child: Text(
                          '© OpenStreetMap contributors',
                          style: TextStyle(fontSize: 11, color: Colors.black87),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Geser peta hingga pin berada tepat di lokasi alamat. Saat Anda menekan Gunakan titik ini, koordinat dikirim ke OpenStreetMap untuk mencari alamat. Daerah dan kode pos terisi otomatis jika tersedia.',
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _locating || _resolving ? null : _useSelectedPoint,
                  icon: _resolving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check),
                  label: Text(
                      _resolving ? 'Mencari alamat…' : 'Gunakan titik ini'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
