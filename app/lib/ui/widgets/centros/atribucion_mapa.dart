/// Crédito de OpenStreetMap: obligatorio por su licencia, pero discreto.
library;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';

/// Píldora semitransparente con «© OpenStreetMap». Al tocarla abre la página de créditos.
class AtribucionMapa extends StatelessWidget {
  const AtribucionMapa({super.key});

  static final _creditos = Uri.parse('https://www.openstreetmap.org/copyright');

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Semantics(
      link: true,
      label: tr(context, 'creditosMapa'),
      child: Material(
        color: Colors.white.withValues(alpha: 0.85),
        shape: StadiumBorder(side: BorderSide(color: esquema.outlineVariant)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => launchUrl(_creditos),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.map_outlined, size: 14, color: esquema.primary),
              const SizedBox(width: 4),
              Text('© OpenStreetMap',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.black87)),
            ]),
          ),
        ),
      ),
    );
  }
}
