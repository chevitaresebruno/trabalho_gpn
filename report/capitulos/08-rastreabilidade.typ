#import "../template.typ": figura, tabela
#import "../dados/historias.typ": historias

  #heading("Rastreabilidade e arquitetura conceitual")

  == Matriz de rastreabilidade

  A matriz relaciona cada história de usuário aos processos e atividades BPMN que a
  operacionalizam, às telas que a apoiam e aos endpoints que a implementam no protótipo.
  A numeração das histórias é a mesma da seção 3; as atividades usam os identificadores
  da seção 5.

  #text(size: 8.5pt, table(
    columns: (1.3cm, 1fr, 1.6fr),
    stroke: (x, y) => (top: 0.5pt, bottom: if y == 0 { 0.5pt } else { 0pt }),
    inset: 4.5pt,
    align: left,
    table.header([*US*], [*História de usuário*], [*Processo / atividades BPMN*]),
    ..historias.map(h => (
      h.id,
      h.titulo,
      h.processo + " — " + h.atividades.join("; "),
    )).flatten(),
  ))

  #text(size: 8.5pt, table(
    columns: (1.3cm, 1fr, 1.5fr),
    stroke: (x, y) => (top: 0.5pt, bottom: if y == 0 { 0.5pt } else { 0pt }),
    inset: 4.5pt,
    align: left,
    table.header([*US*], [*Telas*], [*Endpoints do protótipo*]),
    ..historias.map(h => (
      h.id,
      h.telas.join("; "),
      h.endpoints.join("; "),
    )).flatten(),
  ))

  == Visão conceitual da arquitetura

  A arquitetura conceitual separa o cliente (SPA), a borda (nginx), a aplicação
  (API FastAPI e worker) e os dados (PostgreSQL), com integrações externas previstas para
  a SESA-ES e o OpenStreetMap. O desenho abaixo reflete o protótipo implementado e o
  recorte de escopo: as fontes externas são simuladas por fixtures, mantendo o mesmo
  contrato de dados das APIs oficiais.

  #figura(
    "img/arquitetura.svg",
    "Arquitetura conceitual do módulo Saúde (cliente, borda, aplicação, dados e integrações).",
  )

  #tabela("Módulos do sistema e responsabilidades.", table(
    columns: (auto, 1.6fr, 1.2fr),
    stroke: (x, y) => (top: 0.6pt, bottom: if y == 0 { 0.6pt } else { 0pt }),
    inset: 5pt,
    align: left,
    table.header([*Módulo*], [*Responsabilidades*], [*Dados/integrações*]),
    [Autenticação], [Login, emissão e verificação de JWT, controle de acesso por perfil], [Usuários e vínculo com unidade],
    [Catálogo público], [Unidades publicadas, campanhas e detalhes, com filtros e cache], [Unidades, campanhas],
    [Carteira vacinal], [Registros, cálculo de status e dias de atraso], [Registros e agendamentos],
    [Agendamentos], [Solicitação, fila da UBS, confirmação/recusa e notificações], [Solicitações, notificações],
    [Curadoria e publicação], [Fila de exceções, resolução, publicação/despublicação e reportes], [Issues, unidades, execuções],
    [Ingestão], [Coleta de SESA-ES/OSM, normalização, regras de qualidade e auditoria], [Fixtures/APIs, ingestion_runs],
    [Notificações], [Criação, leitura e contador de alertas por usuário], [Notificações],
  ))

  == Dados principais

  #tabela("Entidades principais do modelo de dados.", table(
    columns: (auto, 1.5fr, 1.2fr),
    stroke: (x, y) => (top: 0.6pt, bottom: if y == 0 { 0.6pt } else { 0pt }),
    inset: 5pt,
    align: left,
    table.header([*Entidade*], [*Descrição*], [*Campos-chave*]),
    [users], [Perfis de acesso e vínculo da UBS], [id, e-mail, senha (hash), perfil, ubs_id],
    [health_units], [Unidades publicadas/ocultas], [id, nome, tipo, coordenadas, serviços, publicado, fonte, última sincronização],
    [campaigns], [Campanhas de vacinação], [id, vacina, público-alvo, período, unidade, fonte],
    [vaccination_records], [Carteira vacinal], [id, cidadão, vacina, dose, prevista, aplicada],
    [appointment_requests], [Solicitações mediadas], [id, cidadão, registro, unidade, status, data/hora, motivo],
    [notifications], [Alertas ao usuário], [id, usuário, tipo, título, payload, leitura],
    [data_issues], [Curadoria], [id, origem, cidadão, unidade/campanha, descrição, status, resolução],
    [ingestion_runs], [Auditoria do P1], [id, fonte, status, contadores, erro, período],
  ))

  == Integrações externas

  #tabela("Integrações previstas e situação no protótipo.", table(
    columns: (auto, 1.3fr, 1.2fr, 1fr),
    stroke: (x, y) => (top: 0.6pt, bottom: if y == 0 { 0.6pt } else { 0pt }),
    inset: 5pt,
    align: left,
    table.header([*Fonte*], [*Uso*], [*Formato/contrato*], [*Situação*]),
    [SESA-ES], [Campanhas de vacinação, público-alvo e período], [JSON (simulado por fixture)], [Simulada; adaptador isolado para troca pela API oficial],
    [OpenStreetMap], [Unidades de saúde e coordenadas], [GeoJSON/OSM], [Simulada; mesma estrutura de FeatureCollection],
    [UBS], [Confirmação/recusa de agendamento], [Ação no app (notificação/fila)], [Implementada no protótipo como usuário da unidade],
    [Regulação oficial do SUS], [Vagas e autorização transacional], [—], [Fora do escopo: não há API pública de agendamento],
  ))

  == Consistência ponta a ponta

  A cadeia de consistência pode ser seguida de ponta a ponta: o modelo de negócio define
  a proposta de valor (informação verificada e ação em saúde), que se desdobra em
  histórias de usuário com critérios verificáveis; cada história aponta para atividades
  BPMN específicas, implementadas pelo protótipo em telas e endpoints; os testes
  automatizados exercitam as mesmas regras e transições, inclusive caminhos proibidos. O
  resultado é que não há história sem processo, processo sem tela ou tela sem requisito —
  o que atende ao princípio de avaliação do enunciado (consistência entre negócio,
  histórias, BPMN e interfaces).
