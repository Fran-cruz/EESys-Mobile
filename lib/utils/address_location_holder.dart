/// Guarda la ubicación elegida en el formulario de dirección
/// hasta que se envía la mutación createAddress / updateAddress.
class AddressLocationHolder {
  static double? latitude;
  static double? longitude;

  static bool get hasValue => latitude != null && longitude != null;

  static void clear() {
    latitude = null;
    longitude = null;
  }

  /// Fragmento GraphQL para `AddressInput`; vacío si no hay ubicación.
  static String get graphqlFragment => hasValue
      ? 'additional: { latitude: $latitude, longitude: $longitude }'
      : '';
}
