/// Prepara y abre enlaces externos de contacto.
library;

import 'package:url_launcher/url_launcher.dart';

/// Abre la aplicación de teléfono, correo o navegador según el tipo de la API.
Future<bool> abrirContacto(String tipo, String valor) => launchUrl(uriContacto(tipo, valor));

/// Conserva los valores del contrato REST y prepara la URI correspondiente.
Uri uriContacto(String tipo, String valor) {
  if (tipo == 'telèfon') return Uri.parse('tel:${valor.replaceAll(' ', '')}');
  if (tipo == 'correu') return Uri.parse('mailto:$valor');
  return Uri.parse(valor.startsWith('http') ? valor : 'https://$valor');
}
