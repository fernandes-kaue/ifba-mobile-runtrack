-- Inicializacao do Banco de Dados PostgreSQL do RunTrack

CREATE TABLE IF NOT EXISTS treinos (
    id SERIAL PRIMARY KEY,
    datetime VARCHAR(50) NOT NULL,
    athlete_name VARCHAR(100) NOT NULL,
    athlete_avatar VARCHAR(100) NOT NULL DEFAULT 'avatar.png',
    likes INT NOT NULL DEFAULT 0,
    workout_name VARCHAR(200) NOT NULL,
    workout_description TEXT NOT NULL,
    workout_type VARCHAR(50) NOT NULL,
    distance_km NUMERIC(5, 2) NOT NULL,
    duration_min INT NOT NULL,
    pace VARCHAR(50) NOT NULL,
    elevation_m INT NOT NULL DEFAULT 0,
    image VARCHAR(100) NOT NULL DEFAULT 'treino.jpeg'
);

CREATE TABLE IF NOT EXISTS comentarios (
    id SERIAL PRIMARY KEY,
    workout_id INT NOT NULL,
    user_id INT NOT NULL DEFAULT 1,
    user_name VARCHAR(100) NOT NULL,
    user_email VARCHAR(100) NOT NULL,
    datetime VARCHAR(50) NOT NULL,
    content TEXT NOT NULL
);

-- Seed de Treinos (24 treinos para demonstrar lazy-loading fluido)
INSERT INTO treinos (id, datetime, athlete_name, athlete_avatar, likes, workout_name, workout_description, workout_type, distance_km, duration_min, pace, elevation_m, image) VALUES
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
(12, '2026-09-16T05:50:00', 'Kauê Fernandes', 'avatar.png', 24, 'Longo Preparatório Meia Maratona', 'Simulação oficial de percurso de 21 km com gel a cada 7 km. Preparação física atingindo o ápice.', 'Longo', 21.1, 118, '5:35 min/km', 140, 'treino.jpeg'),
(13, '2026-11-03T06:20:00', 'Kauê Fernandes', 'avatar.png', 16, 'Recuperação Pós-Prova', 'Trote leve para soltar as pernas depois da prova de 10 km. Foco em respiração e cadência baixa.', 'Regenerativo', 5.2, 33, '6:21 min/km', 22, 'treino.jpeg'),
(14, '2026-11-05T18:40:00', 'Júlia Ramos', 'avatar.png', 9, 'Intervalado 6x800m', 'Aquecimento de 1,5 km + 6 séries de 800 m em ritmo forte com 2 min de trote entre elas.', 'Intervalado', 8.4, 41, '4:53 min/km', 16, 'treino.jpeg'),
(15, '2026-11-07T07:10:00', 'Carlos Silva', 'avatar.png', 13, 'Longão da Serra', 'Percurso com subidas longas e descidas técnicas. Trabalho de força e resistência em altitude.', 'Longo', 18.0, 105, '5:50 min/km', 320, 'treino.jpeg'),
(16, '2026-11-09T17:30:00', 'Mariana Souza', 'avatar.png', 7, 'Fartlek de 30 Minutos', 'Alternância de 2 min forte e 1 min leve durante 30 minutos, sem pausa total.', 'Fartlek', 7.5, 38, '5:04 min/km', 35, 'treino.jpeg'),
(17, '2026-11-12T06:00:00', 'Pedro Henrique', 'avatar.png', 11, 'Tempo Run 8 km', 'Blocos de 2 km em ritmo de prova com 1 min de recuperação entre os blocos.', 'Tempo Run', 8.0, 37, '4:38 min/km', 24, 'treino.jpeg'),
(18, '2026-11-14T07:45:00', 'Aline Costa', 'avatar.png', 14, 'Trail no Morro do Cruzeiro', 'Trilha com trechos técnicos, pedras e muita subida. Ritmo controlado para evitar torções.', 'Trail', 10.5, 78, '7:26 min/km', 410, 'treino.jpeg'),
(19, '2026-11-17T18:20:00', 'Rafael Lima', 'avatar.png', 6, 'Rodagem Noturna', 'Corrida leve após o trabalho para manter a consistência semanal. Iluminação e segurança em primeiro lugar.', 'Regenerativo', 6.0, 37, '6:10 min/km', 28, 'treino.jpeg'),
(20, '2026-11-19T05:50:00', 'Kauê Fernandes', 'avatar.png', 21, 'Progressivo 12 km', 'Começou em 5:50 min/km e terminou em 4:45 no último quilômetro. Excelente controle de ritmo.', 'Progressivo', 12.0, 64, '5:20 min/km', 90, 'treino.jpeg'),
(21, '2026-11-22T08:00:00', 'Beatriz Nunes', 'avatar.png', 8, 'Primeiro Longo de 15 km', 'Estreia na distância com hidratação a cada 5 km. Ritmo confortável do início ao fim.', 'Longo', 15.0, 94, '6:16 min/km', 110, 'treino.jpeg'),
(22, '2026-11-24T17:40:00', 'Lucas Almeida', 'avatar.png', 5, 'Tiros Curtos na Pista', 'Aquecimento + 10x 200 m em velocidade com 1 min de trote entre os tiros + desaquecimento.', 'Intervalado', 6.2, 30, '4:50 min/km', 10, 'treino.jpeg'),
(23, '2026-11-26T06:30:00', 'Fernanda Rocha', 'avatar.png', 10, 'Subidas Repetidas no Parque', '6 repetições de 300 m em subida forte com descida leve para recuperação ativa.', 'Fartlek', 8.8, 52, '5:54 min/km', 180, 'treino.jpeg'),
(24, '2026-11-28T07:20:00', 'Kauê Fernandes', 'avatar.png', 27, 'Longo de 24 km com Géis', 'Preparação para maratona com gel a cada 8 km. Foco em nutrição e ritmo constante.', 'Longo', 24.0, 136, '5:40 min/km', 160, 'treino.jpeg')
ON CONFLICT (id) DO NOTHING;

SELECT setval('treinos_id_seq', (SELECT MAX(id) FROM treinos));

-- Seed de Comentários
INSERT INTO comentarios (id, workout_id, user_id, user_name, user_email, datetime, content) VALUES
(1, 1, 2, 'Carlos Silva', 'carlos@gmail.com', '2026-09-27T10:45:00-0300', 'Pace excelente para a distância! Parabéns pela disciplina e constância!'),
(2, 1, 3, 'Mariana Souza', 'mariana@gmail.com', '2026-09-27T11:20:00-0300', 'A orla sempre rende um longão sensacional com a brisa do mar.'),
(3, 2, 1, 'Kauê Fernandes', 'kaue@runtrack.com', '2026-09-26T18:30:00-0300', 'Tiros de 400m são exigentes, mas constroem muito condicionamento aeróbico.'),
(4, 4, 4, 'Aline Costa', 'aline@gmail.com', '2026-09-24T20:10:00-0300', 'Sub 50 nos 10 km! Ritmo forte demais!')
ON CONFLICT (id) DO NOTHING;

SELECT setval('comentarios_id_seq', (SELECT MAX(id) FROM comentarios));

