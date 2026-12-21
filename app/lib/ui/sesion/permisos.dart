/// Qué roles pueden abrir cada pantalla de administración.
/// La API vuelve a comprobarlo en cada petición (y además limita el municipio o la entidad).
library;

import 'package:connectant_ribera/domain/entities/rol.dart';

const Set<Rol> rolesPanel = {Rol.adminPlataforma, Rol.adminAyuntamiento, Rol.adminEntidad};
const Set<Rol> rolesCentros = {Rol.adminPlataforma, Rol.adminAyuntamiento, Rol.adminEntidad};
const Set<Rol> rolesEntidades = {Rol.adminPlataforma, Rol.adminEntidad};
const Set<Rol> rolesPrestaciones = {Rol.adminPlataforma, Rol.adminEntidad};
const Set<Rol> rolesServicios = {Rol.adminPlataforma};
const Set<Rol> rolesUsuarios = {Rol.adminPlataforma};
const Set<Rol> rolesVacantes = {Rol.adminPlataforma, Rol.adminAyuntamiento, Rol.adminEntidad};
/// Las vacantes de Kevin solo las ven los buscadores de empleo con sesión.
const Set<Rol> rolesBuscarVacantes = {Rol.buscadorOcupacion};
