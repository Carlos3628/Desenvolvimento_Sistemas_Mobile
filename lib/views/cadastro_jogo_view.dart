import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/jogo_service.dart';

class CadastroJogoView extends StatefulWidget {
  final String? jogoIdParaEditar;
  final Map<String, dynamic>? dadosParaEditar;

  const CadastroJogoView({
    super.key,
    this.jogoIdParaEditar,
    this.dadosParaEditar,
  });

  @override
  State<CadastroJogoView> createState() => _CadastroJogoViewState();
}

class _CadastroJogoViewState extends State<CadastroJogoView> {
  final _formKey = GlobalKey<FormState>();

  // Controladores e variáveis de estado correspondentes
  final _nomeController = TextEditingController();
  final _desenvolvedoraController = TextEditingController();
  final _anoController = TextEditingController();

  String _generoSelecionado = 'Ação';
  String _avaliacaoSelecionada = '10';
  String _plataformaSelecionada = 'PS5';
  String _classificacaoSelecionada = '+18';

  Uint8List? _imagemBytes;
  bool _carregando = false;

  final List<String> _generos = ['Ação', 'Aventura', 'RPG', 'Terror', 'Esporte', 'Estratégia'];
  final List<String> _avaliacoes = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10'];
  final List<String> _plataformas = ['PS5', 'PC', 'Xbox Series X', 'Nintendo Switch', 'PS4'];
  final List<String> _classificacoes = ['Livre', '+10', '+12', '+14', '+16', '+18'];

  @override
  void initState() {
    super.initState();
    if (widget.dadosParaEditar != null) {
      final dados = widget.dadosParaEditar!;
      _nomeController.text = dados['nome'] ?? '';
      _desenvolvedoraController.text = dados['desenvolvedora'] ?? '';
      _anoController.text = dados['dataLancamento'] ?? '';
      
      if (_generos.contains(dados['genero'])) {
        _generoSelecionado = dados['genero'];
      }
      if (_avaliacoes.contains(dados['avaliacao'].toString())) {
        _avaliacaoSelecionada = dados['avaliacao'].toString();
      }
      if (_plataformas.contains(dados['plataforma'])) {
        _plataformaSelecionada = dados['plataforma'];
      }
      if (_classificacoes.contains(dados['classificacao'])) {
        _classificacaoSelecionada = dados['classificacao'];
      }
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _desenvolvedoraController.dispose();
    _anoController.dispose();
    super.dispose();
  }

  Future<void> _escolherImagem() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _imagemBytes = bytes;
      });
    }
  }

  Future<void> _salvar() async {
    if (_formKey.currentState!.validate()) {
      if (_carregando) return;
      setState(() => _carregando = true);

      try {
        await JogoService.salvarJogo(
          jogoId: widget.jogoIdParaEditar,
          nome: _nomeController.text.trim(),
          genero: _generoSelecionado,
          desenvolvedora: _desenvolvedoraController.text.trim(),
          avaliacao: _avaliacaoSelecionada,
          plataforma: _plataformaSelecionada,
          classificacao: _classificacaoSelecionada,
          dataLancamento: _anoController.text.trim(),
          imagemBytes: _imagemBytes,
        );

        if (!mounted) return;
        Navigator.pop(context);
      } catch (e) {
        if (!mounted) return;
        setState(() => _carregando = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao salvar: ${e.toString()}'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  InputDecoration _estiloInput(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white70, fontSize: 14),
      filled: true,
      fillColor: const Color(0xFF22272B),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF140303),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Cadastro de Jogos', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nomeController,
                    style: const TextStyle(color: Colors.white),
                    decoration: _estiloInput('Nome do Jogo...'),
                    validator: (val) => val == null || val.isEmpty ? 'Informe o nome' : null,
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: _generoSelecionado,
                    dropdownColor: const Color(0xFF22272B),
                    style: const TextStyle(color: Colors.white),
                    decoration: _estiloInput('Gênero'),
                    items: _generos.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                    onChanged: (val) => setState(() => _generoSelecionado = val!),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _desenvolvedoraController,
                    style: const TextStyle(color: Colors.white),
                    decoration: _estiloInput('Desenvolvedora...'),
                    validator: (val) => val == null || val.isEmpty ? 'Informe a desenvolvedora' : null,
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: _avaliacaoSelecionada,
                    dropdownColor: const Color(0xFF22272B),
                    style: const TextStyle(color: Colors.white),
                    decoration: _estiloInput('Avaliação'),
                    items: _avaliacoes.map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(),
                    onChanged: (val) => setState(() => _avaliacaoSelecionada = val!),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: _plataformaSelecionada,
                    dropdownColor: const Color(0xFF22272B),
                    style: const TextStyle(color: Colors.white),
                    decoration: _estiloInput('Plataforma'),
                    items: _plataformas.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                    onChanged: (val) => setState(() => _plataformaSelecionada = val!),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: _classificacaoSelecionada,
                    dropdownColor: const Color(0xFF22272B),
                    style: const TextStyle(color: Colors.white),
                    decoration: _estiloInput('Classificação Indicativa'),
                    items: _classificacoes.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (val) => setState(() => _classificacaoSelecionada = val!),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _anoController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    decoration: _estiloInput('Ano de Lançamento...'),
                    validator: (val) => val == null || val.isEmpty ? 'Informe o ano' : null,
                  ),
                  const SizedBox(height: 20),
                  InkWell(
                    onTap: _escolherImagem,
                    child: Container(
                      height: 120,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFF22272B),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: _imagemBytes != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.memory(
                                _imagemBytes!,
                                fit: BoxFit.cover,
                              ),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.image, color: Colors.white70),
                                SizedBox(width: 12),
                                Text(
                                  'Selecionar Imagem / Capa',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      OutlinedButton(
                        onPressed: _carregando ? null : () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.white70)),
                        child: const Text('Cancelar', style: TextStyle(color: Colors.white70)),
                      ),
                      SizedBox(
                        width: 120,
                        height: 40,
                        child: OutlinedButton(
                          onPressed: _carregando ? null : _salvar,
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.black,
                            side: const BorderSide(color: Colors.white),
                          ),
                          child: _carregando
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : const Text('Salvar', style: TextStyle(color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}