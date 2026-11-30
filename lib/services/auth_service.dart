import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static User? get usuarioAtual => _auth.currentUser;

  static Future<void> cadastrar({
    required String login,
    required String email,
    required String telefone,
    required String senha,
  }) async {
    try {
      print("Iniciando criação no Firebase Auth...");
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: senha,
      );
      print("Usuário criado no Auth com ID: ${cred.user!.uid}");

      print("Salvando dados adicionais no Firestore...");
      await _db.collection('usuarios').doc(cred.user!.uid).set({
        'login': login.trim(),
        'email': email.trim(),
        'telefone': telefone.trim(),
        'criadoEm': FieldValue.serverTimestamp(),
      });
      print("Dados salvos no Firestore com sucesso!");
    } catch (e) {
      print("ERRO CRÍTICO NO AuthService.cadastrar: $e");
      rethrow;
    }
  }

  static Future<void> autenticar(String email, String senha) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: senha,
      );
    } catch (e) {
      print("ERRO CRÍTICO NO AuthService.autenticar: $e");
      rethrow;
    }
  }

  static Future<void> sair() async {
    await _auth.signOut();
  }
}