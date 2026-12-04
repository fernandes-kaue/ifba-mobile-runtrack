import importlib.util
from pathlib import Path


def carregar(nome, caminho):
    spec = importlib.util.spec_from_file_location(nome, caminho)
    modulo = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(modulo)
    return modulo


base = Path(__file__).parent
treinos = carregar("treinos", base / "servico_treinos/src/servico.py")
comentarios = carregar("comentarios", base / "servico_comentarios/src/servico.py")


def verificar(status, mensagem):
    assert status, mensagem


client = treinos.servico.test_client()
resposta = client.get("/treinos?pagina=abc&tamanho=4")
verificar(resposta.status_code == 400, "pagina inválida deve retornar 400")
resposta = client.get("/treinos?pagina=1&tamanho=101")
verificar(resposta.status_code == 400, "tamanho acima do limite deve retornar 400")

client = comentarios.servico.test_client()
resposta = client.post("/comentarios", json={"workoutId": "abc", "content": "teste"})
verificar(resposta.status_code == 400, "workoutId inválido deve retornar 400")
resposta = client.post("/comentarios", json={"workoutId": 1, "content": ""})
verificar(resposta.status_code == 400, "comentário vazio deve retornar 400")
resposta = client.delete("/comentarios/1")
verificar(resposta.status_code == 401, "exclusão sem email deve retornar 401")

print("testes de validação passaram")
