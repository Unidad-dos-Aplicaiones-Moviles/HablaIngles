import 'package:flutter/material.dart';

import '../vm/repaso_vm.dart';

class PantallaRepaso extends StatelessWidget {
  final RepasoViewModel vm;

  const PantallaRepaso({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: vm,
      builder: (context, _) {
        if (vm.terminado || vm.actual == null) {
          return const Center(
            child: Text('¡No tienes tarjetas pendientes por hoy!'),
          );
        }
        final tarjeta = vm.actual!;
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Pendientes hoy: ${vm.restantes}'),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(tarjeta.traduccion, style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 12),
                      if (vm.respuestaVisible)
                        Text(tarjeta.frase, style: Theme.of(context).textTheme.titleLarge)
                      else
                        FilledButton(
                          onPressed: vm.mostrarRespuesta,
                          child: const Text('Mostrar respuesta'),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (vm.respuestaVisible)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(onPressed: () => vm.calificar(1), child: const Text('Otra vez')),
                    OutlinedButton(onPressed: () => vm.calificar(3), child: const Text('Difícil')),
                    FilledButton.tonal(onPressed: () => vm.calificar(4), child: const Text('Bien')),
                    FilledButton(onPressed: () => vm.calificar(5), child: const Text('Fácil')),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}