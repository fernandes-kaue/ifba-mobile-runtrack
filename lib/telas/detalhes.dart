import 'package:flutter/material.dart';
import 'package:page_view_dot_indicator/page_view_dot_indicator.dart';
import 'package:runtrack/componentes/cartao_comentario.dart';
import 'package:runtrack/componentes/cartao_detalhes_treino.dart';
import 'package:runtrack/componentes/controles_usuario.dart';
import 'package:runtrack/gerenciador_estado.dart';
import 'package:runtrack/servicos/api_comentarios.dart';
import 'package:runtrack/servicos/api_config.dart';
import 'package:runtrack/servicos/api_treinos.dart';
import 'package:toast/toast.dart';

class Detalhes extends StatefulWidget {
  const Detalhes({super.key});

  @override
  State<StatefulWidget> createState() {
    return _DetalhesState();
  }
}

class _DetalhesState extends State<Detalhes> {
  dynamic _treino;
  List<dynamic> _comentarios = [];
  bool _carregandoComentarios = false;
  bool _curtiu = false;

  final TextEditingController _controladorNovoComentario =
      TextEditingController();
  final ScrollController _controladorListaComentarios = ScrollController();

  late PageController _controladorSlides;
  late int _slideSelecionado;

  @override
  void initState() {
    super.initState();
    ToastContext().init(context);
    _iniciarSlides();
    _carregarTreino();
  }

  @override
  void dispose() {
    _controladorNovoComentario.dispose();
    _controladorListaComentarios.dispose();
    _controladorSlides.dispose();
    super.dispose();
  }

  void _iniciarSlides() {
    _slideSelecionado = 0;
    _controladorSlides = PageController(initialPage: _slideSelecionado);
  }

  Future<void> _carregarTreino() async {
    try {
      final treino = await ApiTreinos.buscarTreinoPorId(estadoApp.idTreino);
      if (!mounted) return;
      setState(() {
        _treino = treino;
        _curtiu = _treino["usuarioCurtiu"] == true;
      });
      _carregarComentarios();
    } catch (_) {
      // Fallback para cache em memoria se houver
      final encontrado = estadoApp.treinos.cast<dynamic>().firstWhere(
        (t) => t["_id"] == estadoApp.idTreino,
        orElse: () => null,
      );
      if (encontrado != null && mounted) {
        setState(() {
          _treino = encontrado;
          _curtiu = _treino["usuarioCurtiu"] == true;
        });
        _carregarComentarios();
      }
    }
  }

  Future<void> _carregarComentarios() async {
    if (_treino == null) return;
    setState(() {
      _carregandoComentarios = true;
    });

    try {
      final comentarios = await ApiComentarios.buscarComentarios(_treino["_id"]);
      if (!mounted) return;
      setState(() {
        _comentarios = comentarios;
        _carregandoComentarios = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _comentarios = estadoApp.comentariosDoTreino(_treino["_id"]);
        _carregandoComentarios = false;
      });
    }
  }

  Widget _exibirMensagemComentariosInexistentes() {
    return const Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.comment, size: 26, color: Colors.grey),
            SizedBox(height: 6),
            Text(
              "Não existem comentários ainda",
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _exibirComentarios() {
    return _carregandoComentarios
        ? const Center(child: CircularProgressIndicator())
        : Expanded(
            child: ListView.builder(
              controller: _controladorListaComentarios,
              scrollDirection: Axis.vertical,
              physics: const AlwaysScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: _comentarios.length,
              itemBuilder: (context, index) {
                final comentario = _comentarios[index];
                bool usuarioLogadoComentou =
                    estadoApp.usuario != null &&
                    estadoApp.usuario!.email == comentario["user"]["email"];

                return SizedBox(
                  height: 90,
                  child: Dismissible(
                    key: UniqueKey(),
                    direction: usuarioLogadoComentou
                        ? DismissDirection.endToStart
                        : DismissDirection.none,
                    background: Container(
                      alignment: Alignment.centerRight,
                      color: Colors.red[50],
                      child: const Padding(
                        padding: EdgeInsets.only(right: 16.0),
                        child: Icon(Icons.delete, color: Colors.red),
                      ),
                    ),
                    child: CartaoComentario(
                      comentario: comentario,
                      somenteLeitura: !usuarioLogadoComentou,
                    ),
                    confirmDismiss: (direction) async {
                      final confirmar = await showDialog<bool>(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            content: const Text(
                              "Deseja apagar o comentário do back-end?",
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(context).pop(false),
                                child: const Text("NÃO"),
                              ),
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(context).pop(true),
                                child: const Text("SIM"),
                              ),
                            ],
                          );
                        },
                      );
                      if (confirmar != true) return false;

                      try {
                        await ApiComentarios.excluirComentario(
                          _comentarios[index]["_id"],
                          estadoApp.usuario!.email,
                        );
                        return true;
                      } catch (e) {
                        Toast.show(
                          "Falha ao excluir no servidor: $e",
                          duration: Toast.lengthLong,
                          gravity: Toast.bottom,
                        );
                        return false;
                      }
                    },
                    onDismissed: (direction) {
                      Toast.show(
                        "Comentário excluído no servidor",
                        duration: Toast.lengthLong,
                        gravity: Toast.bottom,
                      );
                    },
                  ),
                );
              },
            ),
          );
  }

  Future<void> _adicionarComentario(String conteudo) async {
    if (conteudo.trim().isEmpty) return;

    final novoComentario = {
      "workoutId": _treino["_id"],
      "user": {
        "userId": 1,
        "email": estadoApp.usuario?.email ?? "kaue@runtrack.com",
        "name": estadoApp.usuario?.nome ?? "Kauê Fernandes",
      },
      "datetime": DateTime.now().toIso8601String(),
      "content": conteudo.trim(),
    };

    try {
      final cadastrado = await ApiComentarios.cadastrarComentario(novoComentario);
      if (!mounted) return;
      setState(() {
        _comentarios.insert(0, cadastrado);
        _controladorNovoComentario.clear();
      });
      Toast.show(
        "Comentário publicado no back-end!",
        duration: Toast.lengthLong,
        gravity: Toast.bottom,
      );
    } catch (e) {
      Toast.show(
        "Erro ao conectar ao serviço de comentários: $e",
        duration: Toast.lengthLong,
        gravity: Toast.bottom,
      );
    }
  }

  Future<void> _onCurtiuDescurtiu() async {
    final novoStatus = !_curtiu;
    setState(() {
      _curtiu = novoStatus;
      _treino["usuarioCurtiu"] = _curtiu;
      if (_curtiu) {
        _treino["likes"] = (_treino["likes"] ?? 0) + 1;
      } else {
        _treino["likes"] = (_treino["likes"] ?? 1) - 1;
      }
    });

    try {
      final novosLikes = await ApiTreinos.curtirTreino(
        _treino["_id"],
        novoStatus,
      );
      if (mounted) {
        setState(() {
          _treino["likes"] = novosLikes;
        });
      }
    } catch (_) {
      // Mantem estado otimista da UI
    }

    Toast.show(
      _curtiu ? "Obrigado pela avaliação!" : "Avaliação removida",
      duration: Toast.lengthLong,
      gravity: Toast.bottom,
    );
  }

  Widget _exibirTreino() {
    bool usuarioLogado = estadoApp.usuario != null;
    final athlete = _treino["athlete"] ?? {};
    final nomeAvatar = athlete["avatar"] ?? "avatar.png";
    final workout = _treino["workout"] ?? {};
    final nomeImagem = workout["image"] ?? "treino.jpeg";

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        titleSpacing: 0,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundImage: NetworkImage(
                "${ApiConfig.urlArquivos}/imagens/$nomeAvatar",
              ),
              onBackgroundImageError: (error, stackTrace) {},
              backgroundColor: Colors.grey.shade200,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                athlete["name"] ?? "Atleta",
                style: const TextStyle(fontSize: 16),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              onPressed: () {
                estadoApp.exibirTreinos();
              },
              icon: const Icon(Icons.arrow_back),
              tooltip: "Voltar para treinos",
            ),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 220,
                child: Stack(
                  children: [
                    PageView.builder(
                      itemCount: 3,
                      controller: _controladorSlides,
                      onPageChanged: (slide) {
                        setState(() {
                          _slideSelecionado = slide;
                        });
                      },
                      itemBuilder: (context, pagePosition) {
                        return Image.network(
                          "${ApiConfig.urlArquivos}/imagens/$nomeImagem",
                          fit: BoxFit.cover,
                          width: double.infinity,
                          errorBuilder: (context, error, stackTrace) =>
                              Image.asset(
                            "recursos/imagens/treino.jpeg",
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                        );
                      },
                    ),
                    Align(
                      alignment: Alignment.topRight,
                      child: Container(
                        margin: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: ControlesUsuario(
                          treino: _treino,
                          usuarioCurtiu: _curtiu,
                          usuarioLogado: usuarioLogado,
                          onCurtiu: _onCurtiuDescurtiu,
                          onDescurtiu: _onCurtiuDescurtiu,
                        ),
                      ),
                    ),
                    if (_slideSelecionado > 0)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8.0),
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.black38,
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: const Icon(
                                Icons.chevron_left,
                                color: Colors.white,
                                size: 28,
                              ),
                              onPressed: () {
                                _controladorSlides.previousPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    if (_slideSelecionado < 2)
                      Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.black38,
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: const Icon(
                                Icons.chevron_right,
                                color: Colors.white,
                                size: 28,
                              ),
                              onPressed: () {
                                _controladorSlides.nextPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: PageViewDotIndicator(
                  currentItem: _slideSelecionado,
                  count: 3,
                  unselectedColor: Colors.black26,
                  selectedColor: Colors.blueAccent,
                  duration: const Duration(milliseconds: 200),
                  boxShape: BoxShape.circle,
                  onItemClicked: (index) {
                    _controladorSlides.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                ),
              ),
              CartaoDetalhesTreino(treino: _treino),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Text(
                  "Comentários da Comunidade",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
              usuarioLogado
                  ? Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      child: TextField(
                        controller: _controladorNovoComentario,
                        keyboardType: TextInputType.text,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          enabledBorder: const OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Colors.black45,
                              width: 1.0,
                            ),
                          ),
                          border: const OutlineInputBorder(),
                          hintStyle: const TextStyle(fontSize: 13),
                          hintText: 'Escreva um comentário sobre o treino...',
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.send, color: Colors.blueAccent),
                            onPressed: () {
                              _adicionarComentario(
                                _controladorNovoComentario.text,
                              );
                            },
                          ),
                        ),
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          const Text(
                            "Conecte-se para comentar ou curtir. ",
                            style: TextStyle(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => estadoApp.exibirLogin(),
                            child: const Text(
                              "Fazer login",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.blueAccent,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
              _comentarios.isNotEmpty
                  ? _exibirComentarios()
                  : _exibirMensagemComentariosInexistentes(),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget detalhes = const SizedBox.expand(
      child: Center(child: CircularProgressIndicator()),
    );

    if (_treino != null) {
      detalhes = _exibirTreino();
    }

    return detalhes;
  }
}
