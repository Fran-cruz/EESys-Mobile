import 'package:bagisto_app_demo/utils/address_location_holder.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:location/location.dart' as loc;
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:bagisto_app_demo/services/api_client.dart';
import 'leaflet_html.dart';
import 'location_picker_screen.dart';

/// Botón "Usar mi ubicación actual": toma el GPS, completa calle, ciudad y
/// código postal con geocodificación inversa y guarda las coordenadas.
class UseMyLocationButton extends StatefulWidget {
  final TextEditingController street1Controller;
  final TextEditingController cityController;
  final TextEditingController zipCodeController;
  final TextEditingController stateNameController;
  final String? addressId; // al editar: carga el pin guardado

  const UseMyLocationButton({
    this.addressId,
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

  @override
  void initState() {
    super.initState();
    final id = widget.addressId;
    if (id != null && id.isNotEmpty) {
      ApiClient().getAddressAdditional(id).then((point) {
        if (!mounted || point == null) return;
        if (AddressLocationHolder.hasValue || AddressLocationHolder.cleared) {
          return; // el usuario ya cambió algo
        }
        final lat = (point['latitude'] as num?)?.toDouble();
        final lng = (point['longitude'] as num?)?.toDouble();
        if (lat != null && lng != null) {
          setState(() => AddressLocationHolder.load(lat, lng));
        }
      });
    }
  }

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

      AddressLocationHolder.set(lat, lng);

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

  Future<void> _pickOnMap() async {
    final result = await Navigator.push<List<double>>(
      context,
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(
          initialLat: AddressLocationHolder.latitude,
          initialLng: AddressLocationHolder.longitude,
        ),
      ),
    );
    if (result != null && result.length == 2 && mounted) {
      setState(() => AddressLocationHolder.set(result[0], result[1]));
    }
  }

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF0F4C81);
    final lat = AddressLocationHolder.latitude;
    final lng = AddressLocationHolder.longitude;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (lat != null && lng != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  height: 170,
                  child: IgnorePointer(
                    child: InAppWebView(
                      key: ValueKey('map-$lat-$lng'),
                      initialData: InAppWebViewInitialData(
                        data: leafletHtml(lat: lat, lng: lng),
                        baseUrl: WebUri('https://localhost/'),
                      ),
                      initialSettings:
                          InAppWebViewSettings(javaScriptEnabled: true),
                    ),
                  ),
                ),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _loading ? null : _useLocation,
                  icon: _loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.my_location, color: blue),
                  label: Text(_loading ? 'Buscando...' : 'Mi ubicación',
                      style: const TextStyle(
                          color: blue, fontWeight: FontWeight.w600)),
                  style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: blue),
                      padding: const EdgeInsets.symmetric(vertical: 12)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickOnMap,
                  icon: const Icon(Icons.map_outlined, color: blue),
                  label: const Text('Elegir en mapa',
                      style: TextStyle(
                          color: blue, fontWeight: FontWeight.w600)),
                  style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: blue),
                      padding: const EdgeInsets.symmetric(vertical: 12)),
                ),
              ),
            ],
          ),
          if (lat != null && lng != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(AddressLocationHolder.remove),
                icon: const Icon(Icons.location_off_outlined, size: 18),
                label: const Text('Quitar ubicación del mapa'),
              ),
            )
          else
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'Opcional: puedes guardar la dirección sin pin en el mapa.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ),
        ],
      ),
    );
  }
}
