import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/serie.dart';

class SeriesService {
  final CollectionReference> _seriesRef =
  FirebaseFirestore.instance.collection('series');

  /// Escucha en tiempo real las series desde Firebase.
  /// Si hay etiquetas seleccionadas, filtra primero en la nube con arrayContains
  /// y luego garantiza en cliente que se cumplan TODAS las etiquetas marcadas.
  Stream<List<Serie>> obtenerSeries({
  String textoBusqueda = '',
  Set<String> etiquetasSeleccionadas = const {},
  }) {
  Query> consulta = _seriesRef;

  // Filtro directo en Cloud Firestore por la primera etiqueta marcada
  if (etiquetasSeleccionadas.isNotEmpty) {
  consulta = consulta.where(
  'etiquetas',
  arrayContains: etiquetasSeleccionadas.first,
  );
  }

  return consulta.snapshots().map((snapshot) {
  final todas = snapshot.docs
      .map((doc) => Serie.fromFirestore(doc))
      .toList();

  return todas.where((serie) {
  final coincideTitulo = serie.titulo
      .toLowerCase()
      .contains(textoBusqueda.toLowerCase());

  final coincideTodasLasEtiquetas = etiquetasSeleccionadas.every(
  (etiqueta) => serie.etiquetas.contains(etiqueta),
  );

  return coincideTitulo && coincideTodasLasEtiquetas;
  }).toList();
  });
  }

  /// Sube 5 series iniciales a Firestore si la colección está vacía
  Future<void> subirSeriesDePrueba() async {
  final existentes = await _seriesRef.limit(1).get();
  if (existentes.docs.isNotEmpty) return;

  const seriesIniciales = [
  Serie(
  id: '',
  titulo: 'El Oso de la Casa Azul',
  sinopsis: 'Historias tranquilas con música suave y rutinas predecibles.',
  edadMinima: 3,
  edadMaxima: 6,
  imagenUrl: 'https://picsum.photos/seed/oso/400/250',
  etiquetas: ['tea_ritmo_pausado', 'sin_destellos', 'volumen_suave'],
  ),
  Serie(
  id: '',
  titulo: 'Pingu',
  sinopsis: 'Aventuras cotidianas en el Polo Sur con animación stop-motion y diálogos simples.',
  edadMinima: 3,
  edadMaxima: 7,
  imagenUrl: 'https://picsum.photos/seed/pingu/400/250',
  etiquetas: ['tea_ritmo_pausado', 'sin_destellos', 'daltonismo_alto_contraste'],
  ),
  Serie(
  id: '',
  titulo: 'David el Gnomo',
  sinopsis: 'Relatos clásicos sobre la naturaleza, los animales y la empatía.',
  edadMinima: 5,
  edadMaxima: 10,
  imagenUrl: 'https://picsum.photos/seed/gnomo/400/250',
  etiquetas: ['sin_destellos', 'volumen_suave', 'narrativa_clasica'],
  ),
  Serie(
  id: '',
  titulo: 'Pocoyó',
  sinopsis: 'Fondo blanco limpio y personajes con colores muy diferenciados para descubrir el mundo.',
  edadMinima: 2,
  edadMaxima: 5,
  imagenUrl: 'https://picsum.photos/seed/pocoyo/400/250',
  etiquetas: ['daltonismo_alto_contraste', 'tea_ritmo_pausado', 'sin_destellos'],
  ),
  Serie(
  id: '',
  titulo: 'Las Tres Mellizas',
  sinopsis: 'Viajes por cuentos clásicos con humor y ritmo moderado.',
  edadMinima: 6,
  edadMaxima: 10,
  imagenUrl: 'https://picsum.photos/seed/mellizas/400/250',
  etiquetas: ['narrativa_clasica', 'volumen_suave'],
  ),
  ];

  final batch = FirebaseFirestore.instance.batch();
  for (final serie in seriesIniciales) {
  batch.set(_seriesRef.doc(), serie.toMap());
  }
  await batch.commit();
  }
}