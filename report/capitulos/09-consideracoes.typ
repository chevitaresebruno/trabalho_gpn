#heading("Considerações finais")

  == Resultados

  Foram entregues dois processos integrados no domínio da saúde da Grande Vitória — P1
  (publicação de dados) e P2 (acompanhamento vacinal) —, descritos, modelados em BPMN
  com pools, raias e mensagens, validados por traces e conectados a 14 histórias com
  critérios verificáveis. O protótipo funcional executa os processos ponta a ponta, com
  26 testes automatizados, auditoria de ingestão, RBAC e banco isolado. A matriz de
  rastreabilidade liga histórias, atividades, telas e endpoints.

  == Limitações

  + Fontes simuladas por fixtures (SESA-ES e OpenStreetMap); a integração real depende
    das parcerias da IC.
  + Agendamento mediado: não há integração transacional com a regulação oficial do SUS.
  + Sem eventos de fronteira por tempo: esperas indefinidas (UBS sem resposta) não são
    modeladas como exceção; a análise cobre os caminhos modelados.
  + Sem avaliação formal de usabilidade/acessibilidade com usuários; prevista na IC (TAM).
  + FastAPI no protótipo, enquanto a IC prevê Golang; modelagem e contratos são
    independentes da linguagem.
  + Grupo unipessoal: exatamente dois processos, o mínimo exigido.

  == Trabalhos futuros

  Integrar as APIs oficiais; acrescentar o terceiro processo (solicitação de informação
  sobre vaga/encaminhamento); modelar timeouts e expiração de solicitações; avaliar
  usabilidade e impacto com o modelo TAM; conduzir auditoria de acessibilidade e
  segurança; evoluir o schema para migrações (Alembic) e implantação contínua.

  Em síntese, o trabalho mostrou que a diferença entre uma vitrine de dados e um sistema
  orientado a processos está em explicitar quem faz o quê, com quais regras e em resposta
  a quais eventos — e que o protótipo pode servir como evidência comportamental dos
  modelos, aproximando a disciplina do projeto de IC.
