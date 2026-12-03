import 'package:cloud_firestore/cloud_firestore.dart';

// Etiquetas oficiales de accesibilidad para el buscador y las tarjetas
const Map<String, String> nombresEtiquetas = {
  'tea_ritmo_pausado': 'Ritmo pausado (TEA)',
  'volumen_suave': 'Volumen suave',
  'sin_destellos': 'Sin destellos (Epilepsia)',
  'daltonismo_alto_contraste': 'Alto contraste (Daltonismo)',
  'audiodescripcion': 'Con audiodescripción',
  'subtitulos_adaptados': 'Subtítulos claros',
  'sin_dialogos': 'Sin diálogos (Visual)',
  'episodios_cortos': 'Episodios cortos (< 10 min)',
  'narrativa_clasica': 'Narrativa clásica',
};

class Serie {
  final String id;
  final String titulo;
  final String sinopsis;
  final int edadMinima;
  final int edadMaxima;
  final String imagenUrl;
  final List<String> etiquetas;

  const Serie({
    required this.id,
    required this.titulo,
    required this.sinopsis,
    required this.edadMinima,
    required this.edadMaxima,
    required this.imagenUrl,
    required this.etiquetas,
  });

  // Convierte un documento de Firestore en un objeto Serie
  factory Serie.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Serie(
      id: doc.id,
      titulo: data['titulo'] ?? 'Sin título',
      sinopsis: data['sinopsis'] ?? '',
      edadMinima: (data['edad_minima'] ?? 0) as int,
      edadMaxima: (data['edad_maxima'] ?? 12) as int,
      imagenUrl: data['imagen_url'] ?? '',
      etiquetas: List<String>.from(data['etiquetas'] ?? []),
    );
  }

  // Convierte un objeto Serie en un mapa para subirlo a Firestore
  Map<String, dynamic> toMap() {
  return {
  'titulo': titulo,
  'sinopsis': sinopsis,
  'edad_minima': edadMinima,
  'edad_maxima': edadMaxima,
  'imagen_url': imagenUrl,
  'etiquetas': etiquetas,
  };
  }
}