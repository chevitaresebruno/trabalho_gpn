#import "../template.typ": figura, tabela
#import "../dados/historias.typ": historias

#heading("Rastreabilidade e arquitetura conceitual")

  == Matriz de rastreabilidade

  A matriz liga cada história aos processos/atividades BPMN, às telas e aos endpoints.

  #text(size: 8.5pt, table(
    columns: (1.3cm, 1fr, 1.6fr),
    stroke: (x, y) => (top: 0.5pt, bottom: if y == 0 { 0.5pt } else { 0pt }),
    inset: 4.5pt,
    align: left,
    table.header([*US*], [*História*], [*Processo / atividades BPMN*]),
    ..historias.map(h => (h.id, h.titulo, h.processo + " — " + h.atividades.join("; "))).flatten(),
  ))

  #text(size: 8.5pt, table(
    columns: (1.3cm, 1fr, 1.5fr),
    stroke: (x, y) => (top: 0.5pt, bottom: if y == 0 { 0.5pt } else { 0pt }),
    inset: 4.5pt,
    align: left,
    table.header([*US*], [*Telas*], [*Endpoints*]),
    ..historias.map(h => (h.id, h.telas.join("; "), h.endpoints.join("; "))).flatten(),
  ))

  == Visão conceitual da arquitetura

  #figura(
    "img/arquitetura.svg",
    "Arquitetura conceitual do módulo Saúde (cliente, borda, aplicação, dados e integrações).",
  )

  O cliente (SPA) acessa a borda (nginx), que encaminha `/api` à aplicação (API e
  worker); os dados ficam em PostgreSQL em rede interna, e as fontes externas são
  simuladas por fixtures com o mesmo contrato das APIs oficiais.

  #text(size: 9pt, table(
    columns: (auto, 1.6fr, 1.2fr),
    stroke: (x, y) => (top: 0.5pt, bottom: if y == 0 { 0.5pt } else { 0pt }),
    inset: 4.5pt,
    align: left,
    table.header([*Módulo*], [*Responsabilidades*], [*Dados/integrações*]),
    [Autenticação], [Login, JWT e RBAC por perfil], [Usuários e vínculo com UBS],
    [Catálogo público], [Unidades publicadas, campanhas e detalhes], [Unidades, campanhas],
    [Carteira vacinal], [Registros, status e dias de atraso], [Registros e agendamentos],
    [Agendamentos], [Solicitação, fila da UBS, respostas e notificações], [Solicitações, notificações],
    [Curadoria], [Fila, resolução, publicação/despublicação e reportes], [Issues, unidades, execuções],
    [Ingestão], [Coleta, normalização, qualidade e auditoria], [Fixtures/APIs, ingestion_runs],
    [Notificações], [Criação, leitura e contador por usuário], [Notificações],
  ))

  == Dados principais e integrações

  #text(size: 9pt, table(
    columns: (auto, 1.5fr, 1.2fr),
    stroke: (x, y) => (top: 0.5pt, bottom: if y == 0 { 0.5pt } else { 0pt }),
    inset: 4.5pt,
    align: left,
    table.header([*Entidade*], [*Descrição*], [*Campos-chave*]),
    [users], [Perfis e vínculo com UBS], [e-mail, hash, perfil, ubs_id],
    [health_units], [Unidades publicadas/ocultas], [nome, tipo, coordenadas, publicado, fonte, sync],
    [campaigns], [Campanhas], [vacina, público, período, unidade, fonte],
    [vaccination_records], [Carteira], [cidadão, vacina, dose, prevista, aplicada],
    [appointment_requests], [Solicitações], [registro, unidade, status, data, motivo],
    [notifications], [Alertas], [usuário, tipo, payload, leitura],
    [data_issues], [Curadoria], [origem, descrição, status, resolução],
    [ingestion_runs], [Auditoria do P1], [fonte, status, contadores, erro],
  ))

  #text(size: 9pt, table(
    columns: (auto, 1.3fr, 1.2fr, 1fr),
    stroke: (x, y) => (top: 0.5pt, bottom: if y == 0 { 0.5pt } else { 0pt }),
    inset: 4.5pt,
    align: left,
    table.header([*Fonte*], [*Uso*], [*Formato*], [*Situação*]),
    [SESA-ES], [Campanhas de vacinação], [JSON (fixture)], [Simulada; adaptador isolado],
    [OpenStreetMap], [Unidades e coordenadas], [GeoJSON], [Simulada; FeatureCollection],
    [UBS], [Confirmação/recusa], [Ação no app], [Implementada no protótipo],
    [Regulação do SUS], [Vagas transacionais], [—], [Fora de escopo: sem API pública],
  ))

  == Consistência ponta a ponta

  A cadeia é verificável em todo o percurso: o modelo de negócio define a proposta de
  valor, que se desdobra em histórias com critérios; cada história aponta atividades BPMN
  implementadas por telas e endpoints, exercitadas por testes que cobrem também caminhos
  proibidos. Não há história sem processo, processo sem tela ou tela sem requisito.
