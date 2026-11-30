/// Entitats de l'app: el JSON que torna l'API convertit en classes de Dart.
/// Els camps que l'API no envia (per exemple, les llistes que només té la fitxa) queden buits.
library;

/// Enllaç a un altre registre (un municipi, un tipus de centre, una entitat...).
class Referencia {
  final int id;
  final String nom;

  const Referencia(this.id, this.nom);

  factory Referencia.fromJson(Map<String, dynamic> json) => Referencia(json['id'], json['nom']);

  /// Dos referències són iguals si apunten al mateix registre (per comparar seleccions).
  @override
  bool operator ==(Object other) => other is Referencia && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class Contacte {
  final String tipus;   // telèfon, correu, web
  final String valor;

  const Contacte(this.tipus, this.valor);

  factory Contacte.fromJson(Map<String, dynamic> json) => Contacte(json['tipus'], json['valor']);
}

class Horari {
  final String? tipus;
  final String? descripcio;

  const Horari(this.tipus, this.descripcio);

  factory Horari.fromJson(Map<String, dynamic> json) => Horari(json['tipus'], json['descripcio']);

  String get text => descripcio ?? tipus ?? '';
}

class Centre {
  final int id;
  final String nom;
  final Referencia? tipus;
  final Referencia? titular;
  final Referencia? gestor;
  final String? adreca;
  final Referencia? municipi;
  final double? latitud;
  final double? longitud;
  // Només a la fitxa
  final List<Contacte> contactes;
  final List<Horari> horaris;
  final List<Referencia> serveis;

  Centre({
    required this.id,
    required this.nom,
    this.tipus,
    this.titular,
    this.gestor,
    this.adreca,
    this.municipi,
    this.latitud,
    this.longitud,
    this.contactes = const [],
    this.horaris = const [],
    this.serveis = const [],
  });

  factory Centre.fromJson(Map<String, dynamic> json) {
    return Centre(
      id: json['id'],
      nom: json['nom'],
      tipus: referencia(json['tipus']),
      titular: referencia(json['titular']),
      gestor: referencia(json['gestor']),
      adreca: json['adreca'],
      municipi: referencia(json['municipi']),
      latitud: (json['latitud'] as num?)?.toDouble(),
      longitud: (json['longitud'] as num?)?.toDouble(),
      contactes: llista(json['contactes'], Contacte.fromJson),
      horaris: llista(json['horaris'], Horari.fromJson),
      serveis: llista(json['serveis'], Referencia.fromJson),
    );
  }

  /// Només es pot posar al mapa si té les dues coordenades.
  bool get teUbicacio => latitud != null && longitud != null;
}

/// Una entitat presta el servei en uns centres (la llista pot ser buida: ubicació desconeguda).
class Prestacio {
  final Referencia entitat;
  final List<Referencia> centres;

  const Prestacio(this.entitat, this.centres);

  factory Prestacio.fromJson(Map<String, dynamic> json) =>
      Prestacio(Referencia.fromJson(json['entitat']), llista(json['centres'], Referencia.fromJson));
}

class Servei {
  final int id;
  final String nom;
  final String? descripcio;
  final String? viaAcces;
  final String? cobertura;
  final String? observacions;
  final List<Referencia> collectius;
  // A la llista: on es fa i en quin tipus de lloc (l'assistent en fa les opcions)
  final List<Referencia> municipis;
  final List<Referencia> tipusCentre;
  // A la fitxa
  final List<Contacte> contactes;
  final List<Horari> horaris;
  final List<Prestacio> prestacions;

  Servei({
    required this.id,
    required this.nom,
    this.descripcio,
    this.viaAcces,
    this.cobertura,
    this.observacions,
    this.collectius = const [],
    this.municipis = const [],
    this.tipusCentre = const [],
    this.contactes = const [],
    this.horaris = const [],
    this.prestacions = const [],
  });

  factory Servei.fromJson(Map<String, dynamic> json) {
    return Servei(
      id: json['id'],
      nom: json['nom'],
      descripcio: json['descripcio'],
      viaAcces: json['viaAcces'],
      cobertura: json['cobertura'],
      observacions: json['observacions'],
      collectius: llista(json['collectius'], Referencia.fromJson),
      municipis: llista(json['municipis'], Referencia.fromJson),
      tipusCentre: llista(json['tipusCentre'], Referencia.fromJson),
      contactes: llista(json['contactes'], Contacte.fromJson),
      horaris: llista(json['horaris'], Horari.fromJson),
      prestacions: llista(json['prestacions'], Prestacio.fromJson),
    );
  }

  /// Es fa en algun centre conegut?
  bool get teCentres => municipis.isNotEmpty;
}

class Entitat {
  final int id;
  final String nom;
  final Referencia? formaJuridica;
  final String? sector;
  final String? adreca;
  final Referencia? municipi;
  // Només a la fitxa
  final List<Contacte> contactes;
  final List<Horari> horaris;
  final List<Referencia> serveis;
  final List<Referencia> centres;

  Entitat({
    required this.id,
    required this.nom,
    this.formaJuridica,
    this.sector,
    this.adreca,
    this.municipi,
    this.contactes = const [],
    this.horaris = const [],
    this.serveis = const [],
    this.centres = const [],
  });

  factory Entitat.fromJson(Map<String, dynamic> json) {
    return Entitat(
      id: json['id'],
      nom: json['nom'],
      formaJuridica: referencia(json['formaJuridica']),
      sector: json['sector'],
      adreca: json['adreca'],
      municipi: referencia(json['municipi']),
      contactes: llista(json['contactes'], Contacte.fromJson),
      horaris: llista(json['horaris'], Horari.fromJson),
      serveis: llista(json['serveis'], Referencia.fromJson),
      centres: llista(json['centres'], Referencia.fromJson),
    );
  }
}

// ---------- ajudes per llegir el JSON

/// Referència opcional: null si l'API no l'envia.
Referencia? referencia(dynamic json) => json == null ? null : Referencia.fromJson(json);

/// Llista d'objectes: buida si l'API no l'envia.
List<T> llista<T>(dynamic json, T Function(Map<String, dynamic>) converteix) {
  if (json == null) return [];
  return [for (final element in json as List) converteix(element as Map<String, dynamic>)];
}
