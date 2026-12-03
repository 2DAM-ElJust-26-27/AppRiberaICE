/// Representa un centro en una fila: «tipo · municipio».
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/centro.dart';
import 'package:connectant_ribera/ui/widgets/common/tarjeta_lista.dart';

class FilaCentro extends StatelessWidget {
  final Centro centro;
  final VoidCallback alPulsar;
  const FilaCentro({super.key, required this.centro, required this.alPulsar});
  @override
  Widget build(BuildContext context) => TarjetaLista(
    icono: centro.tieneUbicacion ? Icons.place_outlined : Icons.location_off_outlined,
    titulo: centro.nombre,
    subtitulo: [centro.tipo?.nombre, centro.municipio?.nombre].whereType<String>().join(' · '),
    alPulsar: alPulsar,
  );
}
