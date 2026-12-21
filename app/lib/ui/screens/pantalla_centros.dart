/// Pantalla única de la app: el mapa de centros con el asistente Kevin.
///
/// - Arriba flota la barra de Kevin (con el botón de accesibilidad). Al tocarla, la barra
///   crece hacia abajo y dentro aparecen las preguntas, encima del mapa.
/// - Cada respuesta confirmada filtra, en la API, los servicios del panel y los centros
///   del mapa a la vez: para quién (colectivo), dónde (municipio) y qué tipo de lugar.
/// - La píldora «Ver la lista» alterna entre el mapa y la lista de los mismos centros.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/centro.dart';
import 'package:connectant_ribera/domain/entities/referencia.dart';
import 'package:connectant_ribera/domain/entities/servicio.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_centros.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_servicios.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/widgets/common/indicador_carga.dart';
import 'package:connectant_ribera/ui/widgets/common/mensaje_error.dart';
import 'package:connectant_ribera/ui/widgets/common/pildora_flotante.dart';
import 'package:connectant_ribera/ui/widgets/common/titulo_lista.dart';
import 'package:connectant_ribera/ui/widgets/asistente/barra_kevin.dart';
import 'package:connectant_ribera/ui/widgets/asistente/panel_kevin.dart';
import 'package:connectant_ribera/ui/widgets/asistente/panel_vacantes.dart';
import 'package:connectant_ribera/domain/entities/sesion.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_vacantes.dart';
import 'package:connectant_ribera/ui/sesion/gestor_sesion.dart';
import 'package:connectant_ribera/ui/sesion/permisos.dart';
import 'package:connectant_ribera/ui/widgets/centros/lista_centros.dart';
import 'package:connectant_ribera/ui/widgets/centros/mapa_centros.dart';
import 'package:connectant_ribera/ui/widgets/centros/tarjeta_centro.dart';
import 'package:connectant_ribera/ui/widgets/centros/centros_sin_ubicacion.dart';

class PantallaCentros extends StatefulWidget {
  final RepositorioCentros repositorioCentros;
  final RepositorioServicios repositorioServicios;
  final void Function(BuildContext, int) abrirCentro;
  final void Function(BuildContext, int) abrirServicio;
  /// Botón de la cuenta que se pone en la barra de arriba.
  final Widget? botonCuenta;
  /// Sesión y vacantes: con un buscador de empleo con sesión, Kevin también busca vacantes.
  final GestorSesion? sesion;
  final RepositorioVacantes? repositorioVacantes;
  final void Function(BuildContext, int)? abrirVacante;
  const PantallaCentros({super.key, required this.repositorioCentros,
    required this.repositorioServicios, required this.abrirCentro, required this.abrirServicio,
    this.botonCuenta, this.sesion, this.repositorioVacantes, this.abrirVacante});
  @override
  State<PantallaCentros> createState() => _PantallaCentrosState();
}

class _PantallaCentrosState extends State<PantallaCentros> {
  // Respuestas de Kevin: null = «Cualquiera». Se conservan al retroceder o al cerrar el panel.
  final List<Referencia?> _respuestas = [null, null, null];
  int _paso = 0;               // pregunta actual (0, 1, 2); 3 = ya no quedan preguntas
  bool _verResultados = false; // el usuario ha pedido ver los servicios
  bool _verTodas = false;      // todas las opciones de la pregunta, no solo las primeras
  bool _kevinAbierto = false;
  bool _verLista = false;
  bool _mapaBaseFalla = false;
  bool _buscarVacantes = false; // solo para buscadores de empleo con sesión

  late Future<List<Centro>> _centros = _pedirCentros();
  late Future<List<Servicio>> _candidatos = _pedirServicios();
  // Últimos centros recibidos: el mapa los sigue mostrando mientras llega la nueva lista,
  // así no parpadea ni pierde el zoom en cada respuesta.
  List<Centro>? _ultimosCentros;

  // Solo cuentan las respuestas de las preguntas ya pasadas.
  int? get _colectivo => _paso > 0 ? _respuestas[0]?.id : null;
  int? get _municipio => _paso > 1 ? _respuestas[1]?.id : null;
  int? get _tipo => _paso > 2 ? _respuestas[2]?.id : null;

  Future<List<Centro>> _pedirCentros() => widget.repositorioCentros
    .obtenerCentros(colectivo: _colectivo, municipio: _municipio, tipo: _tipo);

  Future<List<Servicio>> _pedirServicios() => widget.repositorioServicios
    .obtenerServicios(colectivo: _colectivo, municipio: _municipio, tipo: _tipo);

  /// Cambia de pregunta y vuelve a pedir servicios y centros con los filtros nuevos.
  void _irAlPaso(int paso) {
    setState(() {
      _paso = paso;
      _verResultados = false;
      _verTodas = false;
      _centros = _pedirCentros();
      _candidatos = _pedirServicios();
    });
  }

  void _responder(Referencia? valor) {
    _respuestas[_paso] = valor;
    _irAlPaso(_paso + 1);
  }

  void _retroceder() => _irAlPaso(_paso - 1);

  void _reiniciar() {
    _respuestas.fillRange(0, 3, null);
    _irAlPaso(0);
  }

  /// Respuestas confirmadas, para la barra de arriba («Persones majors · Sueca»).
  String get _resumen => [
    for (var i = 0; i < _paso && i < 3; i++)
      if (_respuestas[i] != null) _respuestas[i]!.nombre,
  ].join(' · ');

  /// Avisa del error de teselas después de terminar el fotograma actual.
  void _mapaNoCarga() {
    if (_mapaBaseFalla) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_mapaBaseFalla) setState(() => _mapaBaseFalla = true);
    });
  }

  void _abrirCentro(int id) => widget.abrirCentro(context, id);

  /// Espera los centros, pero mientras llega una lista nueva deja la anterior.
  Widget _conCentros(Widget Function(List<Centro> centros) construir) => FutureBuilder<List<Centro>>(
    future: _centros,
    builder: (context, snapshot) {
      if (snapshot.hasError) return MensajeError(snapshot.error);
      if (snapshot.hasData) _ultimosCentros = snapshot.data;
      final centros = snapshot.data ?? _ultimosCentros;
      if (centros == null) return const IndicadorCarga();
      return construir(centros);
    },
  );

  /// A partir de este ancho (tablet apaisada, web, escritorio) Kevin no ocupa todo el
  /// ancho: flota a la izquierda con un ancho máximo y deja ver el mapa al lado.
  static const double _anchoPantallaAmplia = 720;
  static const double _anchoMaximoKevin = 480;

  /// En pantallas estrechas (móvil) no cambia nada: la barra ocupa todo el ancho.
  Widget _limitarAncho(BuildContext context, Widget hijo) {
    if (MediaQuery.sizeOf(context).width < _anchoPantallaAmplia) return hijo;
    return Align(alignment: Alignment.topLeft, child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _anchoMaximoKevin), child: hijo));
  }

  Widget _barra({required bool flotante}) => BarraKevin(
    resumen: _resumen,
    abierto: _kevinAbierto,
    flotante: flotante,
    alAbrir: () => setState(() => _kevinAbierto = !_kevinAbierto),
    alQuitarFiltros: _reiniciar,
    desplegado: _kevinAbierto ? _panel() : null,
    botonCuenta: widget.botonCuenta,
  );

  /// Botón «N centros sin ubicación»: los que no salen en el mapa siguen accesibles.
  /// Si la API falla o aún no ha respondido, no se muestra (el error ya sale en el mapa).
  Widget _chipSinUbicacion() => FutureBuilder<List<Centro>>(future: _centros, builder: (context, snapshot) {
    final centros = snapshot.hasError ? const <Centro>[] : (snapshot.data ?? _ultimosCentros ?? const <Centro>[]);
    final sin = centros.where((c) => !c.tieneUbicacion).toList();
    if (sin.isEmpty) return const SizedBox.shrink();
    return Align(alignment: Alignment.centerLeft, child: ActionChip(
      avatar: const Icon(Icons.location_off_outlined),
      label: Text(tr(context, 'centrosSinUbicacionCorto', {'cantidad': sin.length})),
      backgroundColor: Colors.white, elevation: 3, shadowColor: Colors.black45,
      side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      onPressed: () => mostrarCentrosSinUbicacion(context, sin, _abrirCentro)));
  });

  /// Panel de Kevin. Si hay un buscador de empleo con sesión, arriba se elige
  /// «Serveis» o «Vacants»; para el resto, Kevin es el de siempre.
  Widget _panel() {
    final sesion = widget.sesion;
    final vacantes = widget.repositorioVacantes;
    final abrirVacante = widget.abrirVacante;
    if (sesion == null || vacantes == null || abrirVacante == null) return _panelServicios();
    return ValueListenableBuilder<Sesion?>(valueListenable: sesion.actual, builder: (context, actual, _) {
      final buscador = actual != null && rolesBuscarVacantes.contains(actual.usuario.rol);
      if (!buscador) return _panelServicios();
      final altoMaximo = MediaQuery.sizeOf(context).height * 0.85 - 60;
      return ConstrainedBox(constraints: BoxConstraints(maxHeight: altoMaximo), child: Column(
        mainAxisSize: MainAxisSize.min, children: [
          Padding(padding: const EdgeInsets.fromLTRB(14, 10, 14, 0), child: SizedBox(width: double.infinity,
            child: SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, icon: const Icon(Icons.volunteer_activism_outlined),
                  label: Text(tr(context, 'servicios'))),
                ButtonSegment(value: true, icon: const Icon(Icons.work_outline),
                  label: Text(tr(context, 'vacantes'))),
              ],
              selected: {_buscarVacantes},
              onSelectionChanged: (seleccion) => setState(() => _buscarVacantes = seleccion.first),
            ))),
          Flexible(child: _buscarVacantes
            ? PanelVacantes(repositorio: vacantes, alAbrirVacante: (id) => abrirVacante(context, id))
            : _panelServicios()),
        ]));
    });
  }

  Widget _panelServicios() => PanelKevin(
    candidatos: _candidatos, respuestas: _respuestas, paso: _paso,
    verResultados: _verResultados, verTodas: _verTodas,
    alResponder: _responder, alRetroceder: _retroceder,
    alVerTodas: () => setState(() => _verTodas = !_verTodas),
    alVerResultados: () => setState(() => _verResultados = true),
    alContinuar: () => setState(() => _verResultados = false),
    alReiniciar: _reiniciar,
    alAbrirServicio: (id) => widget.abrirServicio(context, id),
  );

  @override
  Widget build(BuildContext context) {
    final abajo = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: Stack(children: [
        if (_verLista)
          // Lista: la barra queda fija arriba y la lista pasa por debajo.
          SafeArea(bottom: false, child: Stack(children: [
            Padding(padding: const EdgeInsets.only(top: 72), child: _conCentros((centros) => ListaCentros(
              centros: centros, alAbrir: _abrirCentro,
              cabecera: [TituloLista(titulo: tr(context, 'centros'),
                recuento: tr(context, 'numResultados', {'cantidad': centros.length}))]))),
            // La barra (y Kevin, al desplegarse) queda encima de la lista.
            Positioned(top: 12, left: 16, right: 16,
              child: _limitarAncho(context, _barra(flotante: _kevinAbierto))),
          ]))
        else ...[
          // Mapa a pantalla completa; la barra de Kevin flota encima.
          Positioned.fill(child: _conCentros((centros) => MapaCentros(centros: centros,
            mapaBaseFalla: _mapaBaseFalla, alFallar: _mapaNoCarga,
            alVerLista: () => setState(() => _verLista = true),
            alSeleccionar: (centro) => mostrarTarjetaCentro(context, centro, _abrirCentro)))),
          Positioned(top: 0, left: 0, right: 0, child: SafeArea(bottom: false, child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: _limitarAncho(context, Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              // Al abrir Kevin, la barra crece hacia abajo con las preguntas dentro.
              _barra(flotante: true),
              if (!_kevinAbierto) ...[const SizedBox(height: 10), _chipSinUbicacion()],
            ]))))),
        ],
        // Con el panel cerrado: la píldora para cambiar entre mapa y lista.
        if (!_kevinAbierto)
          Positioned(left: 0, right: 0, bottom: 16 + abajo, child: Center(child: PildoraFlotante(
            icono: _verLista ? Icons.map_outlined : Icons.list,
            texto: tr(context, _verLista ? 'verMapa' : 'verLista'),
            alPulsar: () => setState(() => _verLista = !_verLista)))),
      ]),
    );
  }
}
