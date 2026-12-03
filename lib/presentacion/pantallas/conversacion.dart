import 'package:flutter/material.dart';

import '../vm/conversacion_vm.dart';

class PantallaConversacion extends StatefulWidget {
  final ConversacionViewModel vm;

  const PantallaConversacion({super.key, required this.vm});

  @override
  State<PantallaConversacion> createState() => _PantallaConversacionState();
}

class _PantallaConversacionState extends State<PantallaConversacion> {
  final _controlador = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.vm.iniciar();
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    final texto = _controlador.text;
    _controlador.clear();
    await widget.vm.enviar(texto);
    if (widget.vm.textoNoEnviado != null && _controlador.text.isEmpty) {
      _controlador.text = widget.vm.textoNoEnviado!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.vm,
      builder: (context, _) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Tutor en vivo'),
                  IconButton(
                    tooltip: 'Auto-voz',
                    onPressed: widget.vm.alternarAutoVoz,
                    icon: Icon(widget.vm.autoVoz ? Icons.volume_up : Icons.volume_off),
                  ),
                ],
              ),
            ),
            if (widget.vm.error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Text(widget.vm.error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: widget.vm.historial.length,
                itemBuilder: (context, i) {
                  final m = widget.vm.historial[i];
                  return Align(
                    alignment: m.delEstudiante ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: m.delEstudiante
                            ? Theme.of(context).colorScheme.primaryContainer
                            : Theme.of(context).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(m.texto),
                    ),
                  );
                },
              ),
            ),
            if (widget.vm.ultimasCorrecciones.isNotEmpty)
              Container(
                width: double.infinity,
                color: Theme.of(context).colorScheme.secondaryContainer,
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Correcciones del último turno:', style: TextStyle(fontWeight: FontWeight.bold)),
                    for (final c in widget.vm.ultimasCorrecciones)
                      Text('• "${c.original}" → "${c.corregido}": ${c.explicacion}'),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: widget.vm.ocupado ? null : widget.vm.dictar,
                    icon: const Icon(Icons.mic),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _controlador,
                      enabled: !widget.vm.ocupado,
                      decoration: const InputDecoration(
                        hintText: 'Escribe en inglés...',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _enviar(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: widget.vm.ocupado ? null : _enviar,
                    child: const Text('Enviar'),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}