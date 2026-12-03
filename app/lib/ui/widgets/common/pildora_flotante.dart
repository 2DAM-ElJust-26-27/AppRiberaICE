/// Botón flotante verde oscuro, centrado abajo («Ver la lista» / «Ver el mapa»).
library;

import 'package:flutter/material.dart';

class PildoraFlotante extends StatelessWidget {
  final IconData icono;
  final String texto;
  final VoidCallback alPulsar;
  const PildoraFlotante({super.key, required this.icono, required this.texto, required this.alPulsar});

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: alPulsar,
    icon: Icon(icono),
    label: Text(texto),
    style: FilledButton.styleFrom(elevation: 6, shadowColor: Colors.black54),
  );
}
