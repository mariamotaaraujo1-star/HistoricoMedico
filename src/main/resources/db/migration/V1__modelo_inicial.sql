CREATE TABLE usuarios (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome text NOT NULL CHECK (btrim(nome) <> ''),
    email text NOT NULL CHECK (email = btrim(email) AND email <> ''),
    senha_hash text NOT NULL CHECK (btrim(senha_hash) <> ''),
    ativo boolean NOT NULL DEFAULT true,
    criado_em timestamptz NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX usuarios_email_unico ON usuarios (lower(email));

CREATE TABLE pacientes (
    usuario_id bigint PRIMARY KEY REFERENCES usuarios (id) ON DELETE RESTRICT,
    cpf text UNIQUE CHECK (cpf ~ '^[0-9]{11}$'),
    data_nascimento date
);

CREATE TABLE profissionais (
    usuario_id bigint PRIMARY KEY REFERENCES usuarios (id) ON DELETE RESTRICT,
    profissao text NOT NULL CHECK (btrim(profissao) <> ''),
    conselho text,
    uf_registro text,
    numero_registro text,
    CONSTRAINT profissionais_registro_completo CHECK (
        (conselho IS NULL AND uf_registro IS NULL AND numero_registro IS NULL)
        OR (
            conselho IS NOT NULL AND conselho <> '' AND conselho = upper(btrim(conselho))
            AND uf_registro IS NOT NULL AND uf_registro ~ '^[A-Z]{2}$'
            AND numero_registro IS NOT NULL AND btrim(numero_registro) <> ''
            AND numero_registro = btrim(numero_registro)
        )
    ),
    UNIQUE (conselho, uf_registro, numero_registro)
);

CREATE TABLE documentos_clinicos (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    paciente_id bigint NOT NULL REFERENCES pacientes (usuario_id) ON DELETE RESTRICT,
    tipo text NOT NULL CHECK (tipo IN ('EXAME', 'LAUDO', 'OUTRO')),
    titulo text NOT NULL CHECK (btrim(titulo) <> ''),
    data_documento date,
    instituicao_origem text,
    conteudo_textual text CHECK (btrim(conteudo_textual) <> ''),
    criado_em timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX documentos_clinicos_linha_do_tempo
    ON documentos_clinicos (paciente_id, data_documento DESC NULLS LAST, id DESC);

CREATE TABLE anexos (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    documento_id bigint NOT NULL REFERENCES documentos_clinicos (id) ON DELETE CASCADE,
    nome_original text NOT NULL CHECK (btrim(nome_original) <> ''),
    tipo_midia text NOT NULL CHECK (btrim(tipo_midia) <> ''),
    conteudo bytea NOT NULL CHECK (octet_length(conteudo) BETWEEN 1 AND 10485760),
    criado_em timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX anexos_por_documento ON anexos (documento_id);

CREATE TABLE compartilhamentos (
    documento_id bigint NOT NULL REFERENCES documentos_clinicos (id) ON DELETE CASCADE,
    profissional_id bigint NOT NULL REFERENCES profissionais (usuario_id) ON DELETE RESTRICT,
    concedido_em timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (documento_id, profissional_id)
);

CREATE INDEX compartilhamentos_por_profissional
    ON compartilhamentos (profissional_id, documento_id);
