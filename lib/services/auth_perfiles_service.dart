import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/perfil_infantil.dart';

class AuthPerfilesService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get usuarioActual => _auth.currentUser;

  Stream<User?> get cambiosDeSesion => _auth.authStateChanges();

  // Registro de cuenta adulta (RF-01)
  Future<void> registrar(String email, String password) async {
    final credencial = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );

    // Crea el documento base del adulto en Firestore
    await _db.collection('usuarios').doc(credencial.user!.uid).set({
      'email': email.trim(),
      'fecha_alta': FieldValue.serverTimestamp(),
    });
  }

  // Inicio de sesión (RF-01)
  Future<void> iniciarSesion(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  Future<void> cerrarSesion() async {
    await _auth.signOut();
  }

  // Referencia a la subcolección de perfiles del adulto conectado
  CollectionReference _perfilesRef(String uid) {
    return _db.collection('usuarios').doc(uid).collection('perfiles');
  }

  // Leer perfiles en tiempo real (RF-02)
  Stream<List<PerfilInfantil>> obtenerPerfiles() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    return _perfilesRef(user.uid).snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => PerfilInfantil.fromFirestore(doc))
          .toList();
    });
  }

  // Crear perfil infantil con sus preferencias (RF-02 y RF-04)
  Future<void> crearPerfil(PerfilInfantil perfil) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _perfilesRef(user.uid).add(perfil.toMap());
  }

  // Eliminar perfil infantil
  Future<void> eliminarPerfil(String perfilId) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _perfilesRef(user.uid).doc(perfilId).delete();
  }
}