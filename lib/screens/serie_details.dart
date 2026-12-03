import 'package:flutter/material.dart';
import '../models/serie.dart';
import '../theme/gliik_colors.dart';
import '../screens/serie_details.dart';

class DetailsSeriePage extends StatelessWidget {
  final Serie serie;

  const DetailsSeriePage({super.key, required this.serie});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(serie.titulo),
        foregroundColor: GliikColors.blanco,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.network(
                      serie.imagenUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: GliikColors.negroTarjeta,
                        child: const Icon(
                          Icons.movie_rounded,
                          size: 64,
                          color: GliikColors.rosaPrincipal,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        serie.titulo,
                        style: const TextStyle(
                          color: GliikColors.blanco,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: GliikColors.rosaPrincipal,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        '${serie.edadMinima}-${serie.edadMaxima} años',
                        style: const TextStyle(
                          color: GliikColors.negroFondo,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  serie.sinopsis,
                  style: const TextStyle(
                    color: GliikColors.grisTexto,
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Características sensoriales y de accesibilidad',
                  style: TextStyle(
                    color: GliikColors.rosaSuave,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: serie.etiquetas.map((etiqueta) {
                    return Chip(
                      backgroundColor: GliikColors.rosaSuave,
                      label: Text(
                        nombresEtiquetas[etiqueta] ?? etiqueta,
                        style: const TextStyle(
                          color: GliikColors.negroFondo,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Reproductor disponible en el Sprint 3'),
                          backgroundColor: GliikColors.rosaPrincipal,
                        ),
                      );
                    },
                    icon: const Icon(Icons.play_arrow_rounded, size: 28),
                    label: const Text(
                      'Ver episodio 1',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: GliikColors.rosaPrincipal,
                      foregroundColor: GliikColors.negroFondo,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}