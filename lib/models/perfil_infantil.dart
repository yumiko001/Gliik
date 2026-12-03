import 'package:cloud_firestore/cloud_firestore.dart';

class PerfilInfantil {
  final String id;
  final String alias;
  final int edad;
  final bool filtroDaltonismo;
  final List<String> etiquetasPermitidas;

  const PerfilInfantil({
    required this.id,
    required this.alias,
    required this.edad,
    required this.filtroDaltonismo,
    required this.etiquetasPermitidas,
  });

  factory PerfilInfantil.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    return PerfilInfantil(
      id: doc.id,
      alias: data['alias'] ?? 'Peque',
      edad: (data['edad'] ?? 5) as int,
      filtroDaltonismo: (data['filtro_daltonismo'] ?? false) as bool,
      etiquetasPermitidas: List<String>.from(data['etiquetas_permitidas'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
  return {
  'alias': alias,
  'edad': edad,
  'filtro_daltonismo': filtroDaltonismo,
  'etiquetas_permitidas': etiquetasPermitidas,
  };
  }
}