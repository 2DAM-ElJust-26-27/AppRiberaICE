/// Icono de cada opción de Kevin según lo que representa.
///
/// Se elige por el nombre que envía la API (en valenciano). El orden importa:
/// los casos más concretos van antes («salut mental greu» antes que «salut mental»).
library;

import 'package:flutter/material.dart';

/// [paso] 0 = colectivo, 1 = municipio, 2 = tipo de lugar.
IconData iconoOpcion(int paso, String nombre) {
  final n = nombre.toLowerCase();
  if (paso == 1) return Icons.location_city_outlined;
  if (paso == 2) return _iconoTipoCentro(n);
  return _iconoColectivo(n);
}

IconData _iconoColectivo(String n) {
  if (n.contains('majors')) return Icons.elderly;
  if (n.contains('alzheimer')) return Icons.psychology;
  if (n.contains('salut mental greu')) return Icons.local_hospital_outlined;
  if (n.contains('salut mental')) return Icons.psychology_outlined;
  if (n.contains('intel·lectual')) return Icons.diversity_1_outlined;
  if (n.contains('discapacitat') || n.contains('dependència')) return Icons.accessible;
  if (n.contains('infància') || n.contains('adolescència')) return Icons.child_care;
  if (n.contains('exclusió')) return Icons.volunteer_activism_outlined;
  if (n.contains('refugia') || n.contains('asil')) return Icons.public;
  if (n.contains('addiccions')) return Icons.smoke_free;
  if (n.contains('violència')) return Icons.shield_outlined;
  if (n.contains('dones')) return Icons.female;
  return Icons.people_outline;
}

IconData _iconoTipoCentro(String n) {
  if (n.contains('residencial')) return Icons.bed_outlined;
  if (n.contains('de dia')) return Icons.wb_sunny_outlined;
  if (n.contains('ocupacional')) return Icons.handyman_outlined;
  if (n.contains('acollida')) return Icons.night_shelter_outlined;
  if (n.contains('especialitzada')) return Icons.medical_services_outlined;
  if (n.contains('associativa')) return Icons.groups_outlined;
  if (n.contains('serveis socials')) return Icons.support_agent;
  if (n.contains('social') || n.contains('comunitari')) return Icons.diversity_3_outlined;
  return Icons.place_outlined;
}
