#import "../template.typ": tabela

  #heading("Validação dos modelos")

  == Método

  A validação combina três camadas complementares. A *validação estrutural* verifica o
  desenho do modelo: um único evento de início por processo, fins alcançáveis, ausência
  de atividades inalcançáveis ou sem saída, consistência dos gateways e completude do
  Diagram Interchange. A *validação comportamental por traces* descreve sequências
  observáveis de atividades para caminhos válidos e proibidos. A *validação de
  conformidade* compara o comportamento modelado com o do protótipo, por meio de testes
  automatizados que exercitam as mesmas decisões.

  Os traces são apresentados com os identificadores das atividades do diagrama (seção 5)
  e, quando útil, com o nome em seguida. Em processos com ramificações paralelas,
  diferentes ordenações representam execuções válidas; os traces abaixo marcam a
  concorrência com o símbolo ⇄.

  == Regras verificáveis

  #tabela("Regras de precedência, exclusividade, obrigatoriedade e simultaneidade — P1.", table(
    columns: (auto, 1.6fr, auto),
    stroke: (x, y) => (top: 0.6pt, bottom: if y == 0 { 0.6pt } else { 0pt }),
    inset: 5pt,
    align: left,
    table.header([*Regra*], [*Descrição verificável*], [*Tipo*]),
    [P1-R1], [A normalização (app_normalize) só ocorre após a sincronização das duas coletas (app_join).], [Precedência],
    [P1-R2], [A publicação no cache (app_cache) exige a decisão “íntegros” (app_decide_quality) — nunca após “exceção”.], [Precedência / obrigatoriedade],
    [P1-R3], [As coletas SESA-ES e OpenStreetMap são simultâneas; qualquer intercalação das duas é válida.], [Simultaneidade permitida],
    [P1-R4], [app_decide_api é exclusivo: exatamente um dos caminhos “ok” ou “falha” é percorrido; o fluxo padrão garante totalidade.], [Exclusividade],
    [P1-R5], [Toda instância termina em app_end, app_retry ou app_end_manual.], [Obrigatoriedade de término],
    [P1-R6], [Nenhum fluxo de mensagem conecta elementos do mesmo pool; trocas só ocorrem entre participantes distintos.], [Exclusividade de escopo],
  ))

  #tabela("Regras de precedência, exclusividade, obrigatoriedade e simultaneidade — P2.", table(
    columns: (auto, 1.6fr, auto),
    stroke: (x, y) => (top: 0.6pt, bottom: if y == 0 { 0.6pt } else { 0pt }),
    inset: 5pt,
    align: left,
    table.header([*Regra*], [*Descrição verificável*], [*Tipo*]),
    [P2-R1], [O encaminhamento à UBS (av_forward) só ocorre após a validação de elegibilidade (av_decide_valid) com “válida”.], [Precedência],
    [P2-R2], [A confirmação (av_confirm) só ocorre após a resposta da UBS (av_wait) e a decisão “há vaga”.], [Precedência],
    [P2-R3], [O cidadão só comparece (cv_go) após receber a confirmação; “sem vaga” leva a cv_end_wait, não a cv_go.], [Precedência],
    [P2-R4], [As decisões “dose atrasada?”, “solicitação válida?” e “há vaga?” são exclusivas, com fluxo padrão.], [Exclusividade],
    [P2-R5], [A recusa exige motivo registrado; a confirmação exige data futura.], [Obrigatoriedade],
    [P2-R6], [A reavaliação em 7 dias (av_timer) só retorna à detecção; nenhum caminho sai do ciclo sem passar por av_decide_open.], [Precedência / ciclo],
  ))

  == Traces válidos — P1

  #block(above: 1em, below: 1em)[
    #text(weight: "bold")[T1 — P1, caminho feliz com publicação e consulta do cidadão]
    #v(0.2em)
    #text(size: 10pt)[
      app_start → app_timer → app_split → ⇄ (app_req_sesa → app_resp_sesa) e
      (app_req_osm → app_resp_osm) ⇄ → app_join → app_decide_api(ok) → app_normalize →
      app_quality → app_decide_quality(íntegros) → app_cache → app_notify → app_end.
      Mensagens: *mf_req_sesa*, *mf_resp_sesa*, *mf_req_osm*, *mf_resp_osm*, *mf_notify*
      (notifica o cidadão). Cidadão: cid_start → cid_view → cid_decide(não) → cid_end_ok.
    ]
  ]

  #block(above: 1em, below: 1em)[
    #text(weight: "bold")[T2 — P1, falha de fonte de dados (ciclo adiado)]
    #v(0.2em)
    #text(size: 10pt)[
      app_start → app_timer → app_split → ⇄ coletas ⇄ → app_join →
      app_decide_api(falha) → app_retry. Nenhuma publicação no cache e nenhuma
      notificação de campanha é emitida; a execução é registrada como falha.
    ]
  ]

  #block(above: 1em, below: 1em)[
    #text(weight: "bold")[T3 — P1, exceção de qualidade encaminhada à curadoria]
    #v(0.2em)
    #text(size: 10pt)[
      app_start → app_timer → app_split → ⇄ coletas ⇄ → app_join →
      app_decide_api(ok) → app_normalize → app_quality →
      app_decide_quality(exceção) → app_manual → app_end_manual. A execução é
      concluída como publicação escalada, com item na fila de curadoria.
    ]
  ]

  #block(above: 1em, below: 1em)[
    #text(weight: "bold")[T4 — P1, reporte de inconsistência do cidadão]
    #v(0.2em)
    #text(size: 10pt)[
      Cidadão: cid_start → cid_view → cid_decide(sim) → cid_report →
      cid_end_report, com *mf_report* para app_manual. O app pode estar em qualquer
      ponto do T1 ou já encerrado; a curadoria trata o item, registra a resolução e
      notifica o cidadão.
    ]
  ]

  *Análise.* T1 e as variações de ordem das coletas representam a simultaneidade
  permitida (P1-R3). T2 evita publicar dados de uma fonte indisponível e mantém a trilha
  de auditoria. T3/T4 mostram que a exceção não interrompe o processo: ela é escalada
  para uma atividade humana e encerra com resultado de negócio claro. Nenhum trace
  percorre app_cache sem antes passar por app_quality, respeitando P1-R2.

  == Traces válidos — P2

  #block(above: 1em, below: 1em)[
    #text(weight: "bold")[T1 — P2, agendamento confirmado]
    #v(0.2em)
    #text(size: 10pt)[
      App: av_start → av_detect → av_decide_open(sim) → av_notify → (mv_lembrete)
      cidadão cv_start → cv_view → cv_decide(sim) → cv_request → (mv_solicitacao)
      av_recv → av_validate → av_decide_valid(válida) → av_forward →
      (mv_encaminhamento) UBS → (mv_resposta) av_wait → av_route(sim) →
      av_confirm → (mv_confirmado) cidadão cv_wait → cv_decide2(confirmada) →
      cv_go → cv_end_ok.
    ]
  ]

  #block(above: 1em, below: 1em)[
    #text(weight: "bold")[T2 — P2, resposta sem vaga]
    #v(0.2em)
    #text(size: 10pt)[
      App: av_start → av_detect → av_decide_open(sim) → av_notify → av_recv →
      av_validate → av_decide_valid(válida) → av_forward → av_wait →
      av_route(não) → av_reject → (mv_recusa) cidadão cv_wait →
      cv_decide2(sem vaga) → cv_end_wait. O motivo da recusa é registrado e
      notificado.
    ]
  ]

  #block(above: 1em, below: 1em)[
    #text(weight: "bold")[T3 — P2, solicitação inválida]
    #v(0.2em)
    #text(size: 10pt)[
      App: av_start → av_detect → av_decide_open(sim) → av_notify → av_recv →
      av_validate → av_decide_valid(inválida) → av_invalid → (mv_pendencia) cidadão
      cv_wait → cv_decide2(sem vaga) → cv_end_wait.
    ]
  ]

  #block(above: 1em, below: 1em)[
    #text(weight: "bold")[T4 — P2, cidadão decide adiar e dose não atrasada]
    #v(0.2em)
    #text(size: 10pt)[
      Cidadão: cv_start → cv_view → cv_decide(não) → cv_end_defer. App (variação):
      av_start → av_detect → av_decide_open(não) → av_timer → av_detect (nova
      iteração do ciclo de 7 dias).
    ]
  ]

  *Análise.* A ordem das mensagens é obrigatória: solicitação antes da validação,
  encaminhamento antes da resposta, resposta antes da decisão de vaga (P2-R1 a P2-R3). O
  ciclo de reavaliação é controlado por av_decide_open, que sempre oferece uma saída
  para o fluxo de atendimento; não há laço sem condição de término. T2/T3 encerram o
  processo do cidadão de forma adequada (aguardar nova janela), sem “sucesso” indevido.

  == Traces proibidos e justificativas

  #tabela("Traces proibidos e restrição violada.", table(
    columns: (1.4fr, 2fr, 1.2fr),
    stroke: (x, y) => (top: 0.6pt, bottom: if y == 0 { 0.6pt } else { 0pt }),
    inset: 5pt,
    align: left,
    table.header([*Trace proibido*], [*Restrição violada*], [*Evidência*]),
    [app_cache → app_notify → app_end sem app_quality], [P1-R2: publicação sem regras de qualidade; viola a precedência e a obrigatoriedade do controle de integridade.], [Não existe caminho no modelo; validador estrutural e testes não encontram sequência.],
    [app_decide_api(falha) → app_normalize], [A normalização só é possível com as duas coletas concluídas; “falha” deve levar ao adiamento.], [Fluxo padrão do gateway; teste de falha auditada (`test_p1_source_failure_is_audited`).],
    [Fluxo de mensagem entre cid_report e cid_view], [P1-R6: fluxo de mensagem dentro do mesmo pool; troca de mensagens pressupõe participantes distintos.], [Validador rejeita `MESSAGE_FLOW_SAME_PARTICIPANT` (fixture negativa).],
    [av_confirm sem av_forward/av_wait], [P2-R2: confirmação sem resposta da UBS; vaga não pode existir sem pedido.], [Transição invalidada no domínio e resposta 409 no protótipo.],
    [UBS confirma solicitação já recusada], [P2-R4/P2-R5: transições válidas são apenas solicitada→confirmada ou solicitada→recusada.], [Tabela de transições (`test_domain`) e teste de integração (`test_p2_refusal_path`).],
    [Confirmação com data no passado], [P2-R5: a data de comparecimento deve ser futura.], [Validação retorna 422 no protótipo.],
  ))

  == Análise estrutural

  #tabela("Análise estrutural dos dois processos.", table(
    columns: (auto, auto, auto, auto, auto, 1.4fr),
    stroke: (x, y) => (top: 0.6pt, bottom: if y == 0 { 0.6pt } else { 0pt }),
    inset: 5pt,
    align: left,
    table.header([*Processo*], [*Início*], [*Fins*], [*Inalcançáveis*], [*Sem fim*], [*Conclusão e bloqueios*]),
    [P1], [1], [3], [0], [0], [Split/join paralelos balanceados; toda ramificação converge ou termina; sem deadlock],
    [P2], [1], [4], [0], [0], [Ciclo de 7 dias com saída condicionada; toda decisão tem caminho de término; sem deadlock],
  ))

  A verificação estrutural foi executada pelo validador do gerador BPMN (schema,
  semântica, alcançabilidade e *round-trip*), sem erros. A leitura independente pelo
  `bpmn-moddle` 10.3.1 não emitiu avisos. Do ponto de vista comportamental, os testes de
  integração do protótipo exercitam os caminhos T1, T2, T3 e T4 do P2 e os caminhos de
  sucesso, falha de fonte e curadoria do P1, incluindo as restrições de transição
  proibidas. A conclusão é considerada *adequada*: os fins distinguem publicação
  concluída, adiamento, escalação, agendamento confirmado, recusa e decisão de adiar, sem
  confundir sucesso com exceção.

  == Limitações da validação

  Os modelos não utilizam eventos de fronteira nem temporizadores de cancelamento; por
  isso, uma espera indefinida (por exemplo, o cidadão que nunca envia a solicitação ou a
  UBS que não responde) não é modelada como exceção. A consequência é registrada como
  trabalho futuro: adicionar eventos de fronteira por tempo (SLA de resposta) e um
  subprocesso de expiração de solicitações. A validação atual cobre os caminhos previstos
  no escopo e as transições implementadas no protótipo.
