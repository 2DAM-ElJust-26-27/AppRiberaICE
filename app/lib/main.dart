import 'package:flutter/material.dart';

import 'dades/repositori.dart';
import 'dades/servei_http.dart';
import 'pantalles/assistent.dart';
import 'pantalles/centres.dart';
import 'pantalles/entitats.dart';

/// Adreça de l'API. Es pot canviar en arrancar:
///   flutter run -d chrome --dart-define=API_URL=http://localhost:8080
/// (emulador Android: http://10.0.2.2:8080)
const String urlApi = String.fromEnvironment('API_URL', defaultValue: 'http://localhost:8080');

void main() {
  // Ací es creen les dependències una sola vegada i es passen per constructor:
  // pantalla → repositori → servei HTTP
  final repositori = Repositori(ServeiHttp(urlApi));
  runApp(App(repositori: repositori));
}

class App extends StatelessWidget {
  final Repositori repositori;

  const App({super.key, required this.repositori});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Connectant la Ribera',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF2E7D5B), useMaterial3: true),
      home: Inici(repositori: repositori),
    );
  }
}

/// Pantalla principal amb les tres pestanyes.
class Inici extends StatefulWidget {
  final Repositori repositori;

  const Inici({super.key, required this.repositori});

  @override
  State<Inici> createState() => _IniciState();
}

class _IniciState extends State<Inici> {
  int _pestanya = 0;

  @override
  Widget build(BuildContext context) {
    // IndexedStack manté les pestanyes vives: en tornar, no es tornen a carregar
    final pantalla = IndexedStack(
      index: _pestanya,
      children: [
        PantallaCentres(repositori: widget.repositori),
        PantallaAssistent(repositori: widget.repositori),
        PantallaEntitats(repositori: widget.repositori),
      ],
    );

    // Pantalla gran (ordinador): barra vertical a la dreta responsive que cambia a barra inferior en mòbil. La barra vertical té els botons centrats en vertical.
    if (MediaQuery.of(context).size.width >= 840) {
      return Scaffold(
        body: Row(
          children: [
            Expanded(child: pantalla),
            const VerticalDivider(width: 1),
            NavigationRail(
              selectedIndex: _pestanya,
              onDestinationSelected: (i) => setState(() => _pestanya = i),
              labelType: NavigationRailLabelType.all,
              groupAlignment: 0,  // botons centrats en vertical
              destinations: const [
                NavigationRailDestination(icon: Icon(Icons.map), label: Text('Centres')),
                NavigationRailDestination(icon: Icon(Icons.support_agent), label: Text('Serveis')),
                NavigationRailDestination(icon: Icon(Icons.apartment), label: Text('Entitats')),
              ],
            ),
          ],
        ),
      );
    }

    // Pantalla menuda (mòbil): barra a baix
    return Scaffold(
      body: pantalla,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _pestanya,
        onDestinationSelected: (i) => setState(() => _pestanya = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.map), label: 'Centres'),
          NavigationDestination(icon: Icon(Icons.support_agent), label: 'Serveis'),
          NavigationDestination(icon: Icon(Icons.apartment), label: 'Entitats'),
        ],
      ),
    );
  }
}
