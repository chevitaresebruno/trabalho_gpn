#import "../template.typ": figura, tabela

  #heading("Apêndices", numbering: none)

  #heading("Apêndice A — Telas complementares", level: 2, numbering: none)

  #figura(
    "img/app/01-login.png",
    "Tela de autenticação com seleção de contas demonstrativas.",
    width: 90%,
  )

  #figura(
    "img/app/02-home.png",
    "Painel inicial do cidadão com alerta de atraso, indicadores e atalhos.",
    width: 90%,
  )

  #heading("Apêndice B — Endpoints do protótipo", level: 2, numbering: none)

  #text(size: 8.5pt, table(
    columns: (auto, 1.6fr, auto, 1.8fr),
    stroke: (x, y) => (top: 0.5pt, bottom: if y == 0 { 0.5pt } else { 0pt }),
    inset: 4.5pt,
    align: left,
    table.header([*Método*], [*Caminho*], [*Perfil*], [*Descrição*]),
    [POST], [/api/auth/login], [público], [Autenticação e emissão de JWT],
    [GET], [/api/auth/me], [autenticado], [Perfil do usuário autenticado],
    [GET], [/api/units], [público], [Lista unidades publicadas],
    [GET], [/api/units/{id}], [público], [Detalhe da unidade publicada],
    [GET], [/api/campaigns], [público], [Lista campanhas com status],
    [GET], [/api/campaigns/{id}], [público], [Detalhe da campanha],
    [GET], [/api/me/records], [cidadão], [Carteira vacinal com status e atraso],
    [POST], [/api/me/appointments], [cidadão], [Solicita agendamento],
    [GET], [/api/me/appointments], [cidadão], [Lista solicitações do cidadão],
    [GET], [/api/me/notifications], [autenticado], [Lista notificações],
    [POST], [/api/me/notifications/{id}/read], [autenticado], [Marca como lida],
    [POST], [/api/me/issues], [cidadão], [Reporta inconsistência],
    [GET], [/api/me/issues], [cidadão], [Lista reportes do cidadão],
    [GET], [/api/ubs/requests], [UBS], [Fila de solicitações da unidade],
    [POST], [/api/ubs/requests/{id}/confirm], [UBS], [Confirma data/hora],
    [POST], [/api/ubs/requests/{id}/refuse], [UBS], [Registra recusa com motivo],
    [GET], [/api/staff/overview], [curadoria], [Indicadores do painel],
    [POST], [/api/staff/sync], [curadoria], [Dispara o ciclo P1],
    [GET], [/api/staff/ingestion-runs], [curadoria], [Histórico de execuções],
    [GET], [/api/staff/issues], [curadoria], [Fila de curadoria],
    [POST], [/api/staff/issues/{id}/resolve], [curadoria], [Resolve item com nota],
    [GET], [/api/staff/units], [curadoria], [Lista todas as unidades],
    [PATCH], [/api/staff/units/{id}/publish], [curadoria], [Publica/despublica unidade],
    [POST], [/api/staff/run-daily-route], [curadoria], [Executa a rota diária do P2],
    [GET], [/api/healthz], [público], [Healthcheck],
  ))

  #heading("Apêndice C — Evidências de validação e testes", level: 2, numbering: none)

  #tabela("Evidências de validação técnica do trabalho.", table(
    columns: (1.4fr, 2fr, auto),
    stroke: (x, y) => (top: 0.6pt, bottom: if y == 0 { 0.6pt } else { 0pt }),
    inset: 5pt,
    align: left,
    table.header([*Verificação*], [*O que cobre*], [*Resultado*]),
    [Validador BPMN (estrutural)], [Schema, semântica, DI, alcançabilidade, round-trip dos dois .bpmn], [Sem erros],
    [bpmn-moddle 10.3.1], [Leitura independente dos arquivos BPMN gerados], [0 avisos],
    [Renderização bpmn.io], [Exportação das imagens usadas no relatório], [OK],
    [Pytest — unitários], [Regras de dose, janelas de campanha, transições e regras de ingestão (19 testes)], [Aprovado],
    [Pytest — integração], [P1 (sucesso, falha de fonte, curadoria), P2 (confirmação, recusa), reporte e retorno (7 testes)], [Aprovado],
    [Builds Docker], [Backend multistage (uv), frontend multistage (node + nginx)], [Aprovado],
  ))
