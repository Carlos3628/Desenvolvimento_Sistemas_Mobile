// Importa os componentes visuais do Flutter
import 'package:flutter/material.dart';
// Importa o Cloud Firestore para escutar a lista de jogos em tempo real (StreamBuilder)
import 'package:cloud_firestore/cloud_firestore.dart';
// Importa o serviço que centraliza o CRUD dos jogos no Firestore e Storage
import '../services/jogo_service.dart';
// Importa a tela de cadastro/edição de jogos
import 'cadastro_jogo_view.dart';

class ListaJogosView extends StatefulWidget {
  const ListaJogosView({super.key});

  @override
  State<ListaJogosView> createState() => _ListaJogosViewState();
}

class _ListaJogosViewState extends State<ListaJogosView> {
  // CREATE: Abre a tela de cadastro para adicionar um novo jogo na nuvem
  Future<void> _irParaCadastro() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CadastroJogoView()),
    );
  }

  // UPDATE: Abre a tela de cadastro passando o ID do documento e os dados atuais para edição
  Future<void> _editarJogo(String jogoId, Map<String, dynamic> dados) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CadastroJogoView(
          jogoIdParaEditar: jogoId,
          dadosParaEditar: dados,
        ),
      ),
    );
  }

  // DELETE: Exibe um diálogo de confirmação antes de remover o jogo do Firestore
  void _confirmarExclusao(String jogoId, String nomeJogo) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF22272B),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        title: const Text('Excluir Jogo', style: TextStyle(color: Colors.white)),
        content: Text(
          'Tem certeza que deseja excluir "$nomeJogo" do seu catálogo?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar', style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () async {
              await JogoService.excluirJogo(jogoId);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Excluir', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  // READ: Abre um modal com todas as informações do jogo clicado + botões Editar e Excluir
  void _abrirDetalhes(String jogoId, Map<String, dynamic> dados) {
    final nome = dados['nome'] ?? '';
    final genero = dados['genero'] ?? '';
    final desenvolvedora = dados['desenvolvedora'] ?? '';
    final plataforma = dados['plataforma'] ?? '';
    final avaliacao = dados['avaliacao'] ?? '';
    final classificacao = dados['classificacao'] ?? '';
    final dataLancamento = dados['dataLancamento'] ?? '';
    final imagemUrl = dados['imagemUrl'];

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF22272B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFFD32F2F), width: 1.5),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        nome,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close, color: Colors.white70),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Exibe a capa via URL do Storage ou ícone padrão
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: imagemUrl != null
                      ? Image.network(
                          imagemUrl,
                          width: 140,
                          height: 140,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          width: 140,
                          height: 140,
                          color: Colors.grey.shade800,
                          child: const Icon(
                            Icons.videogame_asset,
                            color: Colors.white54,
                            size: 54,
                          ),
                        ),
                ),
                const SizedBox(height: 20),
                _linhaDetalhe('Gênero', genero),
                _linhaDetalhe('Desenvolvedora', desenvolvedora),
                _linhaDetalhe('Plataforma', plataforma),
                _linhaDetalhe('Avaliação', '$avaliacao / 10'),
                _linhaDetalhe('Classificação', classificacao),
                _linhaDetalhe('Lançamento', dataLancamento),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _editarJogo(jogoId, dados);
                        },
                        icon: const Icon(Icons.edit, size: 18),
                        label: const Text('Editar'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white70),
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _confirmarExclusao(jogoId, nome);
                        },
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('Excluir'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                          side: const BorderSide(color: Colors.redAccent),
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _linhaDetalhe(String rotulo, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$rotulo:',
            style: const TextStyle(color: Colors.white60, fontSize: 14),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              valor,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _botaoAdicionar() {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 24),
      child: Center(
        child: InkWell(
          onTap: _irParaCadastro,
          borderRadius: BorderRadius.circular(40),
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF22272B),
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 36),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.1,
                colors: [
                  Color(0xFF4A0707),
                  Color(0xFF140303),
                ],
              ),
            ),
          ),
          SafeArea(
            // StreamBuilder corrigido (sem o '>>' duplicado)
            child: StreamBuilder<QuerySnapshot>(
              stream: JogoService.buscarJogosStream() as Stream<QuerySnapshot>?,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.redAccent),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Nenhum jogo cadastrado na nuvem.',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _botaoAdicionar(),
                      ],
                    ),
                  );
                }

                final docs = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 28),
                  itemCount: docs.length + 1,
                  itemBuilder: (context, index) {
                    if (index == docs.length) {
                      return _botaoAdicionar();
                    }

                    final doc = docs[index];
                    final dados = doc.data() as Map<String, dynamic>;
                    final jogoId = doc.id;

                    final nome = dados['nome'] ?? '';
                    final genero = dados['genero'] ?? '';
                    final desenvolvedora = dados['desenvolvedora'] ?? '';
                    final dataLancamento = dados['dataLancamento'] ?? '';
                    final imagemUrl = dados['imagemUrl'];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Material(
                        color: const Color(0xFF22272B),
                        child: InkWell(
                          onTap: () => _abrirDetalhes(jogoId, dados),
                          child: Container(
                            height: 92,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: imagemUrl != null
                                      ? Image.network(
                                          imagemUrl,
                                          width: 72,
                                          height: 72,
                                          fit: BoxFit.cover,
                                        )
                                      : Container(
                                          width: 72,
                                          height: 72,
                                          color: Colors.grey.shade800,
                                          child: const Icon(
                                            Icons.videogame_asset,
                                            color: Colors.white54,
                                          ),
                                        ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        nome,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 19,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Gênero: $genero - Ano: $dataLancamento - Desenvolvedora: $desenvolvedora',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}