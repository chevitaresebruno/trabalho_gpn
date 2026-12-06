#import "../template.typ": figura-paisagem, tabela

  #heading("Modelos BPMN e colaboração")

  == Visão geral da notação

  Os dois processos foram modelados em BPMN 2.0.2 (OMG, 2013) como *colaborações*: cada
  participante externo relevante é um *pool* distinto, e as trocas entre eles são
  *fluxos de mensagem*. Dentro do pool do aplicativo, os setores são representados por
  *raias* (lanes), com fluxos de sequência — distinção exigida pelo enunciado. SESA-ES,
  OpenStreetMap e UBS aparecem como *caixas-pretas*: seus processos internos não fazem
  parte do escopo, mas suas interações são explícitas por meio de mensagens.

  Os pools do cidadão contêm o processo de uso do app; o pool do aplicativo contém as
  automações e o atendimento; os pools externos recebem e enviam mensagens. Eventos de
  mensagem marcam o início do processo do cidadão (notificação recebida) e tarefas de
  envio/recebimento representam as chamadas às APIs e à UBS.

  == P1 — Publicação de dados de saúde (colaboração)

  O fluxo principal percorre: início do ciclo (app_start) → espera de 12 horas
  (app_timer) → divisão paralela (app_split) → solicitação e recebimento das campanhas
  da SESA-ES (app_req_sesa, app_resp_sesa) e das unidades do OpenStreetMap
  (app_req_osm, app_resp_osm) → sincronização (app_join) → decisão “APIs responderam?”
  (app_decide_api). Em caso de falha, o ciclo é adiado (app_retry). Em caso de sucesso,
  os dados são normalizados e geocodificados (app_normalize), passam pelas regras de
  qualidade (app_quality) e pela decisão “Dados íntegros?” (app_decide_quality). Se
  íntegros, o cache é atualizado (app_cache) e os cidadãos são notificados
  (app_notify) até o fim “Dados publicados” (app_end). Se houver violação, a exceção vai
  para a curadoria manual (app_manual) e termina em “Publicação escalada”
  (app_end_manual). O cidadão, ao receber a notificação (cid_start), consulta a unidade
  ou campanha (cid_view) e, se identificar divergência, envia um reporte (cid_report),
  que alimenta a mesma curadoria por fluxo de mensagem.

  #figura-paisagem(
    "img/p1.svg",
    "Colaboração do P1: Cidadão, App Cidadão Digital (com raias Coleta, Curadoria e Publicação), SESA-ES e OpenStreetMap.",
  )

  == P2 — Acompanhamento vacinal (colaboração)

  A automação começa na rota diária (av_start), detecta a dose em atraso (av_detect) e
  decide (av_decide_open). Se a dose não está atrasada, reavalia em sete dias
  (av_timer) e retorna à detecção; se está, notifica o cidadão (av_notify). O cidadão
  confere a carteira (cv_view), decide agendar (cv_decide), envia a solicitação
  (cv_request) e aguarda a resposta (cv_wait). O app recebe a solicitação (av_recv),
  valida a elegibilidade (av_validate), decide (av_decide_valid) e, se inválida,
  comunica a pendência (av_invalid); se válida, encaminha à UBS (av_forward) e aguarda a
  resposta (av_wait). A UBS responde por mensagem; o app decide se há vaga (av_route):
  havendo, notifica a confirmação com data e local (av_confirm); não havendo, notifica a
  recusa (av_reject). O cidadão recebe o desfecho e, se confirmado, comparece à unidade
  (cv_go) encerrando em “Dose agendada” (cv_end_ok).

  #figura-paisagem(
    "img/p2.svg",
    "Colaboração do P2: Cidadão, App Cidadão Digital (raias Automação e Atendimento) e UBS de referência.",
  )

  == Decisões de modelagem justificadas

  #tabela("Decisões de modelagem não triviais e justificativas.", table(
    columns: (1.2fr, 2fr),
    stroke: (x, y) => (top: 0.6pt, bottom: if y == 0 { 0.6pt } else { 0pt }),
    inset: 5pt,
    align: left,
    table.header([*Decisão*], [*Justificativa*]),
    [Pools para SESA-ES, OpenStreetMap e UBS, e não raias], [São organizações distintas, com autonomia e processos internos próprios; a colaboração ocorre por mensagens, e o escopo do trabalho não inclui modelar seus processos internos (caixas-pretas).],
    [Raias internas no App (Coleta, Curadoria, Publicação; Automação, Atendimento)], [São papéis/setores do mesmo participante, com fluxo de sequência; a separação evidencia a passagem do trabalho entre automação e pessoas.],
    [Eventos de tempo intermediários (PT12H e P7D), e não eventos de início por timer], [O ciclo do P1 é iniciado pela equipe de dados e o do P2 pela rota diária; o timer representa a espera/reavaliação dentro do processo em execução.],
    [Split e join paralelos na coleta do P1], [As duas fontes são independentes e podem ser consultadas ao mesmo tempo; o join garante que a decisão de publicação só ocorra após ambas responderem (ou falharem).],
    [Gateways exclusivos com fluxo padrão], [As decisões são mutuamente exclusivas; o fluxo padrão (falha, exceção, recusa) garante totalidade e evita traces sem saída.],
    [Tarefas de envio/recebimento nas trocas externas], [Tornam explícitas as mensagens trocadas com SESA-ES, OpenStreetMap, cidadão e UBS, alinhadas aos fluxos de mensagem do diagrama.],
    [Tarefa de regra para qualidade e elegibilidade], [As decisões dependem de regras de negócio verificáveis (R2 e elegibilidade da dose), separáveis da automação e testáveis.],
    [Curadoria como tarefa manual], [A resolução de exceções exige julgamento humano e retorno ao cidadão; a tarefa manual evidencia a atividade humana no processo.],
    [Sem subprocessos e eventos de fronteira], [Limitação do subconjunto BPMN suportado pelo gerador e do escopo do trabalho; as exceções foram tratadas por gateways e fins alternativos, registradas como limite na seção 9.],
  ))

  == Conformidade e editabilidade

  Os arquivos `.bpmn` são BPMN 2.0.2 com *Diagram Interchange* (DI) gerado de forma
  determinística: cada nó e fluxo possui forma/aresta com coordenadas, e os pools e raias
  são representados com `isHorizontal`. A validação em camadas verifica o schema, as
  regras semânticas (um evento de início por processo, fins alcançáveis, gateways e
  condições), a completude do DI, a unicidade de identificadores e o *round-trip*
  renderização→parse. Em verificação independente, os arquivos foram lidos pelo
  `bpmn-moddle` 10.3.1 sem avisos, e as imagens foram produzidas pelo motor oficial do
  bpmn.io. Os arquivos permanecem editáveis em ferramentas como o bpmn.io e estão
  disponíveis em `report/processos/`, acompanhados das exportações em SVG.
