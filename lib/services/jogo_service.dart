import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'auth_service.dart';

class JogoService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static dynamic get referenciaJogos {
    final user = AuthService.usuarioAtual;
    if (user == null) return null;
    return _db.collection('usuarios').doc(user.uid).collection('jogos');
  }

  static dynamic buscarJogosStream() {
    return referenciaJogos?.snapshots();
  }

  static Future<void> salvarJogo({
    String? jogoId,
    required String nome,
    required String genero,
    required String desenvolvedora,
    required String avaliacao,
    required String plataforma,
    required String classificacao,
    required String dataLancamento,
    Uint8List? imagemBytes,
  }) async {
    final ref = referenciaJogos;
    if (ref == null) return;

    var docRef = (jogoId == null || jogoId.isEmpty) 
        ? ref.doc() 
        : ref.doc(jogoId);

    String? imageUrl;

    // Se houver imagem selecionada, convertemos para Base64 para salvar direto no Firestore (sem Storage pago!)
    if (imagemBytes != null) {
      String base64Image = base64Encode(imagemBytes);
      imageUrl = 'data:image/jpeg;base64,$base64Image';
    }

    final Map<String, dynamic> dados = {
      'nome': nome,
      'genero': genero,
      'desenvolvedora': desenvolvedora,
      'avaliacao': avaliacao,
      'plataforma': plataforma,
      'classificacao': classificacao,
      'dataLancamento': dataLancamento,
      if (imageUrl != null) 'imagemUrl': imageUrl,
      'atualizadoEm': FieldValue.serverTimestamp(),
    };

    if (jogoId == null || jogoId.isEmpty) {
      dados['criadoEm'] = FieldValue.serverTimestamp();
      await docRef.set(dados);
    } else {
      await docRef.update(dados);
    }
  }

  static Future<void> excluirJogo(String jogoId) async {
    final ref = referenciaJogos;
    if (ref == null) return;
    await ref.doc(jogoId).delete();
  }
}