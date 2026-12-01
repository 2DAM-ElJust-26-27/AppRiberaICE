/// Estado del modo de alto contraste.
library;

import 'package:flutter/foundation.dart';

/// true significa alto contraste; la app escucha este valor y cambia de tema.
final ValueNotifier<bool> altoContraste = ValueNotifier<bool>(false);