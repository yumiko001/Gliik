import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'models/perfil_infantil.dart';
import 'models/serie.dart';
import 'services/series_service.dart';
import 'services/auth_perfiles_service.dart';
import 'theme/gliik_colors.dart';
import 'screens/login_page.dart';
import 'screens/perfiles_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Sube las 5 series de prueba la primera vez sin bloquear el arranque si falla
  try {
    await SeriesService().subirSeriesDePrueba();
  } catch (e) {
    debugPrint('Aviso al inicializar series de prueba: $e');
  }

  runApp(const GliikApp());
}

// ==========================================
// APLICACIÓN PRINCIPAL
// ==========================================
class GliikApp extends StatelessWidget {
  const GliikApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gliik',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: GliikColors.negroFondo,
        colorScheme: const ColorScheme.dark(
          primary: GliikColors.rosaPrincipal,
          secondary: GliikColors.rosaSuave,
          surface: GliikColors.negroTarjeta,
          onPrimary: GliikColors.negroFondo,
          onSurface: GliikColors.blanco,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: GliikColors.negroFondo,
          elevation: 0,
        ),
        useMaterial3: true,
      ),
      home: StreamBuilder(
        stream: AuthPerfilesService().cambiosDeSesion,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(
                  color: GliikColors.rosaPrincipal,
                ),
              ),
            );
          }
          // Si hay usuario logueado -> pantalla de perfiles; si no -> login
          return snapshot.hasData ? const PerfilesPage() : const LoginPage();
        },
      ),
    );
  }
}

// ==========================================
// PANTALLA 1: CATÁLOGO Y BUSCADOR POR ETIQUETAS
// ==========================================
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
    // Aplica automáticamente los filtros guardados en el perfil infantil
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
            // 1. BARRA DE BÚSQUEDA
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

            // 2. CABECERA DE FILTROS + BOTÓN LIMPIAR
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

            // 3. CHIPS DE ETIQUETAS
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

            // 4. GRID RESPONSIVO EN TIEMPO REAL DESDE FIRESTORE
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
                          return _SerieCard(serie: seriesFiltradas[index]);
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

// ==========================================
// TARJETA DE SERIE
// ==========================================
class _SerieCard extends StatelessWidget {
  final Serie serie;

  const _SerieCard({required this.serie});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetalleSeriePage(serie: serie),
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

// ==========================================
// PANTALLA 2: DETALLE DE SERIE
// ==========================================
class DetalleSeriePage extends StatelessWidget {
  final Serie serie;

  const DetalleSeriePage({super.key, required this.serie});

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