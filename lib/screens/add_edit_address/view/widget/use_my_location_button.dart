import 'package:bagisto_app_demo/utils/address_location_holder.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:location/location.dart' as loc;
import 'package:url_launcher/url_launcher.dart';

/// Botón "Usar mi ubicación actual": toma el GPS, completa calle, ciudad y
/// código postal con geocodificación inversa y guarda las coordenadas.
class UseMyLocationButton extends StatefulWidget {
  final TextEditingController street1Controller;
  final TextEditingController cityController;
  final TextEditingController zipCodeController;
  final TextEditingController stateNameController;

  const UseMyLocationButton({
    super.key,
    required this.street1Controller,
    required this.cityController,
    required this.zipCodeController,
    required this.stateNameController,
  });

  @override
  State<UseMyLocationButton> createState() => _UseMyLocationButtonState();
}

class _UseMyLocationButtonState extends State<UseMyLocationButton> {
  bool _loading = false;

  void _msg(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _useLocation() async {
    setState(() => _loading = true);
    try {
      final location = loc.Location();

      var serviceEnabled = await location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await location.requestService();
        if (!serviceEnabled) {
          _msg('Activa el GPS del teléfono para usar tu ubicación.');
          return;
        }
      }

      var permission = await location.hasPermission();
      if (permission == loc.PermissionStatus.denied) {
        permission = await location.requestPermission();
      }
      if (permission != loc.PermissionStatus.granted &&
          permission != loc.PermissionStatus.grantedLimited) {
        _msg('Necesitamos permiso de ubicación para usar este botón.');
        return;
      }

      final data = await location.getLocation();
      final lat = data.latitude;
      final lng = data.longitude;
      if (lat == null || lng == null) {
        _msg('No se pudo obtener tu ubicación. Intenta de nuevo.');
        return;
      }

      AddressLocationHolder.latitude = lat;
      AddressLocationHolder.longitude = lng;

      try {
        final marks = await placemarkFromCoordinates(lat, lng);
        if (marks.isNotEmpty) {
          final p = marks.first;
          final street = [p.street, p.subLocality]
              .where((e) => (e ?? '').trim().isNotEmpty)
              .join(', ');
          if (street.isNotEmpty) widget.street1Controller.text = street;
          final city = p.locality ?? p.subAdministrativeArea ?? '';
          if (city.isNotEmpty) widget.cityController.text = city;
          if ((p.postalCode ?? '').isNotEmpty) {
            widget.zipCodeController.text = p.postalCode!;
          }
          if ((p.administrativeArea ?? '').isNotEmpty) {
            widget.stateNameController.text = p.administrativeArea!;
          }
        }
      } catch (_) {
        // Sin geocodificación igual guardamos las coordenadas.
      }

      if (mounted) {
        setState(() {});
        _msg('Ubicación guardada. Revisa que la dirección sea correcta.');
      }
    } catch (e) {
      _msg('No se pudo obtener la ubicación.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openMap() async {
    final lat = AddressLocationHolder.latitude;
    final lng = AddressLocationHolder.longitude;
    if (lat == null || lng == null) return;
    await launchUrl(
      Uri.parse(
          'https://www.openstreetmap.org/?mlat=$lat&mlon=$lng#map=17/$lat/$lng'),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF0F4C81);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _loading ? null : _useLocation,
              icon: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.my_location, color: blue),
              label: Text(
                _loading ? 'Buscando ubicación...' : 'Usar mi ubicación actual',
                style: const TextStyle(color: blue, fontWeight: FontWeight.w600),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: blue),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          if (AddressLocationHolder.hasValue)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, size: 16, color: Colors.green),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Ubicación guardada (${AddressLocationHolder.latitude!.toStringAsFixed(5)}, ${AddressLocationHolder.longitude!.toStringAsFixed(5)})',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  TextButton(
                      onPressed: _openMap, child: const Text('Ver en mapa')),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
