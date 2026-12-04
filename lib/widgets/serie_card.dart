import 'package:material_ui/material_ui.dart';

import '../models/serie.dart';
import '../screens/serie_details.dart';
import '../theme/gliik_colors.dart';

class SerieCard extends StatelessWidget {
  final Serie serie;

  const SerieCard({super.key, required this.serie});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailsSeriePage(serie: serie),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: GliikColors.negroTarjeta,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: GliikColors.rosaSuave.withAlpha(60),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    serie.imagenUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: GliikColors.rosaPrincipal.withAlpha(40),
                      child: const Icon(
                        Icons.movie_rounded,
                        size: 48,
                        color: GliikColors.rosaSuave,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: GliikColors.rosaPrincipal,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${serie.edadMinima}-${serie.edadMaxima} años',
                        style: const TextStyle(
                          color: GliikColors.negroFondo,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      serie.titulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: GliikColors.blanco,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      serie.sinopsis,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: GliikColors.grisTexto,
                        fontSize: 13,
                      ),
                    ),
                    const Spacer(),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: serie.etiquetas.take(2).map((etiqueta) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: GliikColors.rosaSuave,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            nombresEtiquetas[etiqueta] ?? etiqueta,
                            style: const TextStyle(
                              color: GliikColors.negroFondo,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}