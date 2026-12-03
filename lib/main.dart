import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'datos/almacen_avance.dart';
import 'datos/tutor_http.dart';
import 'datos/tutor_simulado.dart';
import 'datos/voz_real.dart';
import 'dominio/tutor.dart';
import 'dominio/voz.dart';
import 'presentacion/pantallas/conversacion.dart';
import 'presentacion/pantallas/inicio.dart';
import 'presentacion/pantallas/practica.dart';
import 'presentacion/pantallas/repaso.dart';
import 'presentacion/vm/aprendizaje_vm.dart';
import 'presentacion/vm/conversacion_vm.dart';
import 'presentacion/vm/dictado_vm.dart';
import 'presentacion/vm/escritura_vm.dart';
import 'presentacion/vm/lectura_vm.dart';
import 'presentacion/vm/pronunciacion_vm.dart';
import 'presentacion/vm/repaso_vm.dart';

/// La raíz de composición es el ÚNICO lugar que conoce implementaciones concretas.
/// Para conectar tu proxy real, pasa `--dart-define=TUTOR_URL=https://tu-proxy.example.com/tutor`
/// (y opcionalmente `--dart-define=APP_TOKEN=...`). Sin ese define, usa [TutorSimulado]
/// para poder trabajar sin red ni costo.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final cerebro = AprendizajeViewModel(AlmacenAvancePrefs());
  await cerebro.cargar();

  const urlStr = String.fromEnvironment('TUTOR_URL');
  const tokenStr = String.fromEnvironment('APP_TOKEN');
  final TutorIA tutor = urlStr.isEmpty
      ? TutorSimulado()
      : TutorHttp(
          Uri.parse(urlStr),
          http.Client(),
          tokenApp: tokenStr.isEmpty ? null : tokenStr,
        );

  final Voz voz = VozReal();

  runApp(HablaFluidoApp(cerebro: cerebro, tutor: tutor, voz: voz));
}

class HablaFluidoApp extends StatefulWidget {
  final AprendizajeViewModel cerebro;
  final TutorIA tutor;
  final Voz voz;

  const HablaFluidoApp({
    super.key,
    required this.cerebro,
    required this.tutor,
    required this.voz,
  });

  @override
  State<HablaFluidoApp> createState() => _HablaFluidoAppState();
}

class _HablaFluidoAppState extends State<HablaFluidoApp> {
  int _indice = 0;
  late final ConversacionViewModel _conversacionVm;
  late final PronunciacionViewModel _pronunciacionVm;
  late final DictadoViewModel _dictadoVm;
  late final LecturaViewModel _lecturaVm;
  late final EscrituraViewModel _escrituraVm;

  @override
  void initState() {
    super.initState();
    _conversacionVm = ConversacionViewModel(widget.tutor, widget.voz, widget.cerebro);
    _pronunciacionVm = PronunciacionViewModel(widget.voz, widget.cerebro);
    _dictadoVm = DictadoViewModel(widget.voz, widget.cerebro);
    _lecturaVm = LecturaViewModel(widget.cerebro);
    _escrituraVm = EscrituraViewModel(widget.tutor, widget.cerebro);
  }

  @override
  Widget build(BuildContext context) {
    final pantallas = [
      PantallaInicio(
        vm: widget.cerebro,
        alPracticar: () => setState(() => _indice = 2),
      ),
      PantallaPractica(
        pronunciacion: _pronunciacionVm,
        dictado: _dictadoVm,
        lectura: _lecturaVm,
        escritura: _escrituraVm,
      ),
      PantallaConversacion(vm: _conversacionVm),
      PantallaRepaso(
        vm: RepasoViewModel(widget.cerebro, widget.voz),
      ),
    ];

    return MaterialApp(
      title: 'Habla Fluido',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: Scaffold(
        appBar: AppBar(title: const Text('Habla Fluido')),
        body: pantallas[_indice],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _indice,
          onDestinationSelected: (i) => setState(() => _indice = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home), label: 'Inicio'),
            NavigationDestination(icon: Icon(Icons.fitness_center), label: 'Práctica'),
            NavigationDestination(icon: Icon(Icons.chat), label: 'Conversar'),
            NavigationDestination(icon: Icon(Icons.style), label: 'Repaso'),
          ],
        ),
      ),
    );
  }
}