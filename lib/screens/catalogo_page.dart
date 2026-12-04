import 'package:material_ui/material_ui.dart';

import '../models/perfil_infantil.dart';
import '../models/serie.dart';
import '../services/series_service.dart';
import '../theme/gliik_colors.dart';
import '../widgets/serie_card.dart';

class CatalogoPage extends StatefulWidget {
  final PerfilInfantil? perfil;

  const CatalogoPage({super.key, this.perfil});

  @override
  State<CatalogoPage> createState() => _CatalogoPageState();
}

class _CatalogoPageState extends State<CatalogoPage> {
  final SeriesService _seriesService = SeriesService();
  final TextEditingController _busquedaCtrl = TextEditingController();
  String _textoBusqueda = '';
  final Set<String> _etiquetasSeleccionadas = {};

  @override
  void initState() {
    super.initState();
    final perfil = widget.perfil;
    if (perfil != null) {
      _etiquetasSeleccionadas.addAll(perfil.etiquetasPermitidas);
      if (perfil.filtroDaltonismo) {
        _etiquetasSeleccionadas.add('daltonismo_alto_contraste');
      }
    }
  }

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final perfil = widget.perfil;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: GliikColors.rosaPrincipal,
                shape: BoxShape.circle,
                border: Border.all(color: GliikColors.blanco, width: 2),
              ),
              alignment: Alignment.center,
              child: const Text(
                'G',
                style: TextStyle(
                  color: GliikColors.blanco,
                  fontWeight: FontWeight.w900,
                  fontSize: 22,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Gliik',
              style: TextStyle(
                color: GliikColors.blanco,
                fontWeight: FontWeight.bold,
                fontSize: 24,
                letterSpacing: 0.5,
              ),
            ),
            if (perfil != null) ...[
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: GliikColors.negroTarjeta,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: GliikColors.rosaSuave.withAlpha(120),
                  ),
                ),
                child: Text(
                  perfil.alias,
                  style: const TextStyle(
                    color: GliikColors.rosaSuave,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Modo TV disponible en el Sprint 3'),
                    backgroundColor: GliikColors.rosaPrincipal,
                  ),
                );
              },
              icon: const Icon(Icons.tv_rounded, size: 18),
              label: const Text(
                'Modo TV',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: GliikColors.rosaPrincipal,
                foregroundColor: GliikColors.negroFondo,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Barra de búsqueda
            TextField(
              controller: _busquedaCtrl,
              onChanged: (valor) => setState(() => _textoBusqueda = valor),
              style: const TextStyle(color: GliikColors.blanco),
              decoration: InputDecoration(
                hintText: 'Buscar series clásicas...',
                hintStyle: const TextStyle(color: GliikColors.grisTexto),
                prefixIcon: const Icon(
                  Icons.search,
                  color: GliikColors.rosaPrincipal,
                ),
                filled: true,
                fillColor: GliikColors.negroTarjeta,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: GliikColors.rosaSuave.withAlpha(80),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: GliikColors.rosaPrincipal,
                    width: 2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 2. Cabecera de filtros
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Filtros de accesibilidad',
                  style: TextStyle(
                    color: GliikColors.rosaSuave,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (_etiquetasSeleccionadas.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      setState(() => _etiquetasSeleccionadas.clear());
                    },
                    child: const Text(
                      'Limpiar filtros',
                      style: TextStyle(color: GliikColors.rosaPrincipal),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),

            // 3. Chips de etiquetas
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: nombresEtiquetas.entries.map((entry) {
                final clave = entry.key;
                final etiquetaVisible = entry.value;
                final seleccionada = _etiquetasSeleccionadas.contains(clave);

                return FilterChip(
                  label: Text(
                    etiquetaVisible,
                    style: TextStyle(
                      color: seleccionada
                          ? GliikColors.negroFondo
                          : GliikColors.blanco,
                      fontWeight:
                      seleccionada ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  selected: seleccionada,
                  selectedColor: GliikColors.rosaPrincipal,
                  backgroundColor: GliikColors.negroTarjeta,
                  checkmarkColor: GliikColors.negroFondo,
                  side: BorderSide(
                    color: seleccionada
                        ? GliikColors.rosaPrincipal
                        : GliikColors.rosaSuave.withAlpha(120),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  onSelected: (activo) {
                    setState(() {
                      if (activo) {
                        _etiquetasSeleccionadas.add(clave);
                      } else {
                        _etiquetasSeleccionadas.remove(clave);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 18),

            // 4. Grid de series en tiempo real desde Firestore
            Expanded(
              child: StreamBuilder<List<Serie>>(
                stream: _seriesService.obtenerSeries(
                  textoBusqueda: _textoBusqueda,
                  etiquetasSeleccionadas: _etiquetasSeleccionadas,
                ),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: GliikColors.rosaPrincipal,
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error al conectar con el catálogo: ${snapshot.error}',
                        style: const TextStyle(color: GliikColors.rosaSuave),
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  final seriesFiltradas = snapshot.data ?? [];

                  if (seriesFiltradas.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.filter_alt_off_rounded,
                            size: 56,
                            color: GliikColors.rosaSuave,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No hay series que cumplan todos esos filtros.',
                            style: TextStyle(
                              color: GliikColors.blanco,
                              fontSize: 16,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: () {
                              setState(() {
                                _busquedaCtrl.clear();
                                _textoBusqueda = '';
                                _etiquetasSeleccionadas.clear();
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: GliikColors.rosaPrincipal,
                              ),
                              foregroundColor: GliikColors.rosaPrincipal,
                            ),
                            child: const Text('Mostrar todo el catálogo'),
                          ),
                        ],
                      ),
                    );
                  }

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      int columnas = 1;
                      if (constraints.maxWidth > 1000) {
                        columnas = 4;
                      } else if (constraints.maxWidth > 700) {
                        columnas = 3;
                      } else if (constraints.maxWidth > 480) {
                        columnas = 2;
                      }

                      return GridView.builder(
                        itemCount: seriesFiltradas.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columnas,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.88,
                        ),
                        itemBuilder: (context, index) {
                          return SerieCard(serie: seriesFiltradas[index]);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}