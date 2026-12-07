/// HTML con Leaflet + OpenStreetMap (gratuito, sin API key).
/// En modo [interactive] un toque en el mapa coloca o mueve el pin y avisa a
/// Flutter con el handler `pick`. Sin [lat]/[lng] no se dibuja ningún pin.
String leafletHtml({double? lat, double? lng, bool interactive = false}) {
  final hasPin = lat != null && lng != null;
  final centerLat = lat ?? 15.7597; // La Ceiba (solo para centrar, sin pin)
  final centerLng = lng ?? -86.7822;
  final zoom = hasPin ? 16 : 13;
  return '''
<!DOCTYPE html>
<html>
<head>
<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
<link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css"/>
<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
<style>html,body,#map{height:100%;margin:0;padding:0;}</style>
</head>
<body>
<div id="map"></div>
<script>
  var map = L.map('map', {zoomControl: ${interactive ? 'true' : 'false'}, attributionControl: true})
    .setView([$centerLat, $centerLng], $zoom);
  L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
    maxZoom: 19, attribution: '&copy; OpenStreetMap'
  }).addTo(map);
  map.setMaxBounds([[12.5, -89.8], [17.0, -82.7]]);
  map.options.minZoom = 6;
  function inHonduras(lat, lng) {
    return lat >= 12.98 && lat <= 16.52 && lng >= -89.36 && lng <= -83.15;
  }
  var marker = null;
  function setPin(lat, lng, notify) {
    if (notify && !inHonduras(lat, lng)) {
      if (window.flutter_inappwebview) { window.flutter_inappwebview.callHandler('outside'); }
      return;
    }
    if (marker) { marker.setLatLng([lat, lng]); }
    else { marker = L.marker([lat, lng]).addTo(map); }
    map.setView([lat, lng], Math.max(map.getZoom(), 16));
    if (notify && window.flutter_inappwebview) {
      window.flutter_inappwebview.callHandler('pick', lat, lng);
    }
  }
  function removePin() {
    if (marker) { map.removeLayer(marker); marker = null; }
  }
  ${hasPin ? 'setPin($lat, $lng, false);' : ''}
  ${interactive ? "map.on('click', function(e){ setPin(e.latlng.lat, e.latlng.lng, true); });" : ''}
</script>
</body>
</html>
''';
}
