import 'package:flutter/material.dart';

import '../vm/aprendizaje_vm.dart';

class PantallaInicio extends StatelessWidget {
  final AprendizajeViewModel vm;
  final VoidCallback alPracticar;

  const PantallaInicio({super.key, required this.vm, required this.alPracticar});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: vm,
      builder: (context, _) {
        final totalMinutos = vm.plan.fold<int>(0, (acc, b) => acc + b.minutos);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nivel actual: ${vm.nivel.name.toUpperCase()}',
                        style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 6),
                    Text('Plan diario sugerido: $totalMinutos minutos'),
                    const SizedBox(height: 12),
                    if (vm.puedeSubirDeNivel)
                      FilledButton(
                        onPressed: vm.subirDeNivel,
                        child: const Text('Subir de nivel'),
                      ),
                    FilledButton.tonal(
                      onPressed: alPracticar,
                      child: const Text('Ir a conversar'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text('Bloques de hoy', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final bloque in vm.plan)
              Card(
                child: ListTile(
                  title: Text('${bloque.habilidad.name} (${bloque.minutos} min)'),
                  subtitle: Text(bloque.esRefuerzo ? 'Refuerzo de habilidad débil' : 'Práctica regular'),
                ),
              ),
          ],
        );
      },
    );
  }
}