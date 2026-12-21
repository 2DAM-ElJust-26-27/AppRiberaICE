/// Roles de la aplicación. El código es el que usa la API («ADMIN_PLATAFORMA»...).
library;

enum Rol {
  adminPlataforma('ADMIN_PLATAFORMA'),
  adminAyuntamiento('ADMIN_AJUNTAMENT'),
  adminEntidad('ADMIN_ENTITAT'),
  buscadorOcupacion('BUSCADOR_OCUPACIO');

  final String codigo;
  const Rol(this.codigo);

  /// Rol a partir del código de la API.
  static Rol desdeCodigo(String codigo) =>
      Rol.values.firstWhere((rol) => rol.codigo == codigo, orElse: () => Rol.buscadorOcupacion);

  /// Los tres administradores tienen panel de administración; el buscador de empleo no.
  bool get esAdmin => this != Rol.buscadorOcupacion;
}
