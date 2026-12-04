import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import 'screens/login_page.dart';
import 'screens/perfiles_page.dart';
import 'services/auth_perfiles_service.dart';
import 'services/series_service.dart';
import 'theme/gliik_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Error al inicializar Firebase: $e');
  }

  runApp(const GliikApp());

  // Sube el catálogo inicial en segundo plano sin frenar la carga de la app
  SeriesService().subirSeriesDePrueba().catchError((e) {
    debugPrint('Aviso al inicializar series de prueba: $e');
  });
}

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
          return snapshot.hasData ? const PerfilesPage() : const LoginPage();
        },
      ),
    );
  }
}