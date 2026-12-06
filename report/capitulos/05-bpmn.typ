#import "../template.typ": figura-paisagem, tabela

#heading("Modelos BPMN e colaboração")

  == Visão geral

  Os processos foram modelados em BPMN 2.0.2 (OMG, 2013) como colaborações: cada
  participante externo é um *pool*, e as trocas entre eles são *fluxos de mensagem*.
  Dentro do pool do app, os setores são *raias* com fluxos de sequência — distinção
  exigida pelo enunciado. SESA-ES, OpenStreetMap e UBS são caixas-pretas: seus processos
  internos estão fora do escopo, mas as interações são explícitas. Eventos de mensagem
  marcam o início do processo do cidadão; tarefas de envio/recebimento representam as
  chamadas às APIs e à UBS.

  == P1 — Publicação de dados de saúde (colaboração)

  O ciclo inicia (app_start), espera 12 horas (app_timer), divide em paralelo
  (app_split), coleta campanhas (app_req_sesa, app_resp_sesa) e unidades
  (app_req_osm, app_resp_osm), sincroniza (app_join) e decide se as APIs responderam
  (app_decide_api). Com falha, adia (app_retry); com sucesso, normaliza
  (app_normalize), aplica qualidade (app_quality) e decide a integridade
  (app_decide_quality). Íntegros: publica (app_cache), notifica (app_notify) e encerra
  (app_end); exceção: curadoria (app_manual) e “Publicação escalada”
  (app_end_manual). O cidadão recebe a notificação (cid_start), consulta (cid_view) e
  pode reportar divergência (cid_report), alimentando a curadoria.

  #figura-paisagem(
    "img/p1.svg",
    "Colaboração do P1: Cidadão, App Cidadão Digital (raias Coleta, Curadoria e Publicação), SESA-ES e OpenStreetMap.",
  )

  == P2 — Acompanhamento vacinal (colaboração)

  A automação inicia na rota diária (av_start), detecta atraso (av_detect) e decide
  (av_decide_open); se em dia, reavalia em 7 dias (av_timer); se atrasada, notifica
  (av_notify). O cidadão confere a carteira (cv_view), decide (cv_decide), envia a
  solicitação (cv_request) e aguarda (cv_wait). O app recebe (av_recv), valida
  (av_validate), decide (av_decide_valid) e encaminha à UBS (av_forward) ou comunica
  pendência (av_invalid). A UBS responde; o app decide a vaga (av_route) e notifica
  confirmação (av_confirm) ou recusa (av_reject). O cidadão comparece (cv_go) e
  encerra em “Dose agendada” (cv_end_ok).

  #figura-paisagem(
    "img/p2.svg",
    "Colaboração do P2: Cidadão, App Cidadão Digital (raias Automação e Atendimento) e UBS de referência.",
  )

  == Decisões de modelagem

  #tabela("Decisões de modelagem não triviais e justificativas.", table(
    columns: (1.2fr, 2fr),
    stroke: (x, y) => (top: 0.6pt, bottom: if y == 0 { 0.6pt } else { 0pt }),
    inset: 5pt,
    align: left,
    table.header([*Decisão*], [*Justificativa*]),
    [Pools para SESA-ES, OSM e UBS; raias no App], [Organizações distintas colaboram por mensagens e têm processos internos fora do escopo; as raias (Coleta/Curadoria/Publicação; Automação/Atendimento) representam setores do mesmo participante, com fluxo de sequência.],
    [Eventos de tempo intermediários (PT12H, P7D)], [O ciclo do P1 é iniciado pela equipe e o do P2 pela rota diária; o timer representa a espera/reavaliação dentro da instância.],
    [Split/join paralelos na coleta do P1], [As fontes são independentes e podem ser consultadas ao mesmo tempo; o join garante que a decisão ocorra após ambas responderem.],
    [Gateways exclusivos com fluxo padrão], [As decisões são mutuamente exclusivas; o fluxo padrão (falha, exceção, recusa) garante totalidade e evita traces sem saída.],
    [Tarefas tipadas e curadoria manual], [Envio/recebimento explicitam as mensagens; tarefas de regra isolam qualidade/elegibilidade; a curadoria manual evidencia a atividade humana.],
    [Sem subprocessos e eventos de fronteira], [Limitação do subconjunto BPMN e do escopo; exceções foram tratadas por gateways e fins alternativos (ver seção 9).],
  ))

  == Conformidade e editabilidade

  Os `.bpmn` são BPMN 2.0.2 com *Diagram Interchange* determinístico: cada nó e fluxo
  tem forma/aresta e coordenadas, e pools/raias usam `isHorizontal`. A validação cobre
  schema, regras semânticas (um início por processo, fins alcançáveis, gateways e
  condições), completude do DI, unicidade de IDs e *round-trip*. Os arquivos foram lidos
  pelo `bpmn-moddle` 10.3.1 sem avisos e as imagens foram geradas pelo motor bpmn.io;
  permanecem editáveis e estão em `report/processos/`, com exportações em SVG.
