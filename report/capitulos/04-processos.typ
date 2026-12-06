#import "../template.typ": tabela, quadro

  #heading("Inventário e descrição dos processos")

  == Inventário

  O trabalho modela dois processos de negócio no mesmo domínio, conforme o mínimo de
  dois processos por integrante. Eles compartilham participantes (Cidadão, App, UBS),
  dados (unidades, campanhas, vacinas e registros vacinais) e eventos de negócio
  (reavaliação diária e notificações), formando um conjunto integrado e não um recorte
  desconexo.

  #tabela("Inventário dos processos selecionados.", table(
    columns: (auto, 1.2fr, 1.4fr, auto, 1.1fr, 1.1fr),
    stroke: (x, y) => (top: 0.6pt, bottom: if y == 0 { 0.6pt } else { 0pt }),
    inset: 5pt,
    align: left,
    table.header(
      [*ID*], [*Nome*], [*Objetivo*], [*Responsável*], [*Participantes*], [*Vínculos*],
    ),
    [P1],
    [Publicação de dados de saúde no Cidadão Digital],
    [Manter a base de unidades e campanhas exata, íntegra e disponível, com curadoria de exceções e notificação de campanhas ativas],
    [Equipe de dados e curadoria (App)],
    [Cidadão, App, SESA-ES, OpenStreetMap],
    [Alimenta P2 (unidades e campanhas); recebe reportes de cidadãos],
    [P2],
    [Acompanhamento vacinal mediado pelo app],
    [Detectar doses em atraso, mediar a solicitação de agendamento com a UBS e comunicar o desfecho],
    [App (automação e atendimento)],
    [Cidadão, App, UBS],
    [Consome dados publicados por P1; gera notificações e solicitações para a UBS],
  ))

  == P1 — Publicação de dados de saúde no Cidadão Digital

  === Descrição narrativa

  O processo começa com o ciclo de publicação disparado pela equipe de dados. Após um
  intervalo de 12 horas (evento de tempo), o backend coleta, em paralelo, as campanhas de
  vacinação na API da SESA-ES e as unidades de saúde no OpenStreetMap, por meio de
  mensagens trocadas entre pools distintos. As duas coletas são sincronizadas e o
  processo decide se as APIs responderam. Em caso de falha, o ciclo é adiado e a execução
  fica registrada; em caso de sucesso, os dados são normalizados e submetidos às regras de
  qualidade. Se os dados forem íntegros, o cache geoespacial e as camadas do mapa são
  atualizados e os cidadãos são notificados sobre campanhas ativas. Se houver violações,
  a exceção é encaminhada à curadoria humana, que também recebe os reportes de
  inconsistência enviados pelos próprios cidadãos. A publicação escalada encerra o ciclo
  com a exceção sob tratamento.

  === Início, entradas, saídas e resultado

  #tabela("P1 — eventos, entradas, saídas e resultado de negócio.", table(
    columns: (auto, 1fr),
    stroke: (x, y) => (top: 0.6pt, bottom: if y == 0 { 0.6pt } else { 0pt }),
    inset: 5pt,
    align: left,
    [*Condição de início*], [Ciclo de publicação iniciado pela equipe de dados; o cidadão inicia sua participação ao receber a notificação de campanha (evento de mensagem).],
    [*Entradas*], [Campanhas da SESA-ES; GeoJSON de unidades do OpenStreetMap; reportes de inconsistência dos cidadãos; configuração de falha simulada (demonstração).],
    [*Saídas*], [Unidades e campanhas publicadas; trilha de execução (ingestion_runs); itens de curadoria; notificações de campanha ativa.],
    [*Resultado de negócio*], [Base de saúde exata e atual disponível ao cidadão, com procedência, rastro e canal de correção.],
    [*Condições de encerramento*], [Dados publicados; ciclo adiado por falha de API; ou publicação escalada para curadoria.],
  ))

  === Regras, pré e pós-condições, exceções e alternativas

  *Regras de negócio:* R1 (procedência oficial), R2 (qualidade antes da publicação), R4
  (publicação controlada), R7 (rastreabilidade) e R8 (transparência da fonte). A
  condição `falhas.api == 0` decide o caminho após a coleta; a condição
  `regras.violadas == 0` decide a publicação.

  *Pré-condições:* existência de uma base inicial (mesmo vazia); APIs configuradas
  (simuladas por fixtures no protótipo); usuário de curadoria autenticado quando o ciclo
  é manual.

  *Pós-condições:* toda execução registrada com status e contadores; dados válidos
  disponíveis nas consultas públicas; itens inválidos na fila de curadoria; notificações
  criadas sem duplicidade para campanhas ativas.

  *Exceções e alternativas:* (i) API indisponível → “Adiar ciclo (falha de API)”, com
  execução marcada como falha e sem publicação daquela fonte; (ii) registros inválidos
  (fora da área de cobertura, sem nome, período invertido) → “Curadoria manual da
  exceção”; (iii) reporte de cidadão → mesma fila de curadoria, com retorno ao cidadão;
  (iv) campanha referenciando unidade inexistente → item de curadoria, campanha mantida
  sem unidade; (v) repetição do ciclo sem duplicar itens de curadoria ou notificações.

  === Atividades e decisões (App Cidadão Digital)

  #text(size: 9pt, table(
    columns: (auto, 1.6fr, auto, auto, 1.5fr, 1fr),
    stroke: (x, y) => (top: 0.5pt, bottom: if y == 0 { 0.5pt } else { 0pt }),
    inset: 4.5pt,
    align: left,
    table.header([*ID*], [*Atividade*], [*Tipo BPMN*], [*Raia*], [*Dados/documentos*], [*Apoio no sistema*]),
    [app_start], [Ciclo iniciado pela equipe de dados], [Evento de início], [Coleta], [—], [Painel da curadoria (botão “Disparar ciclo P1”)],
    [app_timer], [Aguardar 12h], [Evento de tempo], [Coleta], [Intervalo PT12H], [Orquestração do ciclo no backend],
    [app_split], [Coletar em paralelo], [Gateway paralelo], [Coleta], [—], [Paralelismo das fontes],
    [app_req_sesa], [Solicitar campanhas (API SESA-ES)], [Tarefa de envio], [Coleta], [Requisição GET], [Adaptador SESA (fixtures)],
    [app_resp_sesa], [Receber campanhas], [Tarefa de recebimento], [Coleta], [Payload de campanhas], [Adaptador SESA],
    [app_req_osm], [Solicitar unidades (OpenStreetMap)], [Tarefa de envio], [Coleta], [Consulta geoespacial], [Adaptador OSM (fixtures)],
    [app_resp_osm], [Receber GeoJSON], [Tarefa de recebimento], [Coleta], [FeatureCollection], [Adaptador OSM],
    [app_join], [Concluir coletas], [Gateway paralelo], [Coleta], [—], [Sincronização das fontes],
    [app_decide_api], [APIs responderam?], [Gateway exclusivo], [Curadoria], [Contador de falhas], [Status da execução],
    [app_retry], [Adiar ciclo (falha de API)], [Evento de fim], [Curadoria], [Erro registrado], [Execução marcada como falha],
    [app_normalize], [Normalizar e geocodificar], [Tarefa de serviço], [Curadoria], [Registros normalizados], [Normalizador do backend],
    [app_quality], [Regras de qualidade dos dados], [Tarefa de regra], [Curadoria], [Violações encontradas], [Validador de regras],
    [app_decide_quality], [Dados íntegros?], [Gateway exclusivo], [Curadoria], [Contagem de violações], [Resultado da validação],
    [app_manual], [Curadoria manual da exceção], [Tarefa manual], [Curadoria], [Item + descrição], [Fila de curadoria],
    [app_cache], [Atualizar cache e camadas do mapa], [Tarefa de serviço], [Publicação], [Base publicada], [Persistência e consultas públicas],
    [app_notify], [Notificar cidadãos (nova campanha)], [Tarefa de envio], [Publicação], [Campanha ativa], [Notificações no app],
    [app_end], [Dados publicados], [Evento de fim], [Publicação], [—], [—],
    [app_end_manual], [Publicação escalada], [Evento de fim], [Curadoria], [—], [Fila de curadoria],
  ))

  === Atividades e decisões (Cidadão)

  #text(size: 9pt, table(
    columns: (auto, 1.6fr, auto, 1.5fr, 1fr),
    stroke: (x, y) => (top: 0.5pt, bottom: if y == 0 { 0.5pt } else { 0pt }),
    inset: 4.5pt,
    align: left,
    table.header([*ID*], [*Atividade*], [*Tipo BPMN*], [*Dados/documentos*], [*Apoio no sistema*]),
    [cid_start], [Notificação de campanha recebida], [Evento de início (mensagem)], [Campanha publicada], [Notificação no app],
    [cid_view], [Consultar unidade ou campanha no app], [Tarefa de usuário], [Unidade/campanha], [Mapa, detalhe e campanhas],
    [cid_decide], [Dado divergente da realidade?], [Gateway exclusivo], [Percepção do cidadão], [Botão “Reportar inconsistência”],
    [cid_report], [Reportar inconsistência], [Tarefa de envio], [Descrição do problema], [Formulário de reporte],
    [cid_end_report], [Reporte enviado], [Evento de fim], [—], [Notificação à curadoria],
    [cid_end_ok], [Consulta concluída], [Evento de fim], [—], [—],
  ))

  == P2 — Acompanhamento vacinal mediado pelo app

  === Descrição narrativa

  A rota diária do aplicativo verifica a carteira dos cidadãos e identifica doses em
  atraso. Quando a dose está vencida, o cidadão é notificado e decide se agenda agora. A
  solicitação é enviada ao app, que valida a elegibilidade: se inválida, comunica a
  pendência; se válida, encaminha o pedido à UBS de referência. A UBS verifica a agenda e
  responde. Havendo vaga, o app notifica a confirmação com data e local; não havendo, o
  cidadão é informado do motivo e pode aguardar nova janela. Se a dose não estiver
  atrasada, o processo reavalia em sete dias (evento de tempo), formando o ciclo de
  monitoramento.

  === Início, entradas, saídas e resultado

  #tabela("P2 — eventos, entradas, saídas e resultado de negócio.", table(
    columns: (auto, 1fr),
    stroke: (x, y) => (top: 0.6pt, bottom: if y == 0 { 0.6pt } else { 0pt }),
    inset: 5pt,
    align: left,
    [*Condição de início*], [Rota diária de verificação no app (início); o cidadão inicia sua participação ao receber o lembrete (evento de mensagem)],
    [*Entradas*], [Carteira vacinal, janela de doses, unidades publicadas, solicitação do cidadão e resposta da UBS],
    [*Saídas*], [Notificação de atraso, solicitação registrada, confirmação (data/local) ou recusa (motivo)],
    [*Resultado de negócio*], [Dose regularizada ou cidadão reorientado com informação clara sobre o próximo passo],
    [*Condições de encerramento*], [Dose aplicada/agendada; solicitação inválida comunicada; recusa comunicada; decisão de adiar],
  ))

  === Regras, pré e pós-condições, exceções e alternativas

  *Regras de negócio:* R5 (agendamento mediado), R7 (rastreabilidade), além das regras de
  elegibilidade da dose (não aplicada, atrasada ou pendente) e de unicidade de
  solicitação aberta por registro. A confirmação exige data futura; a recusa exige
  motivo; transições inválidas são bloqueadas.

  *Pré-condições:* cidadão autenticado com registro vacinal; unidade publicada; UBS
  vinculada ao perfil que responde.

  *Pós-condições:* solicitação em estado consistente (solicitada, confirmada ou
  recusada); notificação ao cidadão; histórico do estado na agenda.

  *Exceções e alternativas:* (i) solicitação inválida → “Comunicar pendência”; (ii) sem
  vaga → “Notificar recusa” com motivo; (iii) cidadão decide depois → “Decidir depois”;
  (iv) dose não atrasada → reavaliar em 7 dias; (v) data de confirmação no passado ou
  transição duplicada → resposta de erro (422/409) sem alterar o estado.

  === Atividades e decisões (App Cidadão Digital)

  #text(size: 9pt, table(
    columns: (auto, 1.6fr, auto, auto, 1.5fr, 1fr),
    stroke: (x, y) => (top: 0.5pt, bottom: if y == 0 { 0.5pt } else { 0pt }),
    inset: 4.5pt,
    align: left,
    table.header([*ID*], [*Atividade*], [*Tipo BPMN*], [*Raia*], [*Dados/documentos*], [*Apoio no sistema*]),
    [av_start], [Rota diária de verificação], [Evento de início], [Automação], [Agenda diária], [Worker (APScheduler)],
    [av_detect], [Detectar dose em atraso], [Tarefa de serviço], [Automação], [Carteira + data prevista], [Regras de status da dose],
    [av_decide_open], [Dose atrasada?], [Gateway exclusivo], [Automação], [Status calculado], [—],
    [av_timer], [Reavaliar em 7 dias], [Evento de tempo], [Automação], [Intervalo P7D], [Ciclo do worker],
    [av_notify], [Notificar cidadão], [Tarefa de envio], [Automação], [Dose em atraso], [Notificação “dose em atraso”],
    [av_recv], [Receber solicitação], [Tarefa de recebimento], [Atendimento], [Solicitação de agendamento], [POST /api/me/appointments],
    [av_validate], [Validar elegibilidade], [Tarefa de regra], [Atendimento], [Dose, unidade, duplicidade], [Validação no backend],
    [av_decide_valid], [Solicitação válida?], [Gateway exclusivo], [Atendimento], [Resultado da validação], [—],
    [av_invalid], [Comunicar pendência], [Evento de fim], [Atendimento], [Motivo da recusa], [Notificação ao cidadão],
    [av_forward], [Encaminhar à UBS], [Tarefa de envio], [Atendimento], [Pedido de vaga], [Notificação/fila da UBS],
    [av_wait], [Receber resposta da UBS], [Tarefa de recebimento], [Atendimento], [Confirmação ou recusa], [Ação da UBS],
    [av_route], [Há vaga?], [Gateway exclusivo], [Atendimento], [Resposta], [—],
    [av_confirm], [Notificar confirmação], [Evento de fim], [Atendimento], [Data e local], [Notificação “agendamento confirmado”],
    [av_reject], [Notificar recusa], [Evento de fim], [Atendimento], [Motivo], [Notificação “sem vaga”],
  ))

  === Atividades e decisões (Cidadão)

  #text(size: 9pt, table(
    columns: (auto, 1.6fr, auto, 1.5fr, 1fr),
    stroke: (x, y) => (top: 0.5pt, bottom: if y == 0 { 0.5pt } else { 0pt }),
    inset: 4.5pt,
    align: left,
    table.header([*ID*], [*Atividade*], [*Tipo BPMN*], [*Dados/documentos*], [*Apoio no sistema*]),
    [cv_start], [Lembrete de dose recebido], [Evento de início (mensagem)], [Notificação], [Alertas],
    [cv_view], [Conferir doses em aberto], [Tarefa de usuário], [Carteira vacinal], [Carteira vacinal],
    [cv_decide], [Agendar agora?], [Gateway exclusivo], [Decisão do cidadão], [Botão “Solicitar agendamento”],
    [cv_request], [Enviar solicitação], [Tarefa de envio], [Dose + unidade], [Modal de solicitação],
    [cv_wait], [Aguardar resposta da UBS], [Tarefa de recebimento], [Resposta da UBS], [Agenda/Alertas],
    [cv_decide2], [Vaga obtida?], [Gateway exclusivo], [Resposta], [—],
    [cv_go], [Comparecer à UBS], [Tarefa de usuário], [Data e local], [Agenda],
    [cv_end_ok], [Dose agendada], [Evento de fim], [—], [Carteira/Agenda],
    [cv_end_defer], [Decidir depois], [Evento de fim], [—], [—],
    [cv_end_wait], [Aguardar nova janela], [Evento de fim], [Motivo da recusa], [Alertas],
  ))

  === Funcionalidades e telas de suporte

  P1 é operado pelo painel da curadoria, pela fila de curadoria e pela tabela de unidades;
  no lado do cidadão, aparece no mapa, no detalhe da unidade (reporte), nas campanhas e
  nos alertas. P2 é operado pela carteira vacinal, pelo modal de solicitação, pela agenda,
  pelos alertas e pela fila da UBS, com os modais de confirmação e recusa. O catálogo
  completo, com perfil, atividade apoiada, dados de entrada, ações e resultados, está na
  seção 7.

  == Integração entre os processos

  P1 e P2 compartilham o mesmo domínio e se alimentam mutuamente. P1 publica as unidades
  usadas como destino do agendamento em P2 e notifica campanhas ativas que motivam a
  consulta do cidadão; P2 produz solicitações que dependem da base publicada e gera
  notificações no mesmo canal. Os reportes de inconsistência de P1 podem retirar de
  circulação uma unidade usada por P2. Ambos compartilham os participantes Cidadão e App
  e os dados de unidades, vacinas e notificações — o que atende ao requisito de
  integração coerente entre os processos, em vez de um conjunto desconexo.
