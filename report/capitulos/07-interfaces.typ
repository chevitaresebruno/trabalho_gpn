#import "../template.typ": figura, tabela
#import "../dados/telas.typ": telas

#heading("Projeto das interfaces do sistema")

  == Estratégia e acesso ao protótipo

  Em vez de wireframes estáticos, o grupo desenvolveu um *protótipo funcional de alta
  fidelidade* que executa os dois processos: autenticação por perfil, publicação com
  curadoria, carteira vacinal, solicitação/resposta de agendamento, notificações e
  auditoria. O protótipo está no repositório, com execução local via Docker Compose
  (`docker compose up --build`; app em `http://localhost:8080`), e as capturas desta
  seção foram extraídas da aplicação em execução. A interface é sóbria (paleta neutra com
  acento verde-azulado), responsiva e com estados vazios, erros em português e foco
  visível; não houve avaliação formal de acessibilidade com usuários.

  == Mapa de navegação

  O cidadão parte do painel para mapa, carteira, campanhas e alertas; a curadoria acessa
  painel, fila e publicação; a UBS acessa a fila e os modais de resposta.

  #figura(
    "img/navmap.svg",
    "Mapa de navegação do protótipo, organizado por perfil de usuário.",
  )

  == Catálogo de telas

  #text(size: 8.5pt, table(
    columns: (2.1cm, 1.5cm, 3.7cm, 2.9cm, 2.8cm, 2.9cm),
    stroke: (x, y) => (top: 0.5pt, bottom: if y == 0 { 0.5pt } else { 0pt }),
    inset: 4.5pt,
    align: left,
    table.header(
      [*Tela*], [*Perfil*], [*Atividade BPMN apoiada*], [*Dados de entrada*], [*Ações*], [*Resultados*],
    ),
    ..telas.map(t => (t.nome, t.perfil, t.atividade, t.entradas, t.acoes, t.resultados)).flatten(),
  ))

  == Fluxo completo do P1

  A curadoria dispara o ciclo no painel, que registra a execução; exceções e reportes
  aparecem na fila de curadoria, e os dados corrigidos passam a aparecer no mapa.

  #figura("img/app/05-staff.png", "Painel da curadoria: disparo do P1 e trilha de execuções.", width: 100%)
  #figura("img/app/06-curation.png", "Fila de curadoria com exceções de ingestão e reportes.", width: 100%)
  #figura("img/app/03-units.png", "Mapa publicado após o ciclo (UBS e UPA na Grande Vitória).", width: 85%)

  == Fluxo completo do P2

  A carteira identifica a dose em atraso e permite solicitar agendamento; a UBS responde
  com confirmação ou recusa; o cidadão recebe o desfecho na agenda e nos alertas.

  #figura("img/app/04-wallet.png", "Carteira vacinal: dose agendada e solicitação em análise.", width: 100%)
  #figura("img/app/08-wallet-modal.png", "Modal de solicitação com seleção de unidade publicada.", width: 85%)
  #figura("img/app/07-ubs.png", "Fila da UBS com solicitação pendente da unidade.", width: 100%)
  #figura("img/app/09-agenda.png", "Agenda do cidadão com data, hora e endereço confirmados.", width: 80%)
  #figura("img/app/10-alerts.png", "Alertas de campanha, atraso, confirmação e retorno da curadoria.", width: 85%)
