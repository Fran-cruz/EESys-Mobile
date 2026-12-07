/// Ubicación (pin) del formulario de dirección hasta que se envía la mutación.
/// Estados: sin tocar (no se envía nada), con pin (se envía), o quitado
/// (se envía `additional: null` para borrar el pin guardado).
class AddressLocationHolder {
  static double? latitude;
  static double? longitude;
  static bool cleared = false;

  static bool get hasValue => latitude != null && longitude != null;

  static void set(double lat, double lng) {
    latitude = lat;
    longitude = lng;
    cleared = false;
  }

  /// Carga el pin guardado de una dirección existente (sin marcar cambio).
  static void load(double? lat, double? lng) {
    latitude = lat;
    longitude = lng;
    cleared = false;
  }

  static void remove() {
    latitude = null;
    longitude = null;
    cleared = true;
  }

  static void clear() {
    latitude = null;
    longitude = null;
    cleared = false;
  }

  /// Fragmento GraphQL para `AddressInput`.
  static String get graphqlFragment {
    if (hasValue) {
      return 'additional: { latitude: $latitude, longitude: $longitude }';
    }
    if (cleared) return 'additional: null';
    return '';
  }
}
