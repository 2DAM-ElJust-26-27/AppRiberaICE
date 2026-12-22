/// Informa de un fallo de cartografía sin bloquear el directorio.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/config/configuracion_letra.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';

class AvisoMapa extends StatelessWidget {
  final VoidCallback alVerLista;
  const AvisoMapa({super.key, required this.alVerLista});
  @override
  Widget build(BuildContext context) {
    final boton = TextButton(onPressed: alVerLista, child: Text(tr(context, 'verLista')));
    // Con la letra ampliada el botón va debajo del texto: al lado no queda ancho para leerlo.
    final debajo = letraAmpliada(context);
    return Card(child: ListTile(
      leading: const Icon(Icons.cloud_off), title: Text(tr(context, 'errorMapa')),
      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tr(context, 'detalleErrorMapa')),
        if (debajo) boton,
      ]),
      trailing: debajo ? null : boton,
    ));
  }
}
