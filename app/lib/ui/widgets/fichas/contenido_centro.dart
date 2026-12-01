/// Representa los datos de la ficha de centro; delega la navegación.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/centro.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/widgets/common/dato.dart';
import 'package:connectant_ribera/ui/widgets/common/enlace.dart';
import 'package:connectant_ribera/ui/widgets/common/seccion.dart';
import 'package:connectant_ribera/ui/widgets/common/lista_contactos.dart';
import 'package:connectant_ribera/ui/widgets/common/lista_horarios.dart';

class ContenidoCentro extends StatelessWidget {
  final Centro centro;
  final void Function(BuildContext, int) abrirEntidad;
  final void Function(BuildContext, int) abrirServicio;
  const ContenidoCentro({super.key, required this.centro, required this.abrirEntidad, required this.abrirServicio});

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
      Text(centro.nombre, style: Theme.of(context).textTheme.headlineSmall),
      dato(tr(context, 'tipo'), centro.tipo?.nombre),
      dato(tr(context, 'direccion'), centro.direccion),
      dato(tr(context, 'municipio'), centro.municipio?.nombre),
      if (centro.titular != null) enlace('${tr(context, 'titular')}: ${centro.titular!.nombre}',
        () => abrirEntidad(context, centro.titular!.id)),
      if (centro.gestor != null) enlace('${tr(context, 'gestor')}: ${centro.gestor!.nombre}',
        () => abrirEntidad(context, centro.gestor!.id)),
      if (!centro.tieneUbicacion) Text(tr(context, 'centroSinUbicacion')),
      Seccion(tr(context, 'contactos'), listaContactos(centro.contactos)),
      Seccion(tr(context, 'horarios'), listaHorarios(centro.horarios)),
      Seccion(tr(context, 'serviciosCentro'), [for (final servicio in centro.servicios)
        enlace(servicio.nombre, () => abrirServicio(context, servicio.id))]),
  ]);
}
