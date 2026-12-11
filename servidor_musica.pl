:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_parameters)).
:- use_module(library(http/http_json)).
:- use_module(library(http/http_cors)).
:- use_module(library(http/http_files)).
:- use_module(base_conhecimento).

:- set_setting(http:cors, [*]).

:- http_handler(root(.), rota_raiz, []).
:- http_handler(root(generos), gerenciar_generos, []).
:- http_handler(root(recomendar), endpoint_recomendar, []).
:- http_handler(root(detalhes), endpoint_detalhes, []).

iniciar_servidor(Porta) :-
    http_server(http_dispatch, [port(Porta)]),
    format('Servidor REST Prolog rodando em http://localhost:~w~n', [Porta]).

iniciar_servidor_nuvem :-
    (   getenv('PORT', PortaAtom),
        atom_number(PortaAtom, Porta)
    ->  true
    ;   Porta = 8080
    ),
    http_server(http_dispatch, [port(Porta)]),
    format('Servidor REST Prolog rodando na porta ~w~n', [Porta]),
    thread_get_message(_).

rota_raiz(Request) :-
    http_reply_file('index.html', [unsafe(true)], Request).

gerenciar_generos(Request) :-
    cors_enable(Request, [methods([get, post, delete, options])]),
    member(method(Method), Request),
    tratar_metodo_generos(Method, Request).

tratar_metodo_generos(options, _) :-
    format('Content-type: text/plain~n~n').

tratar_metodo_generos(get, Request) :-
    http_parameters(Request, [
        origem(Origem, [optional(true)])
    ]),
    (   var(Origem)
    ->  findall(
            _{nome: G, origem: O, clima: C, instrumento: I, bpm: B},
            genero(G, O, C, I, B),
            Lista
        )
    ;   findall(
            _{nome: G, origem: Origem, clima: C, instrumento: I, bpm: B},
            genero(G, Origem, C, I, B),
            Lista
        )
    ),
    length(Lista, Total),
    reply_json_dict(_{total: Total, generos: Lista}, [status(200)]).

tratar_metodo_generos(post, Request) :-
    catch(
        http_read_json_dict(Request, Dados),
        _,
        (reply_json_dict(_{erro: 'JSON invalido'}, [status(400)]), fail)
    ),
    (   validar_dados_genero(Dados, Nome, Origem, Clima, Instrumento, Bpm)
    ->  (   genero(Nome, _, _, _, _)
        ->  reply_json_dict(_{erro: 'Genero ja existe'}, [status(409)])
        ;   assertz(genero(Nome, Origem, Clima, Instrumento, Bpm)),
            reply_json_dict(_{mensagem: 'Genero cadastrado com sucesso', nome: Nome}, [status(201)])
        )
    ;   reply_json_dict(_{erro: 'Campos obrigatorios ausentes ou invalidos (nome, origem, clima, instrumento, bpm > 0)'}, [status(400)])
    ).

tratar_metodo_generos(delete, Request) :-
    http_parameters(Request, [
        nome(Nome, [atom])
    ]),
    (   retract(genero(Nome, _, _, _, _))
    ->  reply_json_dict(_{mensagem: 'Genero removido', nome: Nome}, [status(200)])
    ;   reply_json_dict(_{erro: 'Genero nao encontrado'}, [status(404)])
    ).

endpoint_recomendar(Request) :-
    cors_enable,
    http_parameters(Request, [
        clima(Clima, [atom]),
        bpm(Bpm, [integer, default(110)])
    ]),
    findall(
        _{genero: G, bpm: B},
        recomendar_avancado(Clima, Bpm, G, B),
        Recomendacoes
    ),
    reply_json_dict(_{
        filtro: _{clima: Clima, bpm_alvo: Bpm},
        recomendacoes: Recomendacoes
    }).

endpoint_detalhes(Request) :-
    cors_enable,
    http_parameters(Request, [
        genero(Gen, [atom])
    ]),
    (   genero(Gen, Origem, Clima, Inst, Bpm)
    ->  findall(Sub, subgenero(Sub, Gen), Subgeneros),
        findall(Art, artista_representativo(Art, Gen), Artistas),
        reply_json_dict(_{
            genero: Gen,
            origem: Origem,
            clima: Clima,
            instrumento: Inst,
            bpm: Bpm,
            subgeneros: Subgeneros,
            artistas: Artistas
        })
    ;   reply_json_dict(_{erro: 'Genero nao encontrado'}, [status(404)])
    ).

validar_dados_genero(Dados, Nome, Origem, Clima, Instrumento, Bpm) :-
    is_dict(Dados),
    get_dict(nome, Dados, NomeRaw),
    get_dict(origem, Dados, OrigemRaw),
    get_dict(clima, Dados, ClimaRaw),
    get_dict(instrumento, Dados, InstRaw),
    get_dict(bpm, Dados, Bpm),
    string(NomeRaw), NomeRaw \= "",
    string(OrigemRaw), OrigemRaw \= "",
    string(ClimaRaw), ClimaRaw \= "",
    string(InstRaw), InstRaw \= "",
    number(Bpm), Bpm > 0,
    atom_string(Nome, NomeRaw),
    atom_string(Origem, OrigemRaw),
    atom_string(Clima, ClimaRaw),
    atom_string(Instrumento, InstRaw).