import 'package:flutter/material.dart';
import '../main.dart' show CatalogoPage;
import '../models/perfil_infantil.dart';
import '../models/serie.dart';
import '../services/auth_perfiles_service.dart';
import '../theme/gliik_colors.dart';
import '../screens/catalogo_page.dart';

class PerfilesPage extends StatelessWidget {
  const PerfilesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = AuthPerfilesService();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '¿Quién está viendo?',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout_rounded, color: GliikColors.rosaSuave),
            onPressed: () => service.cerrarSesion(),
          ),
        ],
      ),
      body: StreamBuilder<List<PerfilInfantil>>(
        stream: service.obtenerPerfiles(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: GliikColors.rosaPrincipal,
              ),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Error al cargar los perfiles. Revisa tu conexión o permisos.',
                style: TextStyle(color: GliikColors.rosaSuave),
              ),
            );
          }

          final perfiles = snapshot.data ?? [];

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Wrap(
                spacing: 20,
                runSpacing: 20,
                alignment: WrapAlignment.center,
                children: [
                  // Tarjetas de perfiles existentes
                  ...perfiles.map(
                        (perfil) => _PerfilCard(
                      perfil: perfil,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CatalogoPage(perfil: perfil),
                          ),
                        );
                      },
                      onDelete: () => service.eliminarPerfil(perfil.id),
                    ),
                  ),

                  // Botón para añadir un perfil nuevo
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _mostrarDialogoCrearPerfil(context, service),
                    child: Container(
                      width: 170,
                      height: 200,
                      decoration: BoxDecoration(
                        color: GliikColors.negroTarjeta,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: GliikColors.rosaPrincipal,
                          width: 2,
                        ),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_circle_outline_rounded,
                            size: 54,
                            color: GliikColors.rosaPrincipal,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Añadir perfil',
                            style: TextStyle(
                              color: GliikColors.blanco,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _mostrarDialogoCrearPerfil(
      BuildContext context,
      AuthPerfilesService service,
      ) {
    final aliasCtrl = TextEditingController();
    int edad = 5;
    bool daltonismo = false;
    final Set<String> etiquetas = {};

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: GliikColors.negroTarjeta,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Nuevo perfil infantil',
                style: TextStyle(color: GliikColors.blanco),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: aliasCtrl,
                      style: const TextStyle(color: GliikColors.blanco),
                      decoration: InputDecoration(
                        labelText: 'Nombre o alias del menor',
                        labelStyle: const TextStyle(
                          color: GliikColors.grisTexto,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: GliikColors.rosaSuave.withAlpha(100),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: GliikColors.rosaPrincipal,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Edad: $edad años',
                      style: const TextStyle(
                        color: GliikColors.rosaSuave,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Slider(
                      value: edad.toDouble(),
                      min: 2,
                      max: 12,
                      divisions: 10,
                      activeColor: GliikColors.rosaPrincipal,
                      onChanged: (v) =>
                          setStateDialog(() => edad = v.round()),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Modo alto contraste (Daltonismo)',
                        style: TextStyle(
                          color: GliikColors.blanco,
                          fontSize: 14,
                        ),
                      ),
                      activeThumbColor: GliikColors.rosaPrincipal,
                      value: daltonismo,
                      onChanged: (v) => setStateDialog(() => daltonismo = v),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Filtros de accesibilidad (Opcional):',
                      style: TextStyle(
                        color: GliikColors.rosaSuave,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Déjalo sin marcar si prefieres ver todo el catálogo.',
                      style: TextStyle(
                        color: GliikColors.grisTexto,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        // Opción para ver todo el catálogo sin restricciones
                        FilterChip(
                          label: Text(
                            'Sin filtros (Todo)',
                            style: TextStyle(
                              fontSize: 12,
                              color: etiquetas.isEmpty && !daltonismo
                                  ? GliikColors.negroFondo
                                  : GliikColors.blanco,
                            ),
                          ),
                          selected: etiquetas.isEmpty && !daltonismo,
                          selectedColor: GliikColors.rosaSuave,
                          backgroundColor: GliikColors.negroFondo,
                          checkmarkColor: GliikColors.negroFondo,
                          onSelected: (_) {
                            setStateDialog(() {
                              etiquetas.clear();
                              daltonismo = false;
                            });
                          },
                        ),
                        // Resto de etiquetas de accesibilidad
                        ...nombresEtiquetas.entries.map((entry) {
                          final activa = etiquetas.contains(entry.key);
                          return FilterChip(
                            label: Text(
                              entry.value,
                              style: TextStyle(
                                fontSize: 12,
                                color: activa
                                    ? GliikColors.negroFondo
                                    : GliikColors.blanco,
                              ),
                            ),
                            selected: activa,
                            selectedColor: GliikColors.rosaPrincipal,
                            backgroundColor: GliikColors.negroFondo,
                            checkmarkColor: GliikColors.negroFondo,
                            onSelected: (sel) {
                              setStateDialog(() {
                                if (sel) {
                                  etiquetas.add(entry.key);
                                } else {
                                  etiquetas.remove(entry.key);
                                }
                              });
                            },
                          );
                        }),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Cancelar',
                    style: TextStyle(color: GliikColors.grisTexto),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: GliikColors.rosaPrincipal,
                    foregroundColor: GliikColors.negroFondo,
                  ),
                  onPressed: () async {
                    if (aliasCtrl.text.trim().isEmpty) return;
                    await service.crearPerfil(
                      PerfilInfantil(
                        id: '',
                        alias: aliasCtrl.text.trim(),
                        edad: edad,
                        filtroDaltonismo: daltonismo,
                        etiquetasPermitidas: etiquetas.toList(),
                      ),
                    );
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text(
                    'Guardar perfil',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            );
          },
        );
      },
    ).then((_) => aliasCtrl.dispose());
  }
}

class _PerfilCard extends StatelessWidget {
  final PerfilInfantil perfil;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _PerfilCard({
    required this.perfil,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final inicial =
    perfil.alias.isNotEmpty ? perfil.alias[0].toUpperCase() : '?';

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        width: 170,
        height: 200,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: GliikColors.negroTarjeta,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: GliikColors.rosaSuave.withAlpha(90)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: GestureDetector(
                onTap: onDelete,
                child: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: GliikColors.grisTexto,
                ),
              ),
            ),
            CircleAvatar(
              radius: 34,
              backgroundColor: GliikColors.rosaPrincipal,
              child: Text(
                inicial,
                style: const TextStyle(
                  color: GliikColors.negroFondo,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              perfil.alias,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: GliikColors.blanco,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${perfil.edad} años · ${perfil.etiquetasPermitidas.length} filtros',
              style: const TextStyle(
                color: GliikColors.rosaSuave,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}