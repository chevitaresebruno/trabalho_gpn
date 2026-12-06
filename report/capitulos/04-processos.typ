#import "../template.typ": tabela

#heading("Inventário e descrição dos processos")

  == Inventário

  Dois processos de negócio no mesmo domínio, compartilhando participantes (Cidadão,
  App, UBS), dados (unidades, campanhas, vacinas, registros) e eventos de negócio.

  #tabela("Inventário dos processos selecionados.", text(size: 8.5pt, table(
    columns: (0.9cm, 3.0cm, 4.4cm, 2.8cm, 2.5cm, 2.2cm),
    stroke: (x, y) => (top: 0.6pt, bottom: if y == 0 { 0.6pt } else { 0pt }),
    inset: 4.5pt,
    align: left,
    table.header([*ID*], [*Nome*], [*Objetivo*], [*Responsável*], [*Participantes*], [*Vínculos*]),
    [P1], [Publicação de dados de saúde no Cidadão Digital], [Manter a base de unidades e campanhas íntegra e disponível, com curadoria e notificação], [Equipe de dados e curadoria (App)], [Cidadão, App, SESA-ES, OpenStreetMap], [Alimenta P2; recebe reportes de cidadãos],
    [P2], [Acompanhamento vacinal mediado pelo app], [Detectar atraso, mediar a solicitação com a UBS e comunicar o desfecho], [App (automação e atendimento)], [Cidadão, App, UBS], [Consome dados de P1; gera solicitações e notificações],
  )))

  == P1 — Publicação de dados de saúde no Cidadão Digital

  === Descrição, início e resultado

  O ciclo é disparado pela equipe de dados. Após 12 horas, o backend coleta em paralelo
  campanhas na SESA-ES e unidades no OpenStreetMap (mensagens entre pools), sincroniza,
  decide se as APIs responderam, normaliza e aplica regras de qualidade. Dados íntegros
  atualizam o cache e geram notificações; violações vão à curadoria, que também recebe
  reportes dos cidadãos. A publicação escalada encerra o ciclo com a exceção sob
  tratamento.

  #tabela("P1 — eventos, entradas, saídas e resultado de negócio.", table(
    columns: (auto, 1fr),
    stroke: (x, y) => (top: 0.6pt, bottom: if y == 0 { 0.6pt } else { 0pt }),
    inset: 5pt,
    align: left,
    [*Início*], [Ciclo iniciado pela equipe de dados; o cidadão entra ao receber a notificação (evento de mensagem)],
    [*Entradas*], [Campanhas da SESA-ES; GeoJSON do OpenStreetMap; reportes de inconsistência; falha simulada (demo)],
    [*Saídas*], [Unidades e campanhas publicadas; execuções auditadas; itens de curadoria; notificações],
    [*Resultado*], [Base de saúde exata e atual, com procedência, rastro e canal de correção],
    [*Encerramento*], [Dados publicados, ciclo adiado por falha de API ou publicação escalada],
  ))

  === Regras, exceções e alternativas

  Valem R1, R2, R4, R7 e R8; as condições `falhas.api == 0` e `regras.violadas == 0`
  decidem os caminhos. Exceções: API indisponível adia o ciclo (execução marcada como
  falha, sem publicação daquela fonte); registros inválidos e reportes de cidadãos vão à
  curadoria; campanha com unidade inexistente vira item de curadoria; ciclos repetidos
  não duplicam itens nem notificações. Toda execução fica registrada com status e
  contadores; dados válidos ficam disponíveis nas consultas e os inválidos, na fila.

  === Atividades e decisões (App Cidadão Digital)

  #text(size: 8.5pt, table(
    columns: (2.6cm, 3.7cm, 2.0cm, 1.5cm, 3.3cm, 2.7cm),
    stroke: (x, y) => (top: 0.5pt, bottom: if y == 0 { 0.5pt } else { 0pt }),
    inset: 4.5pt,
    align: left,
    table.header([*ID*], [*Atividade*], [*Tipo BPMN*], [*Raia*], [*Dados/documentos*], [*Apoio no sistema*]),
    [app_start], [Ciclo iniciado pela equipe de dados], [Evento de início], [Coleta], [—], [Painel da curadoria],
    [app_timer], [Aguardar 12h], [Evento de tempo], [Coleta], [PT12H], [Orquestração do ciclo],
    [app_split], [Coletar em paralelo], [Gateway paralelo], [Coleta], [—], [Paralelismo das fontes],
    [app_req_sesa], [Solicitar campanhas (SESA-ES)], [Tarefa de envio], [Coleta], [Requisição GET], [Adaptador SESA],
    [app_resp_sesa], [Receber campanhas], [Tarefa de recebimento], [Coleta], [Payload de campanhas], [Adaptador SESA],
    [app_req_osm], [Solicitar unidades (OSM)], [Tarefa de envio], [Coleta], [Consulta geoespacial], [Adaptador OSM],
    [app_resp_osm], [Receber GeoJSON], [Tarefa de recebimento], [Coleta], [FeatureCollection], [Adaptador OSM],
    [app_join], [Concluir coletas], [Gateway paralelo], [Coleta], [—], [Sincronização],
    [app_decide_api], [APIs responderam?], [Gateway exclusivo], [Curadoria], [Contador de falhas], [Status da execução],
    [app_retry], [Adiar ciclo (falha de API)], [Evento de fim], [Curadoria], [Erro registrado], [Execução como falha],
    [app_normalize], [Normalizar e geocodificar], [Tarefa de serviço], [Curadoria], [Registros normalizados], [Normalizador],
    [app_quality], [Regras de qualidade dos dados], [Tarefa de regra], [Curadoria], [Violações], [Validador de regras],
    [app_decide_quality], [Dados íntegros?], [Gateway exclusivo], [Curadoria], [Contagem], [Resultado da validação],
    [app_manual], [Curadoria manual da exceção], [Tarefa manual], [Curadoria], [Item + descrição], [Fila de curadoria],
    [app_cache], [Atualizar cache e camadas do mapa], [Tarefa de serviço], [Publicação], [Base publicada], [Persistência e consultas],
    [app_notify], [Notificar cidadãos (nova campanha)], [Tarefa de envio], [Publicação], [Campanha ativa], [Notificações],
    [app_end], [Dados publicados], [Evento de fim], [Publicação], [—], [—],
    [app_end_manual], [Publicação escalada], [Evento de fim], [Curadoria], [—], [Fila de curadoria],
  ))

  === Atividades e decisões (Cidadão)

  #text(size: 8.5pt, table(
    columns: (2.6cm, 4.2cm, 2.0cm, 3.9cm, 3.1cm),
    stroke: (x, y) => (top: 0.5pt, bottom: if y == 0 { 0.5pt } else { 0pt }),
    inset: 4.5pt,
    align: left,
    table.header([*ID*], [*Atividade*], [*Tipo BPMN*], [*Dados/documentos*], [*Apoio no sistema*]),
    [cid_start], [Notificação de campanha recebida], [Evento de início (mensagem)], [Campanha publicada], [Notificação],
    [cid_view], [Consultar unidade ou campanha], [Tarefa de usuário], [Unidade/campanha], [Mapa, detalhe, campanhas],
    [cid_decide], [Dado divergente da realidade?], [Gateway exclusivo], [Percepção do cidadão], [Botão de reporte],
    [cid_report], [Reportar inconsistência], [Tarefa de envio], [Descrição], [Formulário],
    [cid_end_report], [Reporte enviado], [Evento de fim], [—], [Notificação à curadoria],
    [cid_end_ok], [Consulta concluída], [Evento de fim], [—], [—],
  ))

  == P2 — Acompanhamento vacinal mediado pelo app

  === Descrição, início e resultado

  A rota diária verifica a carteira e detecta doses em atraso. O cidadão é notificado e
  decide agendar; o app valida a elegibilidade, encaminha à UBS e aguarda a resposta.
  Havendo vaga, notifica confirmação com data/local; não havendo, informa o motivo. Se a
  dose não está atrasada, reavalia em sete dias, formando o ciclo de monitoramento.

  #tabela("P2 — eventos, entradas, saídas e resultado de negócio.", table(
    columns: (auto, 1fr),
    stroke: (x, y) => (top: 0.6pt, bottom: if y == 0 { 0.6pt } else { 0pt }),
    inset: 5pt,
    align: left,
    [*Início*], [Rota diária no app; o cidadão entra ao receber o lembrete (evento de mensagem)],
    [*Entradas*], [Carteira vacinal, janela de doses, unidades publicadas, solicitação e resposta da UBS],
    [*Saídas*], [Notificação de atraso; solicitação registrada; confirmação com data/local ou recusa com motivo],
    [*Resultado*], [Dose regularizada ou cidadão reorientado],
    [*Encerramento*], [Dose agendada, pendência comunicada, recusa comunicada ou decisão de adiar],
  ))

  === Regras, exceções e alternativas

  Valem R5 e R7, além da elegibilidade (dose não aplicada, atrasada/pendente e sem
  solicitação aberta) e da unicidade de solicitação por registro. A confirmação exige
  data futura; a recusa, motivo; transições inválidas retornam 409/422. Alternativas:
  solicitação inválida comunica pendência; sem vaga notifica recusa; o cidadão pode
  decidir depois; dose em dia reavalia em 7 dias.

  === Atividades e decisões (App Cidadão Digital)

  #text(size: 8.5pt, table(
    columns: (2.6cm, 3.7cm, 2.0cm, 1.5cm, 3.3cm, 2.7cm),
    stroke: (x, y) => (top: 0.5pt, bottom: if y == 0 { 0.5pt } else { 0pt }),
    inset: 4.5pt,
    align: left,
    table.header([*ID*], [*Atividade*], [*Tipo BPMN*], [*Raia*], [*Dados/documentos*], [*Apoio no sistema*]),
    [av_start], [Rota diária de verificação], [Evento de início], [Automação], [Agenda diária], [Worker (APScheduler)],
    [av_detect], [Detectar dose em atraso], [Tarefa de serviço], [Automação], [Carteira + data prevista], [Regras de status],
    [av_decide_open], [Dose atrasada?], [Gateway exclusivo], [Automação], [Status], [—],
    [av_timer], [Reavaliar em 7 dias], [Evento de tempo], [Automação], [P7D], [Ciclo do worker],
    [av_notify], [Notificar cidadão], [Tarefa de envio], [Automação], [Dose em atraso], [Notificação],
    [av_recv], [Receber solicitação], [Tarefa de recebimento], [Atendimento], [Solicitação], [POST de agendamento],
    [av_validate], [Validar elegibilidade], [Tarefa de regra], [Atendimento], [Dose, unidade, duplicidade], [Validação],
    [av_decide_valid], [Solicitação válida?], [Gateway exclusivo], [Atendimento], [Resultado], [—],
    [av_invalid], [Comunicar pendência], [Evento de fim], [Atendimento], [Motivo], [Notificação],
    [av_forward], [Encaminhar à UBS], [Tarefa de envio], [Atendimento], [Pedido de vaga], [Fila da UBS],
    [av_wait], [Receber resposta da UBS], [Tarefa de recebimento], [Atendimento], [Confirmação/recusa], [Ação da UBS],
    [av_route], [Há vaga?], [Gateway exclusivo], [Atendimento], [Resposta], [—],
    [av_confirm], [Notificar confirmação], [Evento de fim], [Atendimento], [Data e local], [Notificação],
    [av_reject], [Notificar recusa], [Evento de fim], [Atendimento], [Motivo], [Notificação],
  ))

  === Atividades e decisões (Cidadão)

  #text(size: 8.5pt, table(
    columns: (2.6cm, 4.2cm, 2.0cm, 3.9cm, 3.1cm),
    stroke: (x, y) => (top: 0.5pt, bottom: if y == 0 { 0.5pt } else { 0pt }),
    inset: 4.5pt,
    align: left,
    table.header([*ID*], [*Atividade*], [*Tipo BPMN*], [*Dados/documentos*], [*Apoio no sistema*]),
    [cv_start], [Lembrete de dose recebido], [Evento de início (mensagem)], [Notificação], [Alertas],
    [cv_view], [Conferir doses em aberto], [Tarefa de usuário], [Carteira], [Carteira vacinal],
    [cv_decide], [Agendar agora?], [Gateway exclusivo], [Decisão], [Botão de solicitação],
    [cv_request], [Enviar solicitação], [Tarefa de envio], [Dose + unidade], [Modal de solicitação],
    [cv_wait], [Aguardar resposta da UBS], [Tarefa de recebimento], [Resposta], [Agenda/Alertas],
    [cv_decide2], [Vaga obtida?], [Gateway exclusivo], [Resposta], [—],
    [cv_go], [Comparecer à UBS], [Tarefa de usuário], [Data e local], [Agenda],
    [cv_end_ok], [Dose agendada], [Evento de fim], [—], [Carteira/Agenda],
    [cv_end_defer], [Decidir depois], [Evento de fim], [—], [—],
    [cv_end_wait], [Aguardar nova janela], [Evento de fim], [Motivo], [Alertas],
  ))

  == Integração entre os processos

  P1 publica unidades e campanhas que alimentam a consulta e o agendamento do P2; os
  reportes de P2→P1 podem despublicar unidades; ambos compartilham Cidadão, App, dados de
  vacinas/unidades e o canal de notificações. O evento “campanha ativa publicada” conecta
  os dois processos, e a reavaliação diária mantém o monitoramento do P2.
