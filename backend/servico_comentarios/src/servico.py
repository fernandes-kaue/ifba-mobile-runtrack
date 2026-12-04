import os
import time
from flask import Flask, jsonify, request
from flask_cors import CORS

servico = Flask("runtrack_comentarios")
CORS(servico)

PORTA = int(os.environ.get("PORT", 5052))
BANCO_HOST = os.environ.get("BANCO_HOST", "banco_dados")
BANCO_PORT = int(os.environ.get("BANCO_PORT", 5432))
BANCO_NOME = os.environ.get("BANCO_NOME", "runtrack_db")
BANCO_USUARIO = os.environ.get("BANCO_USUARIO", "runtrack")
BANCO_SENHA = os.environ.get("BANCO_SENHA", "runtrack123")

def get_conexao():
    import psycopg2

    return psycopg2.connect(
        host=BANCO_HOST,
        port=BANCO_PORT,
        dbname=BANCO_NOME,
        user=BANCO_USUARIO,
        password=BANCO_SENHA,
        connect_timeout=3
    )

def formatar_comentario(row):
    return {
        "_id": row[0],
        "workoutId": row[1],
        "user": {
            "userId": row[2],
            "name": row[3],
            "email": row[4]
        },
        "datetime": row[5],
        "content": row[6]
    }

@servico.get("/")
def info():
    return jsonify({
        "servico": "runtrack_comentarios",
        "versao": "2.0",
        "status": "online",
        "endpoints": ["/comentarios", "POST /comentarios", "DELETE /comentarios/<id>"]
    }), 200

@servico.get("/comentarios")
def get_comentarios():
    workout_id = request.args.get("workoutId")

    try:
        conn = get_conexao()
    except Exception:
        return jsonify({"erro": "Banco de dados indisponível"}), 503
    cursor = conn.cursor()


    if workout_id is not None:
        try:
            w_id = int(workout_id)
            cursor.execute(f"""
                SELECT id, workout_id, user_id, user_name, user_email, datetime, content
                FROM comentarios
                WHERE workout_id = %s
                ORDER BY id DESC
            """, (w_id,))
        except ValueError:
            conn.close()
            return jsonify({"erro": "workoutId inválido"}), 400
    else:
        cursor.execute("""
            SELECT id, workout_id, user_id, user_name, user_email, datetime, content
            FROM comentarios
            ORDER BY id DESC
        """)

    rows = cursor.fetchall()
    conn.close()

    comentarios = [formatar_comentario(r) for r in rows]
    return jsonify({"comentarios": comentarios}), 200

@servico.post("/comentarios")
def criar_comentario():
    dados = request.get_json(silent=True)
    if not isinstance(dados, dict):
        return jsonify({"erro": "Dados inválidos"}), 400

    try:
        workout_id = int(dados.get("workoutId") or 1)
        user = dados.get("user") or {}
        if not isinstance(user, dict):
            raise ValueError
        user_id = int(user.get("userId") or 1)
    except (TypeError, ValueError):
        return jsonify({"erro": "workoutId e userId devem ser números inteiros"}), 400

    if workout_id < 1 or user_id < 1:
        return jsonify({"erro": "workoutId e userId devem ser positivos"}), 400

    user_name = user.get("name") or "Kauê Fernandes"
    user_email = user.get("email") or "kaue@runtrack.com"
    datetime_str = dados.get("datetime") or time.strftime("%Y-%m-%dT%H:%M:%S-0300")
    content = dados.get("content", "").strip()

    if not content:
        return jsonify({"erro": "O conteúdo do comentário não pode ser vazio"}), 400

    try:
        conn = get_conexao()
    except Exception:
        return jsonify({"erro": "Banco de dados indisponível"}), 503
    cursor = conn.cursor()

    cursor.execute("""
        INSERT INTO comentarios (workout_id, user_id, user_name, user_email, datetime, content)
        VALUES (%s, %s, %s, %s, %s, %s)
        RETURNING id
    """, (workout_id, user_id, user_name, user_email, datetime_str, content))
    novo_id = cursor.fetchone()[0]

    conn.commit()
    conn.close()

    novo_comentario = {
        "_id": novo_id,
        "workoutId": workout_id,
        "user": {
            "userId": user_id,
            "name": user_name,
            "email": user_email
        },
        "datetime": datetime_str,
        "content": content
    }

    return jsonify({
        "mensagem": "Comentário cadastrado com sucesso",
        "comentario": novo_comentario
    }), 201

@servico.delete("/comentarios/<int:id_comentario>")
def excluir_comentario(id_comentario):
    email = request.headers.get("X-User-Email", "").strip().lower()
    if not email:
        return jsonify({"erro": "Email do usuário obrigatório"}), 401

    try:
        conn = get_conexao()
    except Exception:
        return jsonify({"erro": "Banco de dados indisponível"}), 503
    cursor = conn.cursor()
    cursor.execute("SELECT user_email FROM comentarios WHERE id = %s", (id_comentario,))
    comentario = cursor.fetchone()
    if not comentario:
        conn.close()
        return jsonify({"erro": "Comentário não encontrado"}), 404
    if comentario[0].strip().lower() != email:
        conn.close()
        return jsonify({"erro": "Você não pode excluir este comentário"}), 403

    cursor.execute("DELETE FROM comentarios WHERE id = %s", (id_comentario,))
    conn.commit()
    conn.close()

    return jsonify({
        "mensagem": "Comentário excluído com sucesso",
        "_id": id_comentario
    }), 200

if __name__ == "__main__":
    servico.run(host="0.0.0.0", port=PORTA, debug=True)

