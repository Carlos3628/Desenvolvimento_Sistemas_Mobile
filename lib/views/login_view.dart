// Importa os componentes visuais padrão do Flutter
import 'package:flutter/material.dart';
// Importa o serviço de autenticação do Firebase
import '../services/auth_service.dart';
// Importa a tela de listagem de jogos (destino após login bem-sucedido)
import 'lista_jogos_view.dart';
// Importa a tela de cadastro de usuário (destino ao clicar em "Cadastre-se")
import 'cadastro_usuario_view.dart';

// Tela de Login como StatefulWidget porque gerencia controladores de texto
class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  // Controladores que capturam o que o usuário digita nos campos de e-mail e senha
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();

  // Libera a memória RAM dos controladores quando a tela é destruída
  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  // Função executada ao clicar no botão "Entrar" (Integrada ao Firebase Auth)
  void _entrar() async {
    final email = _emailController.text.trim();
    final senha = _senhaController.text;

    // Verifica se algum dos dois campos está vazio
    if (email.isEmpty || senha.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preencha o e-mail e a senha.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      // Chama o Firebase Authentication para autenticar o usuário
      await AuthService.autenticar(email, senha);

      // Se der certo, substitui a tela de login pela lista de jogos na nuvem
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ListaJogosView()),
      );
    } catch (e) {
      // Se as credenciais estiverem erradas ou o usuário não existir
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('E-mail ou senha incorretos!'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  // Função executada ao clicar no link "Cadastre-se"
  void _irParaCadastroUsuario() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CadastroUsuarioView()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Camada 1: Imagem de fundo salva na pasta assets/
          Image.asset(
            'assets/fundo_login.jpg',
            fit: BoxFit.cover,
          ),
          // Camada 2: Película preta com opacidade
          Container(
            color: Colors.black.withOpacity(0.25),
          ),
          // Camada 3: Card centralizado
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                width: 320,
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.88),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: const Color(0xFFD32F2F),
                    width: 2.5,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo da serpente
                    SizedBox(
                      width: 130,
                      height: 130,
                      child: Transform.scale(
                        scale: 1.8,
                        child: Image.asset(
                          'assets/logo_serpente.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 36),

                    // Campo de texto: E-mail (necessário para o Firebase Auth)
                    SizedBox(
                      height: 44,
                      child: TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: const TextStyle(color: Colors.black87, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'E-mail...',
                          hintStyle: const TextStyle(color: Colors.black87, fontSize: 14),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Campo de texto: Senha
                    SizedBox(
                      height: 44,
                      child: TextField(
                        controller: _senhaController,
                        obscureText: true,
                        style: const TextStyle(color: Colors.black87, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Senha...',
                          hintStyle: const TextStyle(color: Colors.black87, fontSize: 14),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Botão "Entrar"
                    SizedBox(
                      width: 110,
                      height: 38,
                      child: OutlinedButton(
                        onPressed: _entrar,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white, width: 1.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          padding: EdgeInsets.zero,
                        ),
                        child: const Text(
                          'Entrar',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.normal),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Link Cadastre-se
                    GestureDetector(
                      onTap: _irParaCadastroUsuario,
                      child: const Text(
                        'Cadastre-se',
                        style: TextStyle(
                          color: Color(0xFFD4AF37),
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                          decorationColor: Color(0xFFD4AF37),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}