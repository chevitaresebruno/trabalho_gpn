#import "../template.typ": tabela
#import "../dados/historias.typ": historias

#heading("Requisitos e histórias de usuário")

  == Perfis de usuário

  #tabela("Perfis de usuário e necessidades principais.", table(
    columns: (auto, 1.2fr, 1.2fr, 1.4fr),
    stroke: (x, y) => (top: 0.6pt, bottom: if y == 0 { 0.6pt } else { 0pt }),
    inset: 6pt,
    align: left,
    table.header([*Perfil*], [*Persona*], [*Contexto*], [*Necessidades*]),
    [Cidadão], [Lucas Martins, 31, Jardim Camburi], [Perdeu o prazo da dose de influenza e não sabe onde há vaga], [Encontrar a unidade, saber o atraso e agendar sem deslocamento incerto],
    [Curadoria], [Ana Souza, 27, equipe de dados da IC], [Opera a ingestão e responde pelos dados publicados], [Publicar com qualidade, tratar exceções e dar retorno],
    [UBS], [Enf. Carla Dias, 41, UBS Jardim Camburi], [Recebe pedidos por canais variados], [Ver só a sua fila e responder rápido com data ou motivo],
  ))

  == Histórias de usuário e critérios de aceitação

  As histórias seguem o formato *Como* [perfil], *quero* [funcionalidade], *para*
  [benefício], com critérios verificáveis e vínculo aos processos e telas.

  #for h in historias [
    #block(above: 0.65em, below: 0.45em)[
      #text(weight: "bold")[#h.id — #h.titulo] \
      Como #emph(h.como), quero #emph(h.quero), para #emph(h.para). \
      #text(size: 9.5pt)[*Critérios:* #h.criterios.enumerate().map(((i, c)) => "(" + str(i + 1) + ") " + c).join("; ")] \
      #text(size: 8.5pt, fill: luma(55))[#h.processo · #h.atividades.join("; ") · #h.telas.join("; ")]
    ]
  ]

  == Requisitos funcionais

  #text(size: 9pt, table(
    columns: (auto, 1fr, auto),
    stroke: (x, y) => (top: 0.5pt, bottom: if y == 0 { 0.5pt } else { 0pt }),
    inset: 4.5pt,
    align: left,
    table.header([*ID*], [*Requisito funcional*], [*Processo*]),
    [RF-01], [Autenticar com e-mail/senha (JWT) e restringir operações por perfil (RBAC).], [Transversal],
    [RF-02], [Notificar qualquer perfil e permitir marcar notificações como lidas.], [P1/P2],
    [RF-03], [Listar e exibir no mapa apenas unidades publicadas, com busca e filtro UBS/UPA.], [P1],
    [RF-04], [Exibir detalhe da unidade com fonte, endereço, horário, serviços e última sincronização.], [P1],
    [RF-05], [Listar campanhas com status calculado, período, público-alvo e unidade.], [P1],
    [RF-06], [Exibir a carteira com status por dose (aplicada, agendada, em atraso, pendente) e dias de atraso.], [P2],
    [RF-07], [Permitir solicitar agendamento informando dose e unidade publicada.], [P2],
    [RF-08], [Bloquear solicitação para dose aplicada ou com solicitação aberta (HTTP 409).], [P2],
    [RF-09], [Listar solicitações do cidadão com status, data/local e motivo de recusa.], [P2],
    [RF-10], [Na UBS: listar apenas as solicitações da unidade; confirmar com data futura ou recusar com motivo.], [P2],
    [RF-11], [Notificar o cidadão sobre confirmação, recusa e reportes resolvidos.], [P1/P2],
    [RF-12], [Disparar o ciclo de ingestão e auditar execuções com status, contadores e erro.], [P1],
    [RF-13], [Listar a fila de curadoria e resolver com nota, sem dupla resolução.], [P1],
    [RF-14], [Publicar ou despublicar unidades, refletindo imediatamente nas consultas públicas.], [P1],
  ))

  == Requisitos não funcionais

  #text(size: 9pt, table(
    columns: (auto, auto, 1.6fr, 1.3fr),
    stroke: (x, y) => (top: 0.5pt, bottom: if y == 0 { 0.5pt } else { 0pt }),
    inset: 4.5pt,
    align: left,
    table.header([*ID*], [*Categoria*], [*Requisito*], [*Verificação*]),
    [RNF-01], [Segurança], [Senhas com bcrypt, JWT assinado, RBAC e Postgres sem porta publicada.], [Testes de 401/403; configuração de redes],
    [RNF-02], [Privacidade], [Minimização de dados e uso exclusivo de dados demo (LGPD).], [Modelo de dados e seed auditáveis],
    [RNF-03], [Rastreabilidade], [Execuções de ingestão e transições de agendamento registradas.], [Tabelas ingestion_runs e notificações],
    [RNF-04], [Disponibilidade], [Healthchecks, reinício automático e dependências ordenadas.], [Compose com conditions],
    [RNF-05], [Acessibilidade], [Rótulos, contraste, foco visível e navegação por teclado.], [Inspeção da UI],
    [RNF-06], [Usabilidade], [Layout responsivo, estados vazios e erros claros em português.], [Telas e testes manuais],
    [RNF-07], [Manutenibilidade], [Regras puras e testáveis; separação em camadas.], [26 testes automatizados],
    [RNF-08], [Portabilidade e doc.], [Docker Compose, builds multistage, OpenAPI e README.], [/api/docs e README],
  ))
