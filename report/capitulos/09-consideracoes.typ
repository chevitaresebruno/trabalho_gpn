  #heading("Considerações finais")

  == Síntese dos resultados

  O trabalho entregou dois processos de negócio integrados no domínio da saúde pública
  da Grande Vitória: a *publicação de dados de saúde* (P1), com colaboração entre
  Cidadão, App, SESA-ES e OpenStreetMap, e o *acompanhamento vacinal mediado pelo app*
  (P2), com colaboração entre Cidadão, App e UBS. Os processos foram descritos em fichas
  completas, modelados em BPMN 2.0.2 com pools, raias e fluxos de mensagem, validados por
  traces e análise estrutural e conectados a 14 histórias de usuário com critérios
  verificáveis.

  Além da modelagem, o grupo construiu um protótipo funcional de alta fidelidade que
  executa os processos ponta a ponta — da ingestão e curadoria à solicitação e resposta
  de agendamento —, com 26 testes automatizados, trilha de auditoria, controle de acesso
  por perfil e banco de dados isolado em rede interna. A matriz de rastreabilidade
  conecta histórias, atividades BPMN, telas e endpoints, permitindo verificar a coerência
  do conjunto.

  == Limitações

  + *Fontes simuladas:* as APIs da SESA-ES e do OpenStreetMap são representadas por
    fixtures com o mesmo contrato de dados; a integração real depende das parcerias
    previstas no projeto de IC.
  + *Agendamento mediado:* não há integração transacional com a regulação oficial do
    SUS; a confirmação de vaga é uma resposta explícita da UBS no app, e não uma
    autorização do sistema regulador.
  + *Eventos de fronteira:* o subconjunto BPMN utilizado não modela timeouts de espera
    (por exemplo, UBS que não responde). A análise estrutural cobre os caminhos
    modelados, mas não SLAs.
  + *Avaliação com usuários:* não foi conduzida avaliação formal de usabilidade ou
    acessibilidade; os testes com usuários estão previstos na fase de avaliação da IC
    (modelo TAM).
  + *Stack do protótipo:* a entrega usa FastAPI, enquanto o plano da IC prevê
    microsserviços em Golang. A modelagem e os contratos de dados são independentes da
    linguagem.
  + *Grupo unipessoal:* o trabalho foi realizado individualmente, conforme acordo com o
    professor; por isso, foram modelados exatamente dois processos, o mínimo exigido.

  == Trabalhos futuros

  Como evolução, destacam-se: (i) integrar as APIs oficiais da SESA-ES e do
  OpenStreetMap; (ii) acrescentar um terceiro processo (solicitação de informação sobre
  vaga/encaminhamento), compartilhando os mesmos participantes; (iii) modelar eventos de
  fronteira por tempo e expiração de solicitações; (iv) avaliar usabilidade e impacto com
  o modelo TAM, em alinhamento com a IC; (v) conduzir auditoria de acessibilidade e
  segurança; e (vi) evoluir o schema para migrações versionadas (Alembic) e implantação
  contínua.

  == Considerações

  O percurso mostrou que a diferença entre uma “vitrine de dados” e um sistema de
  informação orientado a processos está na explicitação de *quem faz o quê, com quais
  regras e em resposta a quais eventos*. Ao modelar a publicação como colaboração com
  curadoria e a vacinação como um ciclo mediado com a UBS, foi possível justificar cada
  tela e cada requisito a partir de uma necessidade de negócio — e usar o protótipo como
  evidência comportamental dos modelos. O trabalho também produziu artefatos
  reaproveitáveis na IC, aproximando a disciplina do projeto de pesquisa no qual o
  integrante atua.
