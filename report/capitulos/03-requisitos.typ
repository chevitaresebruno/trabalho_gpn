#import "../template.typ": criterios, tabela
#import "../dados/historias.typ": historias

  #heading("Requisitos e histórias de usuário")

  == Perfis de usuário

  Três perfis participam do sistema, correspondentes aos participantes dos processos P1
  e P2. As personas abaixo orientam as histórias e o desenho das interfaces.

  #tabela("Perfis de usuário e necessidades principais.", table(
    columns: (auto, 1fr, 1.2fr, 1.3fr),
    stroke: (x, y) => (top: 0.6pt, bottom: if y == 0 { 0.6pt } else { 0pt }),
    inset: 6pt,
    align: left,
    table.header([*Perfil*], [*Persona*], [*Contexto*], [*Necessidades*]),
    [Cidadão],
    [Lucas Martins, 31, analista administrativo, mora em Jardim Camburi],
    [Usa o celular para quase tudo; perdeu o prazo da dose anual de influenza e não sabe onde há vaga disponível],
    [Encontrar a unidade certa, saber o que está em atraso e resolver o agendamento sem deslocamento incerto],
    [Curadoria],
    [Ana Souza, 27, equipe de dados do projeto Cidadão Digital],
    [Opera a ingestão de APIs públicas e responde pelos dados publicados e pelos reportes recebidos],
    [Publicar com qualidade, tratar exceções com rastro e prestar retorno ao cidadão],
    [UBS],
    [Enf. Carla Dias, 41, sala de vacina da UBS Jardim Camburi],
    [Recebe pedidos por canais variados e precisa organizar a agenda da unidade],
    [Ver apenas as solicitações da sua unidade e responder rápido com data ou motivo de recusa],
  ))

  == Histórias de usuário e critérios de aceitação

  As histórias seguem o formato solicitado — *Como* [perfil], *quero* [funcionalidade],
  *para* [benefício] — e cada uma registra critérios de aceitação verificáveis,
  associados aos processos, atividades BPMN e telas que os atendem.

  #for h in historias [
    #block(above: 1.1em, below: 0.8em)[
      #text(weight: "bold")[#h.id — #h.titulo] \
      Como #emph(h.como), quero #emph(h.quero), para #emph(h.para).
      #criterios(h.criterios)
      #text(size: 9pt, fill: luma(95))[
        Processo: #h.processo · Atividade(s): #h.atividades.join("; ") · Tela(s): #h.telas.join("; ")
      ]
    ]
  ]

  == Requisitos funcionais

  #tabela("Requisitos funcionais por módulo.", table(
    columns: (auto, 1fr, auto),
    stroke: (x, y) => (top: 0.6pt, bottom: if y == 0 { 0.6pt } else { 0pt }),
    inset: 5pt,
    align: left,
    table.header([*ID*], [*Requisito funcional*], [*Processo*]),
    [RF-01], [Autenticar usuários com e-mail e senha, emitindo token JWT com validade configurável.], [Transversal],
    [RF-02], [Restringir operações por perfil (cidadão, curadoria, UBS) com base em RBAC.], [Transversal],
    [RF-03], [Notificar qualquer perfil autenticado e permitir marcar notificações como lidas.], [P1/P2],
    [RF-04], [Listar e exibir no mapa apenas unidades publicadas, com nome, tipo, endereço, serviços e horário.], [P1],
    [RF-05], [Filtrar unidades por texto e por tipo (UBS/UPA).], [P1],
    [RF-06], [Exibir detalhe da unidade com fonte, endereço, horário, serviços e última sincronização.], [P1],
    [RF-07], [Listar campanhas com status calculado (ativa, em breve, encerrada), período e público-alvo.], [P1],
    [RF-08], [Exibir a carteira vacinal com status por dose (aplicada, agendada, em atraso, pendente).], [P2],
    [RF-09], [Calcular e exibir dias de atraso por dose vencida.], [P2],
    [RF-10], [Permitir solicitar agendamento informando dose e unidade publicada.], [P2],
    [RF-11], [Impedir solicitação para dose aplicada ou com solicitação aberta (resposta 409).], [P2],
    [RF-12], [Listar as solicitações do cidadão com status, data/local e motivo de recusa.], [P2],
    [RF-13], [Permitir que a UBS confirme (data/hora futura) ou recuse (com motivo) solicitações da sua unidade.], [P2],
    [RF-14], [Notificar o cidadão sobre confirmação, recusa e reportes resolvidos.], [P2/P1],
    [RF-15], [Disparar manualmente o ciclo de ingestão de dados e retornar o resumo da execução.], [P1],
    [RF-16], [Registrar e listar execuções de ingestão com status, contadores e erro.], [P1],
    [RF-17], [Listar itens de curadoria por origem e status.], [P1],
    [RF-18], [Resolver item de curadoria com nota obrigatória, sem dupla resolução.], [P1],
    [RF-19], [Publicar ou despublicar unidades, refletindo imediatamente nas consultas públicas.], [P1],
    [RF-20], [Simular falha de fonte de dados para demonstrar o caminho de exceção do P1.], [P1],
  ))

  == Requisitos não funcionais

  #tabela("Requisitos não funcionais e critérios de verificação.", table(
    columns: (auto, auto, 1.5fr, 1.3fr),
    stroke: (x, y) => (top: 0.6pt, bottom: if y == 0 { 0.6pt } else { 0pt }),
    inset: 5pt,
    align: left,
    table.header([*ID*], [*Categoria*], [*Requisito*], [*Verificação*]),
    [RNF-01], [Segurança], [Senhas com bcrypt, tokens JWT assinados, RBAC e Postgres sem porta publicada.], [Revisão de configuração e testes de autorização (403/401).],
    [RNF-02], [Privacidade], [Minimização de dados e uso exclusivo de dados demo, em linha com a LGPD.], [Modelo de dados e seed auditáveis.],
    [RNF-03], [Rastreabilidade], [Execuções de ingestão e transições de agendamento registradas.], [Tabelas ingestion_runs, notificações e histórico de status.],
    [RNF-04], [Disponibilidade], [Serviços com healthcheck e reinício automático; dependências ordenadas por saúde.], [Compose com conditions e healthchecks.],
    [RNF-05], [Desempenho], [Respostas do backend abaixo de 300 ms em ambiente local para as consultas do escopo.], [Testes locais e uso do protótipo.],
    [RNF-06], [Acessibilidade], [Rótulos explícitos, contraste adequado, foco visível e navegação por teclado.], [Inspeção de UI e classes de foco.],
    [RNF-07], [Usabilidade], [Layout responsivo, estados vazios e mensagens de erro claras em português.], [Telas e testes manuais.],
    [RNF-08], [Manutenibilidade], [Regras de negócio puras e testáveis; separação em camadas.], [26 testes automatizados (unitários e integração).],
    [RNF-09], [Portabilidade], [Execução via Docker Compose, com builds multi-stage e configuração por ambiente.], [docker-compose.yml e .env.example.],
    [RNF-10], [Documentação], [OpenAPI publicado, README com instruções e BPMN editáveis no repositório.], [/api/docs, README e report/processos.],
  ))

  == Vínculo com os processos

  Cada história está associada a um processo e às atividades BPMN que ela apoia; esse
  vínculo é consolidado na matriz de rastreabilidade da seção 8, que também indica as
  telas e os endpoints correspondentes. A numeração das histórias é usada como
  referência nas fichas de processo (seção 4) e no catálogo de telas (seção 7).
