import os
import time
from flask import Flask, jsonify, request
from flask_cors import CORS

servico = Flask("runtrack_treinos")
CORS(servico)

PORTA = int(os.environ.get("PORT", 5051))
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

def formatar_treino(row):
    return {
        "_id": row[0],
        "datetime": row[1],
        "athlete": {
            "name": row[2],
            "avatar": row[3]
        },
        "likes": row[4],
        "workout": {
            "name": row[5],
            "description": row[6],
            "type": row[7],
            "distanceKm": float(row[8]),
            "durationMin": int(row[9]),
            "pace": row[10],
            "elevationM": int(row[11]),
            "image": row[12]
        }
    }

@servico.get("/")
def info():
    return jsonify({
        "servico": "runtrack_treinos",
        "versao": "2.0",
        "status": "online",
        "endpoints": ["/treinos", "/treinos/<id>", "POST /treinos", "POST /treinos/<id>/curtir"]
    }), 200

@servico.get("/treinos")
def get_treinos():
    try:
        pagina = int(request.args.get("pagina", 1))
        tamanho = int(request.args.get("tamanho", 4))
    except (TypeError, ValueError):
        return jsonify({"erro": "pagina e tamanho devem ser números inteiros"}), 400

    if pagina < 1 or tamanho < 1 or tamanho > 100:
        return jsonify({"erro": "pagina deve ser positiva e tamanho deve estar entre 1 e 100"}), 400
    busca = request.args.get("busca", "").strip().lower()

    offset = (pagina - 1) * tamanho

    try:
        conn = get_conexao()
    except Exception:
        return jsonify({"erro": "Banco de dados indisponível"}), 503
    cursor = conn.cursor()


    if busca:
        filtro_termo = f"%{busca}%"
        sql_count = f"""
            SELECT COUNT(*) FROM treinos
            WHERE LOWER(workout_name) LIKE %s OR LOWER(athlete_name) LIKE %s
        """
        cursor.execute(sql_count, (filtro_termo, filtro_termo))
        total = cursor.fetchone()[0]

        sql_data = f"""
            SELECT id, datetime, athlete_name, athlete_avatar, likes, workout_name, workout_description, workout_type, distance_km, duration_min, pace, elevation_m, image
            FROM treinos
            WHERE LOWER(workout_name) LIKE %s OR LOWER(athlete_name) LIKE %s
            ORDER BY id DESC
            LIMIT %s OFFSET %s
        """
        cursor.execute(sql_data, (filtro_termo, filtro_termo, tamanho, offset))
    else:
        cursor.execute("SELECT COUNT(*) FROM treinos")
        total = cursor.fetchone()[0]

        sql_data = f"""
            SELECT id, datetime, athlete_name, athlete_avatar, likes, workout_name, workout_description, workout_type, distance_km, duration_min, pace, elevation_m, image
            FROM treinos
            ORDER BY id DESC
            LIMIT %s OFFSET %s
        """
        cursor.execute(sql_data, (tamanho, offset))

    rows = cursor.fetchall()
    conn.close()

    treinos = [formatar_treino(r) for r in rows]
    total_paginas = (total + tamanho - 1) // tamanho if total > 0 else 1
    tem_mais = (pagina * tamanho) < total

    return jsonify({
        "pagina": pagina,
        "tamanho": tamanho,
        "total": total,
        "total_paginas": total_paginas,
        "tem_mais": tem_mais,
        "treinos": treinos
    }), 200

@servico.get("/treinos/<int:id_treino>")
def get_treino(id_treino):
    try:
        conn = get_conexao()
    except Exception:
        return jsonify({"erro": "Banco de dados indisponível"}), 503
    cursor = conn.cursor()

    cursor.execute(f"""
        SELECT id, datetime, athlete_name, athlete_avatar, likes, workout_name, workout_description, workout_type, distance_km, duration_min, pace, elevation_m, image
        FROM treinos WHERE id = %s
    """, (id_treino,))
    row = cursor.fetchone()
    conn.close()

    if not row:
        return jsonify({"erro": "Treino não encontrado"}), 404

    return jsonify(formatar_treino(row)), 200

@servico.post("/treinos")
def criar_treino():
    dados = request.get_json(silent=True)
    if not isinstance(dados, dict):
        return jsonify({"erro": "Corpo da requisição inválido"}), 400

    workout = dados.get("workout") or {}
    athlete = dados.get("athlete") or {}
    if not isinstance(workout, dict) or not isinstance(athlete, dict):
        return jsonify({"erro": "Formato de treino inválido"}), 400

    try:
        likes = int(dados.get("likes") or 0)
        distance_km = float(workout.get("distanceKm") or 0.0)
        duration_min = int(workout.get("durationMin") or 0)
        elevation_m = int(workout.get("elevationM") or 0)
    except (TypeError, ValueError):
        return jsonify({"erro": "Campos numéricos inválidos"}), 400

    if likes < 0 or distance_km < 0 or duration_min < 0 or elevation_m < 0:
        return jsonify({"erro": "Campos numéricos não podem ser negativos"}), 400

    datetime_str = dados.get("datetime") or time.strftime("%Y-%m-%dT%H:%M:%S")
    athlete_name = athlete.get("name") or "Kauê Fernandes"
    athlete_avatar = athlete.get("avatar") or "avatar.png"
    workout_name = workout.get("name") or "Novo Treino"
    workout_description = workout.get("description") or "Treino registrado no RunTrack."
    workout_type = workout.get("type") or "Longo"
    pace = workout.get("pace") or "0:00 min/km"
    image = workout.get("image") or "treino.jpeg"

    try:
        conn = get_conexao()
    except Exception:
        return jsonify({"erro": "Banco de dados indisponível"}), 503
    cursor = conn.cursor()
    cursor.execute("""
        INSERT INTO treinos (datetime, athlete_name, athlete_avatar, likes, workout_name, workout_description, workout_type, distance_km, duration_min, pace, elevation_m, image)
        VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
        RETURNING id
    """, (datetime_str, athlete_name, athlete_avatar, likes, workout_name, workout_description, workout_type, distance_km, duration_min, pace, elevation_m, image))
    novo_id = cursor.fetchone()[0]

    conn.commit()
    conn.close()

    novo_treino = {
        "_id": novo_id,
        "datetime": datetime_str,
        "athlete": {"name": athlete_name, "avatar": athlete_avatar},
        "likes": likes,
        "workout": {
            "name": workout_name,
            "description": workout_description,
            "type": workout_type,
            "distanceKm": distance_km,
            "durationMin": duration_min,
            "pace": pace,
            "elevationM": elevation_m,
            "image": image
        }
    }

    return jsonify({
        "mensagem": "Treino cadastrado com sucesso",
        "treino": novo_treino
    }), 201

@servico.post("/treinos/<int:id_treino>/curtir")
def curtir_treino(id_treino):
    dados = request.get_json(silent=True) or {}
    if not isinstance(dados, dict):
        return jsonify({"erro": "Corpo da requisição inválido"}), 400

    curtiu = dados.get("curtiu", True)
    if not isinstance(curtiu, bool):
        return jsonify({"erro": "curtiu deve ser verdadeiro ou falso"}), 400

    delta = 1 if curtiu else -1
    try:
        conn = get_conexao()
    except Exception:
        return jsonify({"erro": "Banco de dados indisponível"}), 503
    cursor = conn.cursor()
    cursor.execute("""
        UPDATE treinos
        SET likes = GREATEST(0, likes + %s)
        WHERE id = %s
        RETURNING likes
    """, (delta, id_treino))
    row = cursor.fetchone()
    if not row:
        conn.close()
        return jsonify({"erro": "Treino não encontrado"}), 404
    novo_likes = row[0]

    conn.commit()
    conn.close()

    return jsonify({"_id": id_treino, "likes": novo_likes}), 200

if __name__ == "__main__":
    servico.run(host="0.0.0.0", port=PORTA, debug=True)

