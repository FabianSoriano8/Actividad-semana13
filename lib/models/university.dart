/// Representa una Universidad obtenida de la API.
class University {
  final String id;
  final String name;
  final String website;
  final String country;

  University({
    required this.id,
    required this.name,
    required this.website,
    required this.country,
  });

  /// Factory constructor para deserializar de forma segura de JSON.
  /// Protege a la aplicación de nulos, tipos incorrectos o campos faltantes.
  factory University.fromJson(Map<String, dynamic> json) {
    return University(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Universidad sin nombre').toString(),
      website: (json['website'] ?? '').toString(),
      country: (json['country'] ?? 'País no especificado').toString(),
    );
  }

  /// Convierte la instancia a un mapa JSON (útil para depuración o almacenamiento).
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'website': website,
      'country': country,
    };
  }

  @override
  String toString() {
    return 'University(id: $id, name: $name, website: $website, country: $country)';
  }
}
