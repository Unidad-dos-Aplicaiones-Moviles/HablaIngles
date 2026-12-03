import 'package:flutter/material.dart';

import '../vm/dictado_vm.dart';
import '../vm/escritura_vm.dart';
import '../vm/lectura_vm.dart';
import '../vm/pronunciacion_vm.dart';

class PantallaPractica extends StatefulWidget {
  final PronunciacionViewModel pronunciacion;
  final DictadoViewModel dictado;
  final LecturaViewModel lectura;
  final EscrituraViewModel escritura;

  const PantallaPractica({
    super.key,
    required this.pronunciacion,
    required this.dictado,
    required this.lectura,
    required this.escritura,
  });

  @override
  State<PantallaPractica> createState() => _PantallaPracticaState();
}

class _PantallaPracticaState extends State<PantallaPractica> {
  final _dictadoCtrl = TextEditingController();
  final _escrituraCtrl = TextEditingController();

  @override
  void dispose() {
    _dictadoCtrl.dispose();
    _escrituraCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Column(
        children: [
          const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Pronunciación'),
              Tab(text: 'Dictado'),
              Tab(text: 'Lectura'),
              Tab(text: 'Escritura'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _tabPronunciacion(),
                _tabDictado(),
                _tabLectura(),
                _tabEscritura(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabPronunciacion() {
    final vm = widget.pronunciacion;
    return AnimatedBuilder(
      animation: vm,
      builder: (context, _) {
        final porPracticar = vm.resultado?.porPracticar ?? const <String>[];
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(vm.actual.ingles, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(vm.actual.espanol),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: vm.ocupado ? null : () => vm.escucharModelo(),
                  icon: const Icon(Icons.volume_up),
                  label: const Text('Escuchar'),
                ),
                OutlinedButton(
                  onPressed: vm.ocupado ? null : () => vm.escucharModelo(lento: true),
                  child: const Text('Lento (0.6x)'),
                ),
                FilledButton.tonalIcon(
                  onPressed: vm.ocupado ? null : vm.grabar,
                  icon: const Icon(Icons.mic),
                  label: const Text('Grabar'),
                ),
                TextButton(
                  onPressed: vm.ocupado ? null : vm.siguiente,
                  child: const Text('Siguiente'),
                ),
              ],
            ),
            if (vm.error != null) ...[
              const SizedBox(height: 12),
              Text(vm.error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            if (vm.resultado != null) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'Dijiste: "${vm.escuchado ?? ''}"\n'
                    'Puntaje: ${(vm.resultado!.puntaje * 100).round()}% '
                    '(${vm.resultado!.aprobado ? "Aprobado" : "Sigue intentando"})'
                    '${porPracticar.isNotEmpty ? "\nPor practicar: ${porPracticar.join(", ")}" : ""}',
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _tabDictado() {
    final vm = widget.dictado;
    return AnimatedBuilder(
      animation: vm,
      builder: (context, _) {
        final porPracticar = vm.resultado?.porPracticar ?? const <String>[];
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Reproducciones: ${vm.reproducciones}'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: vm.ocupado ? null : () => vm.reproducir(),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Reproducir'),
                ),
                OutlinedButton(
                  onPressed: vm.ocupado ? null : () => vm.reproducir(lento: true),
                  child: const Text('Lento'),
                ),
                TextButton(
                  onPressed: vm.ocupado
                      ? null
                      : () {
                          _dictadoCtrl.clear();
                          vm.siguiente();
                        },
                  child: const Text('Siguiente'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _dictadoCtrl,
              decoration: const InputDecoration(
                labelText: 'Escribe lo que escuchaste',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: vm.ocupado ? null : () => vm.enviar(_dictadoCtrl.text),
              child: const Text('Verificar'),
            ),
            if (vm.error != null) ...[
              const SizedBox(height: 8),
              Text(vm.error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            if (vm.resultado != null) ...[
              const SizedBox(height: 12),
              Text(
                'Puntaje: ${(vm.resultado!.puntaje * 100).round()}% '
                '(${vm.resultado!.aprobado ? "Aprobado" : "Sigue intentando"})'
                '${porPracticar.isNotEmpty ? " — Revisar: ${porPracticar.join(", ")}" : ""}',
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _tabLectura() {
    final vm = widget.lectura;
    return AnimatedBuilder(
      animation: vm,
      builder: (context, _) {
        final lecturaActual = vm.actual;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(lecturaActual.titulo, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(lecturaActual.texto),
            const Divider(height: 24),
            for (var pIdx = 0; pIdx < lecturaActual.preguntas.length; pIdx++) ...[
              Text('${pIdx + 1}. ${lecturaActual.preguntas[pIdx].enunciado}',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              for (var oIdx = 0; oIdx < lecturaActual.preguntas[pIdx].opciones.length; oIdx++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: OutlinedButton(
                    onPressed: vm.respuestas.containsKey(pIdx) ? null : () => vm.responder(pIdx, oIdx),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(lecturaActual.preguntas[pIdx].opciones[oIdx]),
                    ),
                  ),
                ),
              const SizedBox(height: 10),
            ],
            if (vm.terminado)
              Text(
                'Resultado: ${vm.correctas}/${lecturaActual.preguntas.length} (${(vm.puntaje * 100).round()}%)',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            TextButton(
              onPressed: vm.siguienteTexto,
              child: const Text('Siguiente lectura'),
            ),
          ],
        );
      },
    );
  }

  Widget _tabEscritura() {
    final vm = widget.escritura;
    return AnimatedBuilder(
      animation: vm,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Tema: ${vm.tema}', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            TextField(
              controller: _escrituraCtrl,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: 'Escribe tu texto en inglés...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: vm.ocupado ? null : () => vm.enviar(_escrituraCtrl.text),
              child: const Text('Revisar texto'),
            ),
            if (vm.error != null) ...[
              const SizedBox(height: 8),
              Text(vm.error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            if (vm.resultado != null) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(vm.resultado!.respuesta),
                      if (vm.resultado!.textoCorregido != null) ...[
                        const SizedBox(height: 8),
                        const Text('Texto corregido:', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(vm.resultado!.textoCorregido!),
                      ],
                      for (final c in vm.resultado!.correcciones) ...[
                        const SizedBox(height: 6),
                        Text('• "${c.original}" → "${c.corregido}" (${c.explicacion})'),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}