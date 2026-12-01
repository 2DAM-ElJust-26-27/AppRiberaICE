/// Presenta los horarios sin duplicar código entre fichas.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/horario.dart';

/// Convierte los horarios en widgets de texto para las fichas.
List<Widget> listaHorarios(List<Horario> horarios) => [
  for (final horario in horarios) Text(horario.texto),
];
