import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/serie.dart';
import 'dart:convert';
import 'package:flutter/services.dart';

class SeriesService {
  final CollectionReference _seriesRef =
  FirebaseFirestore.instance.collection('series');

  /// Escucha en tiempo real las series desde Firebase.
  /// Si hay etiquetas seleccionadas, filtra primero en la nube con arrayContains
  /// y luego garantiza en cliente que se cumplan TODAS las etiquetas marcadas.
  Stream<List<Serie>> obtenerSeries({
    String textoBusqueda = '',
    Set<String> etiquetasSeleccionadas = const {},
  }) {
    Query consulta = _seriesRef;

    // Filtro directo en Cloud Firestore por la primera etiqueta marcada
    if (etiquetasSeleccionadas.isNotEmpty) {
      consulta = consulta.where(
        'etiquetas',
        arrayContains: etiquetasSeleccionadas.first,
      );
    }

    final busquedaLimpia = textoBusqueda.trim().toLowerCase();

    return consulta.snapshots().map((snapshot) {
      final todas = snapshot.docs
          .map((doc) => Serie.fromFirestore(doc))
          .toList();

      return todas.where((serie) {
        final coincideTitulo = busquedaLimpia.isEmpty ||
            serie.titulo.toLowerCase().contains(busquedaLimpia);

        final coincideTodasLasEtiquetas = etiquetasSeleccionadas.every(
              (etiqueta) => serie.etiquetas.contains(etiqueta),
        );

        return coincideTitulo && coincideTodasLasEtiquetas;
      }).toList();
    });
  }

  /// sube las series con sus etiquetas a traves del archivo json
  Future<void> subirSeriesDePrueba() async {
    final existentes = await _seriesRef.limit(1).get();
    if (existentes.docs.isNotEmpty) return;

    final String contenidoJson = await rootBundle.loadString(
        'assets/series.json');
    final List<dynamic> lista = json.decode(contenidoJson);

    final batch = FirebaseFirestore.instance.batch();
    for (final item in lista) {
      batch.set(_seriesRef.doc(), Map<String, dynamic>.from(item));
    }
    await batch.commit();
  }
}