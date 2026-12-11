:- module(base_conhecimento, [
    genero/5,
    subgenero/2,
    artista_representativo/2,
    clima_compativel/2,
    recomendar_avancado/4,
    pertence_a_familia/2
]).

:- dynamic genero/5.
:- dynamic subgenero/2.
:- dynamic artista_representativo/2.

genero(rock, eua_reino_unido, energetico, guitarra, 120).
genero(samba, brasil, festivo, percussao, 100).
genero(bossa_nova, brasil, relaxante, violao, 80).
genero(jazz, eua, sofisticado, saxofone, 110).
genero(eletronica, global, dancante, sintetizador, 128).
genero(forro, brasil, festivo, sanfona, 115).
genero(mpb, brasil, reflexivo, violao, 90).
genero(hip_hop, eua, urbano, batida_eletronica, 95).

subgenero(heavy_metal, rock).
subgenero(punk, rock).
subgenero(rock_progressivo, rock).
subgenero(pagode, samba).
subgenero(samba_de_roda, samba).
subgenero(bebop, jazz).
subgenero(house, eletronica).
subgenero(techno, eletronica).
subgenero(baiao, forro).
subgenero(trap, hip_hop).

artista_representativo('Queen', rock).
artista_representativo('Cartola', samba).
artista_representativo('Tom Jobim', bossa_nova).
artista_representativo('Miles Davis', jazz).
artista_representativo('Daft Punk', eletronica).
artista_representativo('Luiz Gonzaga', forro).
artista_representativo('Chico Buarque', mpb).
artista_representativo('Kendrick Lamar', hip_hop).

clima_compativel(Clima, Clima).
clima_compativel(energetico, dancante).
clima_compativel(dancante, energetico).
clima_compativel(relaxante, reflexivo).
clima_compativel(reflexivo, relaxante).
clima_compativel(festivo, dancante).
clima_compativel(dancante, festivo).
clima_compativel(sofisticado, reflexivo).
clima_compativel(urbano, energetico).

recomendar_avancado(ClimaDesejado, BpmAlvo, Genero, BpmReal) :-
    genero(Genero, _, ClimaDesejado, _, BpmReal),
    Diferenca is abs(BpmReal - BpmAlvo),
    Diferenca =< 15.

recomendar_avancado(ClimaDesejado, BpmAlvo, Genero, BpmReal) :-
    genero(Genero, _, ClimaBase, _, BpmReal),
    ClimaBase \= ClimaDesejado,
    clima_compativel(ClimaDesejado, ClimaBase),
    Diferenca is abs(BpmReal - BpmAlvo),
    Diferenca =< 25.

pertence_a_familia(Estilo, GeneroPai) :-
    pertence_a_familia_aux(Estilo, GeneroPai, [Estilo]).

pertence_a_familia_aux(Estilo, GeneroPai, _) :-
    subgenero(Estilo, GeneroPai).

pertence_a_familia_aux(Estilo, GeneroPai, Visitados) :-
    subgenero(Estilo, Intermediario),
    \+ member(Intermediario, Visitados),
    pertence_a_familia_aux(Intermediario, GeneroPai, [Intermediario|Visitados]).