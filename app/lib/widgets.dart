import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'models.dart';

/// Obri una pantalla nova damunt de l'actual.
void obri(BuildContext context, Widget pantalla) {
  Navigator.push(context, MaterialPageRoute(builder: (context) => pantalla));
}

/// Espera unes dades del repositori: mentre arriben mostra un cercle,
/// i si falla mostra el missatge de l'error (l'API no respon, 404...).
/// T és el tipus de les dades: `List<Centre>`, `Servei`, `Entitat`...
Widget ambDades<T>(Future<T> futur, Widget Function(T dades) construeix) {
  return FutureBuilder<T>(
    future: futur,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('${snapshot.error}', textAlign: TextAlign.center),
          ),
        );
      }
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      return construeix(snapshot.data as T);
    },
  );
}

/// Fila d'una llista que obri una altra fitxa.
Widget enllac(BuildContext context, String titol, Widget Function() pantalla, {String? subtitol}) {
  return ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(titol),
    subtitle: subtitol == null ? null : Text(subtitol),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => obri(context, pantalla()),
  );
}

/// Títol d'una secció d'una fitxa i el seu contingut.
class Seccio extends StatelessWidget {
  final String titol;
  final List<Widget> fills;

  const Seccio(this.titol, this.fills, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(titol, style: Theme.of(context).textTheme.titleMedium),
        if (fills.isEmpty) const Text('No consta', style: TextStyle(color: Colors.grey)),
        ...fills,
      ],
    );
  }
}

/// Una dada de la fitxa (p. ex. «Adreça: ...»). Si el valor és null, no es mostra res.
Widget dada(String etiqueta, Object? valor) {
  if (valor == null) return const SizedBox.shrink();
  return Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Text('$etiqueta: $valor'),
  );
}

/// Telèfons, correus i webs. En tocar-los s'obri l'aplicació corresponent.
List<Widget> contactes(List<Contacte> contactes) {
  return [
    for (final c in contactes)
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(_icona(c.tipus)),
        title: Text(c.valor),
        onTap: () => launchUrl(_enllac(c.tipus, c.valor)),
      ),
  ];
}

IconData _icona(String tipus) {
  if (tipus == 'telèfon') return Icons.phone;
  if (tipus == 'correu') return Icons.mail;
  return Icons.language;
}

Uri _enllac(String tipus, String valor) {
  if (tipus == 'telèfon') return Uri.parse('tel:${valor.replaceAll(' ', '')}');
  if (tipus == 'correu') return Uri.parse('mailto:$valor');
  return Uri.parse(valor.startsWith('http') ? valor : 'https://$valor');
}
