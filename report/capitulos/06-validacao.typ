#import "../template.typ": tabela

#heading("Validação dos modelos")

  == Método

  A validação combina três camadas: *estrutural* (um início por processo, fins
  alcançáveis, ausência de atividades inalcançáveis ou sem saída, gateways consistentes,
  DI completo), *comportamental por traces* (sequências observáveis válidas e proibidas)
  e *conformidade* (testes automatizados que exercitam as mesmas decisões). Em
  ramificações paralelas, diferentes ordenações representam execuções válidas; os traces
  usam os identificadores do diagrama e marcam concorrência com ⇄.

  == Regras verificáveis

  #text(size: 9pt, table(
    columns: (auto, 1.6fr, auto),
    stroke: (x, y) => (top: 0.5pt, bottom: if y == 0 { 0.5pt } else { 0pt }),
    inset: 4.5pt,
    align: left,
    table.header([*P1*], [*Descrição*], [*Tipo*]),
    [P1-R1], [A normalização só ocorre após a sincronização das duas coletas.], [Precedência],
    [P1-R2], [A publicação exige a decisão “íntegros”, nunca após “exceção”.], [Precedência],
    [P1-R3], [As coletas SESA-ES e OSM são simultâneas; qualquer intercalação é válida.], [Simultaneidade],
    [P1-R4], [Cada gateway exclusivo percorre um caminho, com fluxo padrão para totalidade.], [Exclusividade],
  ))

  #text(size: 9pt, table(
    columns: (auto, 1.6fr, auto),
    stroke: (x, y) => (top: 0.5pt, bottom: if y == 0 { 0.5pt } else { 0pt }),
    inset: 4.5pt,
    align: left,
    table.header([*P2*], [*Descrição*], [*Tipo*]),
    [P2-R1], [O encaminhamento só ocorre após validação com “válida”.], [Precedência],
    [P2-R2], [A confirmação só ocorre após a resposta da UBS e a decisão “há vaga”.], [Precedência],
    [P2-R3], [As decisões de atraso, elegibilidade e vaga são exclusivas, com fluxo padrão.], [Exclusividade],
    [P2-R4], [Confirmação exige data futura; recusa exige motivo; transições inválidas são bloqueadas.], [Obrigatoriedade],
  ))

  == Traces válidos — P1

  *T1 — caminho feliz.* app_start → app_timer → app_split → ⇄ (app_req_sesa →
  app_resp_sesa) e (app_req_osm → app_resp_osm) ⇄ → app_join → app_decide_api(ok) →
  app_normalize → app_quality → app_decide_quality(íntegros) → app_cache →
  app_notify → app_end. Mensagens: mf_req_sesa, mf_resp_sesa, mf_req_osm, mf_resp_osm e
  mf_notify. Cidadão: cid_start → cid_view → cid_decide(não) → cid_end_ok.

  *T2 — falha de fonte.* app_start → app_timer → app_split → ⇄ coletas ⇄ → app_join →
  app_decide_api(falha) → app_retry. Não há publicação nem notificação; a execução é
  registrada como falha.

  *T3 — exceção de qualidade.* app_start → … → app_decide_api(ok) → app_normalize →
  app_quality → app_decide_quality(exceção) → app_manual → app_end_manual, com item
  na fila de curadoria.

  *T4 — reporte do cidadão.* cid_start → cid_view → cid_decide(sim) → cid_report →
  cid_end_report, com mf_report para app_manual. O app pode estar em qualquer ponto do
  T1 ou já encerrado; a curadoria trata, registra e notifica o cidadão.

  == Traces válidos — P2

  *T1 — agendamento confirmado.* av_start → av_detect → av_decide_open(sim) →
  av_notify → (mv_lembrete) cv_start → cv_view → cv_decide(sim) → cv_request →
  (mv_solicitacao) av_recv → av_validate → av_decide_valid(válida) → av_forward →
  (mv_encaminhamento) UBS → (mv_resposta) av_wait → av_route(sim) → av_confirm →
  (mv_confirmado) cv_wait → cv_decide2(confirmada) → cv_go → cv_end_ok.

  *T2 — sem vaga.* av_start → … → av_route(não) → av_reject → (mv_recusa) cv_wait →
  cv_decide2(sem vaga) → cv_end_wait. O motivo é registrado e notificado.

  *T3 — solicitação inválida.* av_start → … → av_decide_valid(inválida) → av_invalid →
  (mv_pendencia) cv_wait → cv_decide2(sem vaga) → cv_end_wait.

  *T4 — adiamento e ciclo.* cv_start → cv_view → cv_decide(não) → cv_end_defer; no
  app, av_decide_open(não) → av_timer → av_detect (nova iteração de 7 dias).

  == Traces proibidos e análise estrutural

  #text(size: 9pt, table(
    columns: (1.4fr, 2fr, 1.1fr),
    stroke: (x, y) => (top: 0.5pt, bottom: if y == 0 { 0.5pt } else { 0pt }),
    inset: 4.5pt,
    align: left,
    table.header([*Trace proibido*], [*Restrição violada*], [*Evidência*]),
    [Publicar e notificar sem app_quality], [P1-R2: publicação sem regras de qualidade.], [Modelo e validador não oferecem esse caminho],
    [Mensagem entre elementos do mesmo pool], [P1-R4: mensagens pressupõem participantes distintos.], [Validador rejeita MESSAGE_FLOW_SAME_PARTICIPANT],
    [Confirmar sem solicitação/encaminhamento], [P2-R1/R2: vaga não existe sem pedido e resposta.], [Transição inválida (409) no protótipo],
    [Confirmação com data passada ou transição repetida], [P2-R4: data futura e transições únicas.], [422/409 nos testes automatizados],
  ))

  #tabela("Análise estrutural dos processos.", table(
    columns: (auto, auto, auto, auto, auto, 1.3fr),
    stroke: (x, y) => (top: 0.6pt, bottom: if y == 0 { 0.6pt } else { 0pt }),
    inset: 5pt,
    align: left,
    table.header([*Proc.*], [*Início*], [*Fins*], [*Inalcanç.*], [*Sem fim*], [*Conclusão*]),
    [P1], [1], [3], [0], [0], [Split/join balanceados; toda ramificação converge ou termina; sem deadlock],
    [P2], [1], [4], [0], [0], [Ciclo de 7 dias com saída condicionada; toda decisão termina; sem deadlock],
  ))

  O validador do gerador BPMN (schema, semântica, alcançabilidade e *round-trip*) não
  encontrou erros; o `bpmn-moddle` 10.3.1 não emitiu avisos. Os testes de integração
  exercitam os caminhos T1–T4 do P2 e os caminhos de sucesso, falha de fonte e curadoria
  do P1, incluindo as transições proibidas. A conclusão é *adequada*: os fins distinguem
  publicação, adiamento, escalação, agendamento, recusa e decisão de adiar, sem confundir
  sucesso com exceção.
