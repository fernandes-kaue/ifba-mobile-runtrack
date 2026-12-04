import 'package:flutter/material.dart';
import 'package:runtrack/componentes/cartao_treino.dart';
import 'package:runtrack/gerenciador_estado.dart';
import 'package:runtrack/servicos/api_treinos.dart';
import 'package:toast/toast.dart';

class Treinos extends StatefulWidget {
  const Treinos({super.key});

  @override
  State<StatefulWidget> createState() => _TreinosState();
}

class _TreinosState extends State<Treinos> {
  List<dynamic> _treinos = [];
  bool _carregandoInicial = true;
  bool _carregandoMais = false;
  bool _temMais = true;
  int _paginaAtual = 1;
  final int _tamanhoPagina = 4;
  String _filtro = "";

  final ScrollController _controladorListaTreinos = ScrollController();
  final TextEditingController _controladorFiltro = TextEditingController();

  _TreinosState() {
    _controladorListaTreinos.addListener(() {
      if (_controladorListaTreinos.position.pixels >=
          _controladorListaTreinos.position.maxScrollExtent - 120) {
        if (!_carregandoMais && !_carregandoInicial && _temMais) {
          _carregarMaisTreinos();
        }
      }
    });
  }

  @override
  void initState() {
    super.initState();
    ToastContext().init(context);
    _carregarTreinosInicial();
  }

  @override
  void dispose() {
    _controladorListaTreinos.dispose();
    _controladorFiltro.dispose();
    super.dispose();
  }

  Future<void> _carregarTreinosInicial() async {
    if (_controladorListaTreinos.hasClients) {
      _controladorListaTreinos.jumpTo(0);
    }
    setState(() {
      _carregandoInicial = true;
      _paginaAtual = 1;
      _temMais = true;
    });

    try {
      final resposta = await ApiTreinos.buscarTreinosPaginados(
        pagina: 1,
        tamanho: _tamanhoPagina,
        busca: _filtro,
      );

      final List<dynamic> novosTreinos = resposta['treinos'] ?? [];
      final bool temMais = resposta['tem_mais'] ?? false;

      if (!mounted) return;
      setState(() {
        _treinos = novosTreinos;
        _temMais = temMais;
        _carregandoInicial = false;
      });

      // Sincroniza estadoApp para telas filhas acessarem se necessario
      estadoApp.inicializarTreinos(_treinos);
      _garantirRolagem();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _carregandoInicial = false;
      });
      Toast.show(
        "Erro ao conectar ao serviço de treinos: $e",
        duration: Toast.lengthLong,
        gravity: Toast.bottom,
      );
    }
  }

  // Uma pagina = uma tela cheia. Se nao houver rolagem, busca mais uma
  // pagina para o usuario conseguir rolar e acionar o lazy-loading.
  void _garantirRolagem() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controladorListaTreinos.hasClients) return;
      if (_temMais &&
          !_carregandoMais &&
          _controladorListaTreinos.position.maxScrollExtent <= 0) {
        _carregarMaisTreinos();
      }
    });
  }

  Future<void> _carregarMaisTreinos() async {
    if (_carregandoMais || !_temMais) return;

    setState(() {
      _carregandoMais = true;
    });

    try {
      final proximaPagina = _paginaAtual + 1;
      final resposta = await ApiTreinos.buscarTreinosPaginados(
        pagina: proximaPagina,
        tamanho: _tamanhoPagina,
        busca: _filtro,
      );

      final List<dynamic> novosTreinos = resposta['treinos'] ?? [];
      final bool temMais =
          (resposta['tem_mais'] ?? false) && novosTreinos.isNotEmpty;

      if (!mounted) return;
      setState(() {
        _paginaAtual = proximaPagina;
        _treinos.addAll(novosTreinos);
        _temMais = temMais;
        _carregandoMais = false;
      });
      _garantirRolagem();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _carregandoMais = false;
      });
      Toast.show(
        "Falha ao carregar mais dados do back-end",
        duration: Toast.lengthShort,
        gravity: Toast.bottom,
      );
    }
  }

  Future<void> _atualizarTreinos() async {
    _controladorFiltro.text = "";
    _filtro = "";
    await _carregarTreinosInicial();
  }

  void _aplicarFiltro(String filtro) {
    _filtro = filtro;
    _carregarTreinosInicial();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        actions: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(
                top: 8,
                bottom: 8,
                left: 10,
                right: 10,
              ),
              child: TextField(
                controller: _controladorFiltro,
                onSubmitted: (filtro) {
                  _aplicarFiltro(filtro);
                },
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                  border: const OutlineInputBorder(),
                  hintText: "Buscar treinos no back-end...",
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: () {
                      _aplicarFiltro(_controladorFiltro.text);
                    },
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: estadoApp.usuario != null
                ? IconButton(
                    onPressed: () {
                      estadoApp.exibirLogin();
                    },
                    icon: const Icon(
                      Icons.account_circle,
                      color: Colors.blueAccent,
                      size: 28,
                    ),
                    tooltip: "Perfil do Atleta (${estadoApp.usuario!.nome})",
                  )
                : IconButton(
                    onPressed: () {
                      estadoApp.exibirLogin();
                    },
                    icon: const Icon(Icons.login),
                    tooltip: "Entrar como Atleta",
                  ),
          ),
        ],
      ),
      floatingActionButton: estadoApp.usuario != null
          ? FloatingActionButton.extended(
              onPressed: () {
                estadoApp.exibirNovoTreino();
              },
              icon: const Icon(Icons.add),
              label: const Text("Novo Treino"),
            )
          : null,
      body: _carregandoInicial
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text(
                    "Carregando treinos do container Docker...",
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // Cada pagina ocupa exatamente a tela: 4 cards (2x2).
                    final double larguraCard = (constraints.maxWidth - 24) / 2;
                    final double alturaCard = (constraints.maxHeight - 24) / 2;
                    final double proporcaoCard =
                        larguraCard / (alturaCard > 0 ? alturaCard : 1);

                    if (_treinos.isEmpty) {
                      return RefreshIndicator(
                        color: Colors.blueAccent,
                        onRefresh: () => _atualizarTreinos(),
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: const [
                            SizedBox(height: 120),
                            Center(
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.directions_run,
                                    size: 48,
                                    color: Colors.grey,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    "Nenhum treino encontrado no back-end.",
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return RefreshIndicator(
                      color: Colors.blueAccent,
                      onRefresh: () => _atualizarTreinos(),
                      child: CustomScrollView(
                        controller: _controladorListaTreinos,
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, paginaVisual) {
                                final inicio = paginaVisual * _tamanhoPagina;
                                final fim = (inicio + _tamanhoPagina).clamp(
                                  0,
                                  _treinos.length,
                                );
                                final itens = _treinos.sublist(inicio, fim);

                                return SizedBox(
                                  height: constraints.maxHeight,
                                  child: GridView.builder(
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    padding: const EdgeInsets.all(8),
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 2,
                                          crossAxisSpacing: 8,
                                          mainAxisSpacing: 8,
                                          childAspectRatio: proporcaoCard,
                                        ),
                                    itemCount: itens.length,
                                    itemBuilder: (context, index) {
                                      return CartaoTreino(treino: itens[index]);
                                    },
                                  ),
                                );
                              },
                              childCount:
                                  (_treinos.length + _tamanhoPagina - 1) ~/
                                  _tamanhoPagina,
                            ),
                          ),
                          if (_carregandoMais)
                            const SliverToBoxAdapter(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 20),
                                child: Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        "Lazy-loading: carregando mais dados do back-end...",
                                        style: TextStyle(
                                          color: Colors.blueAccent,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          if (!_temMais && _treinos.isNotEmpty)
                            const SliverToBoxAdapter(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Center(
                                  child: Text(
                                    "✓ Todos os dados do back-end foram carregados.",
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
    );
  }
}
