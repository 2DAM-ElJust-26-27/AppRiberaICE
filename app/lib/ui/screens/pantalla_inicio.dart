/// Gestiona exclusivamente la pestaña principal seleccionada.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:connectant_ribera/ui/widgets/common/navegacion_adaptativa.dart';

class PantallaInicio extends StatefulWidget {
  final List<Widget> pantallas;
  const PantallaInicio({super.key, required this.pantallas});
  @override
  State<PantallaInicio> createState() => _PantallaInicioState();
}

class _PantallaInicioState extends State<PantallaInicio> {
  int _pestana = 0;

  @override
  Widget build(BuildContext context) {
    // IndexedStack conserva el estado al cambiar de pestaña.
    // Sin barra superior: la barra de estado del móvil es transparente con iconos oscuros.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
      child: NavegacionAdaptativa(
        pantalla: IndexedStack(index: _pestana, children: widget.pantallas),
        indice: _pestana,
        alSeleccionar: (indice) => setState(() => _pestana = indice),
      ),
    );
  }
}
