import os
import sqlite3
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
    try:
        import psycopg2
        import psycopg2.extras
        conn = psycopg2.connect(
            host=BANCO_HOST,
            port=BANCO_PORT,
            dbname=BANCO_NOME,
            user=BANCO_USUARIO,
            password=BANCO_SENHA,
            connect_timeout=3
        )
        return conn, "postgres"
    except Exception as e:
        db_path = os.path.join(os.path.dirname(__file__), "comentarios_local.sqlite")
        conn = sqlite3.connect(db_path)
        conn.row_factory = sqlite3.Row
        _criar_tabelas_sqlite(conn)
        return conn, "sqlite"

def _criar_tabelas_sqlite(conn):
    cursor = conn.cursor()
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS comentarios (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            workout_id INTEGER NOT NULL,
            user_id INTEGER NOT NULL DEFAULT 1,
            user_name TEXT NOT NULL,
            user_email TEXT NOT NULL,
            datetime TEXT NOT NULL,
            content TEXT NOT NULL
        )
    """)
    conn.commit()

    cursor.execute("SELECT COUNT(*) FROM comentarios")
    if cursor.fetchone()[0] == 0:
        comentarios_iniciais = [
            (1, 1, 2, 'Carlos Silva', 'carlos@gmail.com', '2026-09-27T10:45:00-0300', 'Pace excelente para a distância! Parabéns pela disciplina e constância!'),
            (2, 1, 3, 'Mariana Souza', 'mariana@gmail.com', '2026-09-27T11:20:00-0300', 'A orla sempre rende um longão sensacional com a brisa do mar.'),
            (3, 2, 1, 'Kauê Fernandes', 'kaue@runtrack.com', '2026-09-26T18:30:00-0300', 'Tiros de 400m são exigentes, mas constroem muito condicionamento aeróbico.'),
            (4, 4, 4, 'Aline Costa', 'aline@gmail.com', '2026-09-24T20:10:00-0300', 'Sub 50 nos 10 km! Ritmo forte demais!')
        ]
        cursor.executemany("""
            INSERT INTO comentarios (id, workout_id, user_id, user_name, user_email, datetime, content)
            VALUES (?, ?, ?, ?, ?, ?, ?)
        """, comentarios_iniciais)
        conn.commit()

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

    conn, tipo_db = get_conexao()
    cursor = conn.cursor()
    placeholder = "%s" if tipo_db == "postgres" else "?"

    if workout_id is not None:
        try:
            w_id = int(workout_id)
            cursor.execute(f"""
                SELECT id, workout_id, user_id, user_name, user_email, datetime, content
                FROM comentarios
                WHERE workout_id = {placeholder}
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
    dados = request.get_json(force=True)
    if not dados:
        return jsonify({"erro": "Dados inválidos"}), 400

    workout_id = int(dados.get("workoutId") or 1)
    user = dados.get("user", {})
    user_id = int(user.get("userId") or 1)
    user_name = user.get("name") or "Kauê Fernandes"
    user_email = user.get("email") or "kaue@runtrack.com"
    datetime_str = dados.get("datetime") or time.strftime("%Y-%m-%dT%H:%M:%S-0300")
    content = dados.get("content", "").strip()

    if not content:
        return jsonify({"erro": "O conteúdo do comentário não pode ser vazio"}), 400

    conn, tipo_db = get_conexao()
    cursor = conn.cursor()

    if tipo_db == "postgres":
        cursor.execute("""
            INSERT INTO comentarios (workout_id, user_id, user_name, user_email, datetime, content)
            VALUES (%s, %s, %s, %s, %s, %s)
            RETURNING id
        """, (workout_id, user_id, user_name, user_email, datetime_str, content))
        novo_id = cursor.fetchone()[0]
    else:
        cursor.execute("""
            INSERT INTO comentarios (workout_id, user_id, user_name, user_email, datetime, content)
            VALUES (?, ?, ?, ?, ?, ?)
        """, (workout_id, user_id, user_name, user_email, datetime_str, content))
        novo_id = cursor.lastrowid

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
    conn, tipo_db = get_conexao()
    cursor = conn.cursor()
    placeholder = "%s" if tipo_db == "postgres" else "?"

    cursor.execute(f"DELETE FROM comentarios WHERE id = {placeholder}", (id_comentario,))
    conn.commit()
    conn.close()

    return jsonify({
        "mensagem": "Comentário excluído com sucesso",
        "_id": id_comentario
    }), 200

if __name__ == "__main__":
    servico.run(host="0.0.0.0", port=PORTA, debug=True)

