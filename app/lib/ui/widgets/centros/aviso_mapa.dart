/// Informa de un fallo de cartografía sin bloquear el directorio.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';

class AvisoMapa extends StatelessWidget {
  final VoidCallback alVerLista;
  const AvisoMapa({super.key, required this.alVerLista});
  @override
  Widget build(BuildContext context) => Card(child: ListTile(
    leading: const Icon(Icons.cloud_off), title: Text(tr(context, 'errorMapa')),
    subtitle: Text(tr(context, 'detalleErrorMapa')),
    trailing: TextButton(onPressed: alVerLista, child: Text(tr(context, 'verLista'))),
  ));
}
