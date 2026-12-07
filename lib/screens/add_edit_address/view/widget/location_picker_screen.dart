import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:location/location.dart' as loc;
import 'leaflet_html.dart';

/// Pantalla completa con mapa Leaflet: toca el mapa para colocar o mover el pin.
/// Devuelve `[lat, lng]` (List<double>) al confirmar, o `null` si se cancela.
class LocationPickerScreen extends StatefulWidget {
  final double? initialLat;
  final double? initialLng;
  const LocationPickerScreen({super.key, this.initialLat, this.initialLng});

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  InAppWebViewController? _controller;
  double? _lat;
  double? _lng;
  bool _locating = false;

  @override
  void initState() {
    _lat = widget.initialLat;
    _lng = widget.initialLng;
    super.initState();
  }

  Future<void> _goToMyLocation() async {
    setState(() => _locating = true);
    try {
      final location = loc.Location();
      var enabled = await location.serviceEnabled();
      if (!enabled) enabled = await location.requestService();
      if (!enabled) return;

      var permission = await location.hasPermission();
      if (permission == loc.PermissionStatus.denied) {
        permission = await location.requestPermission();
      }
      if (permission != loc.PermissionStatus.granted &&
          permission != loc.PermissionStatus.grantedLimited) {
        return;
      }

      final data = await location.getLocation();
      if (data.latitude == null || data.longitude == null) return;
      await _controller?.evaluateJavascript(
          source: 'setPin(${data.latitude}, ${data.longitude}, true);');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Elegir ubicación'),
      ),
      body: Stack(
        children: [
          InAppWebView(
            initialData: InAppWebViewInitialData(
              data: leafletHtml(
                  lat: widget.initialLat,
                  lng: widget.initialLng,
                  interactive: true),
              baseUrl: WebUri('https://localhost/'),
            ),
            initialSettings: InAppWebViewSettings(javaScriptEnabled: true),
            onWebViewCreated: (c) {
              _controller = c;
              c.addJavaScriptHandler(
                handlerName: 'outside',
                callback: (args) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text(
                          'Esa ubicación está fuera de Honduras. Elige un punto dentro del país.')));
                },
              );
              c.addJavaScriptHandler(
                handlerName: 'pick',
                callback: (args) {
                  if (args.length >= 2) {
                    setState(() {
                      _lat = (args[0] as num).toDouble();
                      _lng = (args[1] as num).toDouble();
                    });
                  }
                },
              );
            },
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      (_lat == null)
                          ? 'Toca el mapa para colocar el pin de entrega.'
                          : 'Pin: ${_lat!.toStringAsFixed(5)}, ${_lng!.toStringAsFixed(5)}. Toca otro punto para moverlo.',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: ElevatedButton.icon(
            onPressed: (_lat != null && _lng != null)
                ? () => Navigator.pop(context, <double>[_lat!, _lng!])
                : null,
            icon: const Icon(Icons.check),
            label: const Text('GUARDAR UBICACIÓN'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F4C81),
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey.shade400,
              disabledForegroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 100),
        child: FloatingActionButton.extended(
          backgroundColor: const Color(0xFF0F4C81),
          foregroundColor: Colors.white,
          onPressed: _locating ? null : _goToMyLocation,
          icon: const Icon(Icons.my_location),
          label: Text(_locating ? 'Buscando...' : 'Mi ubicación'),
        ),
      ),
    );
  }
}
