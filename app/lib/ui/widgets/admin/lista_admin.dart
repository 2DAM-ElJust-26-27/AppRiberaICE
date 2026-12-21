/// Lista común de las pantallas de administración: buscador, recuento, botón «Nou»
/// y una fila por elemento con «editar» al tocar y «esborrar» a la derecha.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/widgets/common/indicador_carga.dart';
import 'package:connectant_ribera/ui/widgets/common/mensaje_error.dart';

class ListaAdmin<T> extends StatefulWidget {
  final String titulo;
  final Future<List<T>> elementos;
  final String Function(T) nombre;
  final String? Function(T) detalle;
  final IconData icono;
  /// null = este rol no puede crear.
  final VoidCallback? alCrear;
  final void Function(T) alAbrir;
  /// null = este rol no puede borrar.
  final void Function(T)? alBorrar;
  final Future<void> Function() alRecargar;
  /// Si el elemento está activo. null = esta lista no tiene activar/desactivar.
  final bool Function(T)? activo;
  /// Activa o desactiva el elemento (interruptor de la fila).
  final void Function(T, bool)? alCambiarActivo;
  const ListaAdmin({super.key, required this.titulo, required this.elementos, required this.nombre,
    required this.detalle, required this.icono, required this.alAbrir, required this.alRecargar,
    this.alCrear, this.alBorrar, this.activo, this.alCambiarActivo});

  @override
  State<ListaAdmin<T>> createState() => _ListaAdminState<T>();
}

class _ListaAdminState<T> extends State<ListaAdmin<T>> {
  String _filtro = '';

  /// Búsqueda sin distinguir mayúsculas.
  List<T> _filtrar(List<T> todos) => _filtro.isEmpty ? todos : [
    for (final e in todos)
      if (widget.nombre(e).toLowerCase().contains(_filtro.toLowerCase())) e,
  ];

  /// Una fila: el desactivado se ve atenuado y con la etiqueta «Desactivat».
  Widget _fila(BuildContext context, T e) {
    final activo = widget.activo == null || widget.activo!(e);
    final detalle = widget.detalle(e);
    final textos = [if (!activo) tr(context, 'desactivadoEtiqueta'), if (detalle != null && detalle.isNotEmpty) detalle];
    return Card(child: Opacity(opacity: activo ? 1 : 0.6, child: ListTile(
      leading: Icon(activo ? widget.icono : Icons.visibility_off_outlined),
      title: Text(widget.nombre(e)),
      subtitle: textos.isEmpty ? null : Text(textos.join(' · ')),
      onTap: () => widget.alAbrir(e),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        if (widget.alCambiarActivo != null) Tooltip(
          message: tr(context, activo ? 'desactivar' : 'activar'),
          child: Switch(value: activo, onChanged: (valor) => widget.alCambiarActivo!(e, valor))),
        if (widget.alBorrar != null) IconButton(tooltip: tr(context, 'borrar'), icon: const Icon(Icons.delete_outline),
          onPressed: () => widget.alBorrar!(e))
        else if (widget.alCambiarActivo == null) const Icon(Icons.chevron_right),
      ]),
    )));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.titulo)),
    floatingActionButton: widget.alCrear == null ? null : FloatingActionButton.extended(
      onPressed: widget.alCrear, icon: const Icon(Icons.add), label: Text(tr(context, 'nuevo'))),
    body: FutureBuilder<List<T>>(future: widget.elementos, builder: (context, snapshot) {
      if (snapshot.hasError) return MensajeError(snapshot.error);
      if (!snapshot.hasData) return const IndicadorCarga();
      final visibles = _filtrar(snapshot.data!);
      return RefreshIndicator(onRefresh: widget.alRecargar, child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          TextField(
            decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: tr(context, 'buscar'),
              border: const OutlineInputBorder()),
            onChanged: (texto) => setState(() => _filtro = texto.trim())),
          Padding(padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(tr(context, 'numResultados', {'cantidad': visibles.length}))),
          if (visibles.isEmpty) Padding(padding: const EdgeInsets.all(24),
            child: Text(tr(context, 'listaVacia'), textAlign: TextAlign.center)),
          for (final e in visibles) _fila(context, e),
        ],
      ));
    }),
  );
}
