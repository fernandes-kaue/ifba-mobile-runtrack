import os
import sqlite3
import time
from flask import Flask, Response, jsonify, request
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
        db_path = os.path.join(os.path.dirname(__file__), "treinos_local.sqlite")
        conn = sqlite3.connect(db_path)
        conn.row_factory = sqlite3.Row
        _criar_tabelas_sqlite(conn)
        return conn, "sqlite"

def _criar_tabelas_sqlite(conn):
    cursor = conn.cursor()
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS treinos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            datetime TEXT NOT NULL,
            athlete_name TEXT NOT NULL,
            athlete_avatar TEXT NOT NULL DEFAULT 'avatar.png',
            likes INTEGER NOT NULL DEFAULT 0,
            workout_name TEXT NOT NULL,
            workout_description TEXT NOT NULL,
            workout_type TEXT NOT NULL,
            distance_km REAL NOT NULL,
            duration_min INTEGER NOT NULL,
            pace TEXT NOT NULL,
            elevation_m INTEGER NOT NULL DEFAULT 0,
            image TEXT NOT NULL DEFAULT 'treino.jpeg'
        )
    """)
    conn.commit()

    cursor.execute("SELECT COUNT(*) FROM treinos")
    if cursor.fetchone()[0] == 0:
        treinos_iniciais = [
            (1, '2026-09-27T08:00:00', 'Kauê Fernandes', 'avatar.png', 14, 'Longão de Domingo na Orla', 'Treino com sensação ótima, temperatura amena e hidratação a cada 4 km. Foco em manter o ritmo constante.', 'Longo', 16.2, 92, '5:40 min/km', 85, 'treino.jpeg'),
            (2, '2026-09-26T17:30:00', 'Carlos Silva', 'avatar.png', 9, 'Tiros na Pista de Atletismo', 'Aquecimento 2 km + 8x 400m em ritmo forte com 1 min de intervalo + desaquecimento 2 km.', 'Intervalado', 8.0, 39, '4:52 min/km', 12, 'treino.jpeg'),
            (3, '2026-09-25T06:45:00', 'Mariana Souza', 'avatar.png', 6, 'Rodagem Regenerativa Leve', 'Corrida leve para soltar as pernas após o treino de força de ontem. Frequência cardíaca na zona 2.', 'Regenerativo', 5.5, 35, '6:21 min/km', 30, 'treino.jpeg'),
            (4, '2026-09-24T18:15:00', 'Kauê Fernandes', 'avatar.png', 19, 'Tempo Run - Ritmo de Prova', '10 km cravados simulando prova de rua. Últimos 2 km no limite mas mantendo boa biomecânica.', 'Tempo Run', 10.0, 48, '4:48 min/km', 64, 'treino.jpeg'),
            (5, '2026-09-23T07:10:00', 'Aline Costa', 'avatar.png', 11, 'Subidas e Fortalecimento no Parque', 'Percurso misto com asfalto e terra batida, altimetria acumulada bem puxada. Foco na força de passadas.', 'Longo', 12.0, 74, '6:10 min/km', 190, 'treino.jpeg'),
            (6, '2026-09-22T06:30:00', 'Pedro Henrique', 'avatar.png', 7, 'Fartlek Piramidal Matinal', 'Variações progressivas de 1 min forte por 1 min leve, 2x2, 3x3 e retornando. Sensação muito boa.', 'Fartlek', 9.0, 47, '5:13 min/km', 45, 'treino.jpeg'),
            (7, '2026-09-21T18:00:00', 'Kauê Fernandes', 'avatar.png', 15, 'Treino de Ritmo Contínuo', 'Manutenção do pace em 5:08 min/km com vento contra na volta. Trabalho mental e foco.', 'Tempo Run', 14.0, 72, '5:08 min/km', 95, 'treino.jpeg'),
            (8, '2026-09-20T07:00:00', 'Carlos Silva', 'avatar.png', 8, 'Intervalado de 1000m', 'Aquecimento + 5 séries de 1000m para 4:30 com 90s de trote nos intervalos. Alto gasto energético.', 'Intervalado', 7.0, 33, '4:42 min/km', 18, 'treino.jpeg'),
            (9, '2026-09-19T16:45:00', 'Mariana Souza', 'avatar.png', 12, 'Rodagem com Amigos no Bosque', 'Trote descontraído em grupo para finalizar a semana. Clima agradável e boa conversa.', 'Regenerativo', 6.8, 41, '6:01 min/km', 52, 'treino.jpeg'),
            (10, '2026-09-18T06:15:00', 'Aline Costa', 'avatar.png', 10, 'Treino Progressivo de Sábado', 'Início em 5:40 min/km finalizando o último quilômetro em 4:40 min/km. Excelente resposta cardíaca.', 'Longo', 11.5, 59, '5:07 min/km', 70, 'treino.jpeg'),
            (11, '2026-09-17T17:50:00', 'Pedro Henrique', 'avatar.png', 5, 'Sprint Final na Lagoa', 'Volta rápida na lagoa para testar nova sapatilha de corrida. Ritmo forte do início ao fim.', 'Tempo Run', 5.0, 23, '4:36 min/km', 15, 'treino.jpeg'),
            (12, '2026-09-16T05:50:00', 'Kauê Fernandes', 'avatar.png', 24, 'Longo Preparatório Meia Maratona', 'Simulação oficial de percurso de 21 km com gel a cada 7 km. Preparação física atingindo o ápice.', 'Longo', 21.1, 118, '5:35 min/km', 140, 'treino.jpeg')
        ]
        cursor.executemany("""
            INSERT INTO treinos (id, datetime, athlete_name, athlete_avatar, likes, workout_name, workout_description, workout_type, distance_km, duration_min, pace, elevation_m, image)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        """, treinos_iniciais)
        conn.commit()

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
    pagina = max(1, int(request.args.get("pagina", 1)))
    tamanho = max(1, int(request.args.get("tamanho", 4)))
    busca = request.args.get("busca", "").strip().lower()

    offset = (pagina - 1) * tamanho

    conn, tipo_db = get_conexao()
    cursor = conn.cursor()

    placeholder = "%s" if tipo_db == "postgres" else "?"

    if busca:
        filtro_termo = f"%{busca}%"
        sql_count = f"""
            SELECT COUNT(*) FROM treinos
            WHERE LOWER(workout_name) LIKE {placeholder} OR LOWER(athlete_name) LIKE {placeholder}
        """
        cursor.execute(sql_count, (filtro_termo, filtro_termo))
        total = cursor.fetchone()[0]

        sql_data = f"""
            SELECT id, datetime, athlete_name, athlete_avatar, likes, workout_name, workout_description, workout_type, distance_km, duration_min, pace, elevation_m, image
            FROM treinos
            WHERE LOWER(workout_name) LIKE {placeholder} OR LOWER(athlete_name) LIKE {placeholder}
            ORDER BY id DESC
            LIMIT {placeholder} OFFSET {placeholder}
        """
        cursor.execute(sql_data, (filtro_termo, filtro_termo, tamanho, offset))
    else:
        cursor.execute("SELECT COUNT(*) FROM treinos")
        total = cursor.fetchone()[0]

        sql_data = f"""
            SELECT id, datetime, athlete_name, athlete_avatar, likes, workout_name, workout_description, workout_type, distance_km, duration_min, pace, elevation_m, image
            FROM treinos
            ORDER BY id DESC
            LIMIT {placeholder} OFFSET {placeholder}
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
    conn, tipo_db = get_conexao()
    cursor = conn.cursor()
    placeholder = "%s" if tipo_db == "postgres" else "?"

    cursor.execute(f"""
        SELECT id, datetime, athlete_name, athlete_avatar, likes, workout_name, workout_description, workout_type, distance_km, duration_min, pace, elevation_m, image
        FROM treinos WHERE id = {placeholder}
    """, (id_treino,))
    row = cursor.fetchone()
    conn.close()

    if not row:
        return jsonify({"erro": "Treino não encontrado"}), 404

    return jsonify(formatar_treino(row)), 200

@servico.post("/treinos")
def criar_treino():
    dados = request.get_json(force=True)
    if not dados:
        return jsonify({"erro": "Corpo da requisição inválido"}), 400

    workout = dados.get("workout", {})
    athlete = dados.get("athlete", {})

    datetime_str = dados.get("datetime") or time.strftime("%Y-%m-%dT%H:%M:%S")
    athlete_name = athlete.get("name") or "Kauê Fernandes"
    athlete_avatar = athlete.get("avatar") or "avatar.png"
    likes = int(dados.get("likes") or 0)
    workout_name = workout.get("name") or "Novo Treino"
    workout_description = workout.get("description") or "Treino registrado no RunTrack."
    workout_type = workout.get("type") or "Longo"
    distance_km = float(workout.get("distanceKm") or 0.0)
    duration_min = int(workout.get("durationMin") or 0)
    pace = workout.get("pace") or "0:00 min/km"
    elevation_m = int(workout.get("elevationM") or 0)
    image = workout.get("image") or "treino.jpeg"

    conn, tipo_db = get_conexao()
    cursor = conn.cursor()

    if tipo_db == "postgres":
        cursor.execute("""
            INSERT INTO treinos (datetime, athlete_name, athlete_avatar, likes, workout_name, workout_description, workout_type, distance_km, duration_min, pace, elevation_m, image)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            RETURNING id
        """, (datetime_str, athlete_name, athlete_avatar, likes, workout_name, workout_description, workout_type, distance_km, duration_min, pace, elevation_m, image))
        novo_id = cursor.fetchone()[0]
    else:
        cursor.execute("""
            INSERT INTO treinos (datetime, athlete_name, athlete_avatar, likes, workout_name, workout_description, workout_type, distance_km, duration_min, pace, elevation_m, image)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        """, (datetime_str, athlete_name, athlete_avatar, likes, workout_name, workout_description, workout_type, distance_km, duration_min, pace, elevation_m, image))
        novo_id = cursor.lastrowid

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
    delta = 1 if dados.get("curtiu", True) else -1

    conn, tipo_db = get_conexao()
    cursor = conn.cursor()
    placeholder = "%s" if tipo_db == "postgres" else "?"

    if tipo_db == "postgres":
        cursor.execute(f"""
            UPDATE treinos
            SET likes = GREATEST(0, likes + ({placeholder}))
            WHERE id = {placeholder}
            RETURNING likes
        """, (delta, id_treino))
        row = cursor.fetchone()
        novo_likes = row[0] if row else 0
    else:
        cursor.execute(f"SELECT likes FROM treinos WHERE id = {placeholder}", (id_treino,))
        row = cursor.fetchone()
        if row:
            novo_likes = max(0, row[0] + delta)
            cursor.execute(f"UPDATE treinos SET likes = {placeholder} WHERE id = {placeholder}", (novo_likes, id_treino))
        else:
            novo_likes = 0

    conn.commit()
    conn.close()

    return jsonify({"_id": id_treino, "likes": novo_likes}), 200

if __name__ == "__main__":
    servico.run(host="0.0.0.0", port=PORTA, debug=True)

