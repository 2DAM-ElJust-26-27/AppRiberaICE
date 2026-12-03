/// Botones grandes de la ficha: Llamar, Correo y Cómo llegar.
/// Solo aparecen los que tienen datos (un teléfono, un correo o un punto en el mapa).
library;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:connectant_ribera/domain/entities/contacto.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/navigation/enlaces_contacto.dart';

class AccionesFicha extends StatelessWidget {
  final List<Contacto> contactos;
  final double? latitud;
  final double? longitud;
  const AccionesFicha({super.key, required this.contactos, this.latitud, this.longitud});

  Contacto? _primero(String tipo) {
    for (final c in contactos) {
      if (c.tipo == tipo) return c;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final telefono = _primero('telèfon');
    final correo = _primero('correu');
    final acciones = <Widget>[
      if (telefono != null) _Accion(icono: Icons.phone, texto: tr(context, 'llamar'), principal: true,
        alPulsar: () => abrirContacto(telefono.tipo, telefono.valor)),
      if (correo != null) _Accion(icono: Icons.mail_outline, texto: tr(context, 'correo'),
        principal: telefono == null, alPulsar: () => abrirContacto(correo.tipo, correo.valor)),
      if (latitud != null && longitud != null) _Accion(icono: Icons.near_me_outlined, texto: tr(context, 'comoLlegar'),
        // Abre la app de mapas del móvil con el destino.
        alPulsar: () => launchUrl(Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$latitud,$longitud'),
          mode: LaunchMode.externalApplication)),
    ];
    if (acciones.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        for (var i = 0; i < acciones.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: acciones[i]),
        ],
      ]),
    );
  }
}

class _Accion extends StatelessWidget {
  final IconData icono;
  final String texto;
  final bool principal;
  final VoidCallback alPulsar;
  const _Accion({required this.icono, required this.texto, required this.alPulsar, this.principal = false});

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final contenido = Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icono), const SizedBox(height: 2),
      Text(texto, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
    ]);
    final forma = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16),
      side: principal ? BorderSide.none : BorderSide(color: esquema.outlineVariant));
    return principal
      ? FilledButton(onPressed: alPulsar, style: FilledButton.styleFrom(shape: forma,
          minimumSize: const Size(48, 64), padding: const EdgeInsets.symmetric(vertical: 8)), child: contenido)
      : OutlinedButton(onPressed: alPulsar, style: OutlinedButton.styleFrom(shape: forma,
          minimumSize: const Size(48, 64), padding: const EdgeInsets.symmetric(vertical: 8),
          backgroundColor: Colors.white, side: BorderSide(color: esquema.outlineVariant)), child: contenido);
  }
}
