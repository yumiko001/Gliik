import 'package:cloud_firestore/cloud_firestore.dart';

class Episodio {
  final String id;
  final String serieId;
  final String titulo;
  final int numero;
  final int duracionMinutos;
  final String videoUrl;
  final String miniaturaUrl;

  const Episodio({
    required this.id,
    required this.serieId,
    required this.titulo,
    required this.numero,
    required this.duracionMinutos,
    required this.videoUrl,
    required this.miniaturaUrl,
  });

  factory Episodio.fromFirestore(
    DocumentSnapshot doc,
    String serieId,
  ) {
    final data =
        (doc.data() as Map<String, dynamic>? ?? <String, dynamic>{});
    return Episodio(
      id: doc.id,
      serieId: serieId,
      titulo: data['titulo'] ?? 'Episodio',
      numero: (data['numero'] ?? 1) as int,
      duracionMinutos: (data['duracion_minutos'] ?? 10) as int,
      videoUrl: data['video_url'] ?? '',
      miniaturaUrl: data['miniatura_url'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
  return {
  'titulo': titulo,
  'numero': numero,
  'duracion_minutos': duracionMinutos,
  'video_url': videoUrl,
  'miniatura_url': miniaturaUrl,
  };
  }
}