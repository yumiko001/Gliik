import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../services/auth_perfiles_service.dart';
import '../theme/gliik_colors.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _authService = AuthPerfilesService();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  bool _esRegistro = false;
  bool _cargando = false;
  String? _error;

  Future<void> _enviarFormulario() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      if (_esRegistro) {
        await _authService.registrar(_emailCtrl.text, _passCtrl.text);
      } else {
        await _authService.iniciarSesion(_emailCtrl.text, _passCtrl.text);
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _error = _traducirError(e.code));
    } catch (_) {
      setState(() => _error = 'Ha ocurrido un error inesperado.');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  String _traducirError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'El formato del correo no es válido.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos.';
      case 'email-already-in-use':
        return 'Ese correo ya tiene una cuenta en Gliik.';
      case 'weak-password':
        return 'La contraseña debe tener al menos 6 caracteres.';
      default:
        return 'Error de autenticación ($code).';
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: GliikColors.negroTarjeta,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: GliikColors.rosaSuave.withAlpha(80),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo Gliik
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: GliikColors.rosaPrincipal,
                      shape: BoxShape.circle,
                      border: Border.all(color: GliikColors.blanco, width: 3),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'G',
                      style: TextStyle(
                        color: GliikColors.blanco,
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _esRegistro ? 'Crear cuenta familiar' : 'Bienvenido a Gliik',
                    style: const TextStyle(
                      color: GliikColors.blanco,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Espacio seguro de animación clásica',
                    style: TextStyle(color: GliikColors.grisTexto),
                  ),
                  const SizedBox(height: 28),

                  // Campo Correo
                  TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(color: GliikColors.blanco),
                    decoration: _inputDecoration(
                      'Correo electrónico (adulto)',
                      Icons.email_outlined,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Campo Contraseña
                  TextField(
                    controller: _passCtrl,
                    obscureText: true,
                    style: const TextStyle(color: GliikColors.blanco),
                    decoration: _inputDecoration(
                      'Contraseña',
                      Icons.lock_outline,
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        _error!,
                        style: const TextStyle(
                          color: GliikColors.rosaSuave,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                  // Botón principal
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _cargando ? null : _enviarFormulario,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: GliikColors.rosaPrincipal,
                        foregroundColor: GliikColors.negroFondo,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: _cargando
                          ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: GliikColors.negroFondo,
                        ),
                      )
                          : Text(
                        _esRegistro ? 'Registrarme' : 'Iniciar sesión',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Cambiar entre Login y Registro
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _esRegistro = !_esRegistro;
                        _error = null;
                      });
                    },
                    child: Text(
                      _esRegistro
                          ? '¿Ya tienes cuenta? Inicia sesión'
                          : '¿Primera vez? Crea una cuenta familiar',
                      style: const TextStyle(color: GliikColors.rosaSuave),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: GliikColors.grisTexto),
      prefixIcon: Icon(icon, color: GliikColors.rosaPrincipal),
      filled: true,
      fillColor: GliikColors.negroFondo,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: GliikColors.rosaSuave.withAlpha(80)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: GliikColors.rosaPrincipal,
          width: 2,
        ),
      ),
    );
  }
}