#import "template.typ": slide, tag, kpi, note, teal, gray

#set page(
  paper: "presentation-16-9",
  margin: (x: 1.8cm, y: 1.3cm),
  numbering: "1",
  number-align: right,
)
#set text(font: ("Liberation Sans", "DejaVu Sans"), size: 17pt, fill: rgb("#1e293b"))
#set par(justify: false, leading: 0.85em, spacing: 0.9em)

// ---------------------------------------------------------------------------
// Capa
// ---------------------------------------------------------------------------
#page(margin: (x: 2.2cm, y: 1.8cm))[
  #v(0.2cm)
  #text(size: 12pt, fill: gray)[Instituto Federal do Espírito Santo · Bacharelado em Sistemas de Informação]
  #v(0.5em)
  #text(size: 12pt, fill: gray)[Gerência de Processos de Negócio · 2026]
  #v(1.2em)
  #text(size: 30pt, weight: "bold", fill: teal)[Processos de negócio do módulo Saúde do superapp Cidadão Digital]
  #v(0.7em)
  #text(size: 18pt)[Publicação de dados oficiais e acompanhamento vacinal na Grande Vitória/ES]
  #v(1.4em)
  #text(size: 15pt)[Bruno da Fonseca Chevitarese]
  #v(0.2em)
  #text(size: 12pt, fill: gray)[Trabalho em grupo unipessoal — conforme acordo com o professor]
  #v(2em)
  #text(size: 12pt, fill: gray)[Apresentação final · Vitória/ES · 2026]
]

// ---------------------------------------------------------------------------
// Contexto
// ---------------------------------------------------------------------------
#slide("Contexto e problema")[
  #grid(columns: (1.15fr, 1fr), gutter: 1.2cm)[
    #set list(indent: 1em, spacing: 0.45em)
    #set text(size: 15pt)
    - Projeto de IC *Cidadão Digital*: superapp de cidadania para a Grande Vitória/ES.
    - Módulo Saúde: UBSs, UPAs e campanhas de vacinação a partir de dados abertos (SESA-ES e OpenStreetMap).
    - Dados oficiais existem, mas estão dispersos, desatualizados e não geram ação.
    - O cidadão sabe da campanha, mas não sabe se há vaga, onde e quando.
  ][
    #note[
      *Pergunta do trabalho:* como publicar dados oficiais de saúde com confiança e, a partir deles, apoiar a regularização vacinal, envolvendo SESA-ES, OpenStreetMap, UBS e cidadão?
    ]
    #v(0.6em)
    #note[
      *Recorte:* dois processos de negócio integrados (P1 e P2), com colaboração multi-pool, validação e protótipo funcional.
    ]
  ]
]

#slide("Objetivo e método")[
  #grid(columns: (1.1fr, 1fr), gutter: 1.4cm)[
    #set list(indent: 1em, spacing: 0.4em)
    #set text(size: 14pt)
    - *Modelo de negócio* e delimitação de escopo.
    - *Requisitos e histórias* com critérios verificáveis.
    - *BPMN 2.0.2*: duas colaborações com pools, raias e mensagens.
    - *Validação*: traces válidos/proibidos e análise estrutural.
    - *Interfaces*: protótipo de alta fidelidade (FastAPI + React + PostgreSQL).
    - *Rastreabilidade*: história → atividade BPMN → tela → endpoint.
  ][
    #note[
      #text(size: 12pt, fill: gray)[Percurso no estilo Design Science Research (HEVNER et al., 2004): problema → requisitos → artefato → avaliação.]
    ]
    #v(0.5em)
    #grid(columns: (1fr, 1fr, 1fr, 1fr), gutter: 0.4cm)[
      #kpi("2", "processos")
    ][
      #kpi("14", "histórias")
    ][
      #kpi("2", "colaborações")
    ][
      #kpi("26", "testes")
    ]
  ]
]

// ---------------------------------------------------------------------------
// Modelo de negócio
// ---------------------------------------------------------------------------
#slide("Modelo de negócio e proposta de valor")[
  #set list(indent: 1em, spacing: 0.45em)
  #set text(size: 15pt)
  - *Serviço:* canal único, gratuito e georreferenciado para consultar saúde e agir (agendar).
  - *Público:* cidadãos da Grande Vitória; curadoria de dados; unidades de saúde.
  - *Proposta de valor:* informação oficial *verificada e acionável*, curadoria com rastro e continuidade do cuidado.
  - *Parceiros:* SESA-ES, OpenStreetMap, UBS, Ifes e projeto Cidadão Digital.
  - *Valor público:* menos busca dispersa, menos deslocamentos, mais vacinação resolvida.
  #v(0.4em)
  #grid(columns: (1fr, 1fr, 1fr), gutter: 0.7cm)[
    #tag("Dados oficiais") #tag("Curadoria com rastro") #tag("Agendamento mediado")
  ]
]

#slide("Participantes e colaboração")[
  #text(size: 14pt)[Os processos integram participantes com papéis distintos — pools separados, mensagens explícitas:]
  #v(0.5em)
  #text(size: 12pt, table(
    columns: (1fr, 1.4fr, 1.4fr),
    stroke: (x, y) => (top: 0.5pt, bottom: if y == 0 { 0.5pt } else { 0pt }),
    inset: 6pt,
    align: left,
    table.header([*Participante*], [*Nos processos*], [*Interação*]),
    [Cidadão], [Consulta, reporta, decide agendar, comparece], [Recebe notificações; envia reporte e solicitação],
    [App Cidadão Digital], [Ingestão, curadoria, publicação, mediação], [Chama APIs, notifica, encaminha à UBS],
    [SESA-ES], [Campanhas de vacinação], [Responde à consulta de campanhas (caixa-preta)],
    [OpenStreetMap], [Unidades e coordenadas], [Responde à consulta geoespacial (caixa-preta)],
    [UBS], [Confirma ou recusa agenda], [Responde à solicitação de vaga],
  ))
]

// ---------------------------------------------------------------------------
// Processos
// ---------------------------------------------------------------------------
#slide("P1 — Publicação de dados de saúde")[
  #align(center)[#image("img/p1.svg", height: 10.2cm)]
  #note[#text(size: 10.5pt)[Coleta paralela SESA-ES/OSM → qualidade → publicação → notificação. Exceções: API fora do ar adia o ciclo; dados inválidos vão à curadoria.]]
]

#slide("P1 — Decisões e exceções")[
  #set list(indent: 1em, spacing: 0.5em)
  #set text(size: 15pt)
  - *Paralelismo:* as duas fontes são coletadas ao mesmo tempo e sincronizadas antes de decidir.
  - *Gateways exclusivos:* “APIs responderam?” e “Dados íntegros?” com fluxo padrão para a exceção.
  - *Curadoria humana:* exceções de qualidade e reportes de cidadãos na mesma fila, com retorno ao cidadão.
  - *Publicação controlada:* unidade pode ser despublicada sem perder o registro.
  - *Auditoria:* toda execução gera status, contadores e erro (ingestion_runs).
]

#slide("P2 — Acompanhamento vacinal mediado")[
  #align(center)[#image("img/p2.svg", height: 10.2cm)]
  #note[#text(size: 10.5pt)[Rota diária → dose em atraso → lembrete → solicitação → resposta da UBS. Confirmação com data/local ou recusa com motivo; reavaliação em 7 dias.]]
]

#slide("P2 — Decisões e exceções")[
  #set list(indent: 1em, spacing: 0.5em)
  #set text(size: 15pt)
  - *Elegibilidade:* dose não aplicada, atrasada/pendente e sem solicitação aberta.
  - *Mediação:* a vaga só existe após confirmação explícita da UBS; o app não promete regulação do SUS.
  - *Desfechos:* confirmada (data/local), recusada (motivo) ou decisão de adiar.
  - *Ciclo:* dose em dia → reavaliação em 7 dias (timer P7D).
  - *Transições inválidas* são bloqueadas (409/422), protegendo o estado.
]

#slide("Integração entre os processos")[
  #grid(columns: (1fr, 1fr), gutter: 1.2cm)[
    #set list(indent: 1em, spacing: 0.45em)
    #set text(size: 14pt)
    - *P1 alimenta P2:* unidades e campanhas publicadas viram destino do agendamento e motivo de consulta.
    - *P2 realimenta P1:* reportes de inconsistência entram na curadoria e podem despublicar unidades.
    - *Participantes compartilhados:* Cidadão, App e UBS.
    - *Dados compartilhados:* unidades, vacinas, registros e notificações.
  ][
    #note[
      *Evento comum:* campanha ativa publicada → notificação ao cidadão. *Reavaliação diária* detecta atraso e move o P2.
    ]
    #v(0.5em)
    #note[
      Dois processos no mesmo domínio, com vínculos explícitos — não um conjunto desconexo para cumprir quantidade.
    ]
  ]
]

// ---------------------------------------------------------------------------
// Validação
// ---------------------------------------------------------------------------
#slide("Validação dos modelos")[
  #grid(columns: (1fr, 1fr), gutter: 1cm)[
    #set list(indent: 1em, spacing: 0.4em)
    #set text(size: 13pt)
    - *Traces válidos:* P1 feliz, falha de fonte, exceção de qualidade e reporte; P2 confirmado, recusado, inválido e ciclo de 7 dias.
    - *Traces proibidos:* publicar sem qualidade; confirmar sem solicitação; mensagem no mesmo pool.
    - *Regras:* precedência, exclusividade, obrigatoriedade e simultaneidade permitida.
  ][
    #set list(indent: 1em, spacing: 0.4em)
    #set text(size: 13pt)
    - *Análise estrutural:* 1 início e fins alcançáveis por processo, sem inalcançáveis, sem deadlocks.
    - *Evidências:* validador BPMN + round-trip; bpmn-moddle 0 avisos; testes exercitam os caminhos.
  ]
  #v(0.4em)
  #note[#text(size: 12pt)[Conclusão adequada: fins distinguem publicação, adiamento, escalação, agendamento, recusa e adiamento do cidadão.]]
]

// ---------------------------------------------------------------------------
// Protótipo
// ---------------------------------------------------------------------------
#slide("Protótipo — visão do cidadão")[
  #grid(columns: (1fr, 1fr), gutter: 0.7cm)[
    #image("img/app/02-home.png", height: 8.4cm)
  ][
    #image("img/app/04-wallet.png", height: 8.4cm)
  ]
  #v(0.2em)
  #text(size: 10pt, fill: gray)[Painel com alerta de atraso, atalhos e campanhas; carteira com status por dose e solicitação em análise.]
]

#slide("Protótipo — curadoria e UBS")[
  #grid(columns: (1fr, 1fr), gutter: 0.7cm)[
    #image("img/app/05-staff.png", height: 8.4cm)
  ][
    #image("img/app/07-ubs.png", height: 8.4cm)
  ]
  #v(0.2em)
  #text(size: 10pt, fill: gray)[Painel de ingestão com disparo do P1 e trilha de execuções; fila da UBS com confirmação/recusa.]
]

#slide("Protótipo — desfecho do agendamento")[
  #grid(columns: (1fr, 1fr), gutter: 0.7cm)[
    #image("img/app/09-agenda.png", height: 8.4cm)
  ][
    #image("img/app/10-alerts.png", height: 8.4cm)
  ]
  #v(0.2em)
  #text(size: 10pt, fill: gray)[Agenda com data/local confirmados e alertas de campanha, atraso, confirmação e retorno da curadoria.]
]

// ---------------------------------------------------------------------------
// Rastreabilidade e encerramento
// ---------------------------------------------------------------------------
#slide("Rastreabilidade e arquitetura")[
  #grid(columns: (1.1fr, 1fr), gutter: 1cm)[
    #set list(indent: 1em, spacing: 0.4em)
    #set text(size: 13pt)
    - *14 histórias* mapeadas para processos, atividades, telas e endpoints.
    - *2 colaborações* com pools, raias e 13 fluxos de mensagem.
    - Protótipo *Dockerizado*: nginx + API + worker + PostgreSQL interno.
    - Banco *sem porta no host* e rede interna; API e worker não-root.
  ][
    #image("img/arquitetura.svg", width: 100%)
  ]
]

#slide("Resultados, limites e próximos passos")[
  #grid(columns: (1fr, 1fr), gutter: 1.2cm)[
    #set list(indent: 1em, spacing: 0.4em)
    #set text(size: 13pt)
    - *Resultados:* processos modelados e validados; protótipo funcional; 26 testes; relatório e artefatos reprodutíveis.
    - *Limites:* fontes simuladas; agendamento mediado (sem regulação oficial); sem timeouts; avaliação com usuários futura.
  ][
    #set list(indent: 1em, spacing: 0.4em)
    #set text(size: 13pt)
    - *Próximos passos:* APIs oficiais SESA/OSM; P3 (vaga/encaminhamento); eventos de fronteira por SLA; avaliação TAM na IC; acessibilidade e CI.
  ]
  #v(0.6em)
  #note[#text(size: 13pt)[*Demonstração:* ciclo P1 na curadoria → reporte → mapa; lembrete de dose → solicitação → confirmação na UBS.]]
]

#slide("Obrigado!")[
  #v(1.2cm)
  #align(center)[
    #text(size: 26pt, weight: "bold", fill: teal)[Obrigado!]
    #v(0.6em)
    #text(size: 14pt)[Perguntas e demonstração ao vivo do protótipo]
    #v(1.2em)
    #text(size: 12pt, fill: gray)[Bruno da Fonseca Chevitarese · Ifes · Gerência de Processos de Negócio · 2026]
  ]
]
