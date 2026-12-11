FROM swipl:latest

ENV PORT=8080
ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8

WORKDIR /app

COPY base_conhecimento.pl servidor_musica.pl index.html ./

EXPOSE 8080

CMD ["swipl", "-q", "-s", "servidor_musica.pl", "-g", "iniciar_servidor_nuvem"]