#import "../template.typ": figura, tabela
#import "../dados/telas.typ": telas

  #heading("Projeto das interfaces do sistema")

  == Estratégia e acesso ao protótipo

  Em vez de wireframes estáticos, o grupo desenvolveu um *protótipo funcional de alta
  fidelidade* que executa os dois processos modelados: autenticação por perfil,
  publicação de dados com curadoria, carteira vacinal, solicitação e resposta de
  agendamento, notificações e trilha de auditoria. O protótipo está no repositório do
  projeto, com instruções de execução local via Docker Compose (`docker compose up
  --build`; aplicação em `http://localhost:8080`). As capturas desta seção foram
  extraídas da aplicação em execução, com dados demonstrativos.

  A interface adota uma estética sóbria, com paleta neutra e acento em verde-azulado,
  tipografia sem serifa e foco em leitura rápida no celular — coerente com um serviço
  público de saúde e com o caráter de “super app” do Cidadão Digital. Todas as telas têm
  estado vazio, mensagens de erro em português e confirmação explícita das ações
  críticas.

  == Mapa de navegação

  O mapa de navegação organiza as jornadas por perfil. O cidadão parte do painel
  (“Início”) para o mapa de unidades, a carteira vacinal, as campanhas e os alertas; a
  curadoria acessa o painel, a fila de curadoria e a publicação de unidades; a UBS acessa
  a fila de solicitações e os modais de confirmação/recusa.

  #figura(
    "img/navmap.svg",
    "Mapa de navegação do protótipo, organizado por perfil de usuário.",
  )

  == Catálogo de telas

  O catálogo abaixo relaciona cada tela ao perfil, à atividade BPMN apoiada, aos dados de
  entrada, às ações disponíveis e aos resultados produzidos, conforme exigido pelo
  enunciado.

  #text(size: 8.5pt, table(
    columns: (1.1fr, auto, 1.3fr, 1.1fr, 1.1fr, 1.1fr),
    stroke: (x, y) => (top: 0.5pt, bottom: if y == 0 { 0.5pt } else { 0pt }),
    inset: 4.5pt,
    align: left,
    table.header(
      [*Tela*], [*Perfil*], [*Atividade BPMN apoiada*], [*Dados de entrada*], [*Ações*], [*Resultados*],
    ),
    ..telas.map(t => (
      t.nome, t.perfil, t.atividade, t.entradas, t.acoes, t.resultados,
    )).flatten(),
  ))

  == Fluxo completo do P1 — da abertura da instância à publicação

  O fluxo abaixo demonstra uma instância completa do P1, desde o disparo pela curadoria
  até a publicação e a notificação ao cidadão.

  #figura(
    "img/app/05-staff.png",
    "Painel da curadoria: disparo do ciclo P1 e trilha de execuções.",
    width: 100%,
  )

  A curadoria abre o painel e dispara o ciclo. O backend executa a coleta em paralelo,
  normaliza, valida e registra a execução. A tabela mostra status, contadores e horário;
  em caso de falha de fonte, a execução fica marcada como falha, sem publicação.

  #figura(
    "img/app/06-curation.png",
    "Fila de curadoria com exceções de ingestão e reportes de cidadãos.",
    width: 100%,
  )

  As exceções de qualidade e os reportes de cidadãos aparecem na mesma fila, com origem
  identificada. A resolução exige uma nota de retorno, que é enviada ao cidadão. Na
  sequência, a unidade corrigida aparece no mapa com a data da última sincronização.

  #figura(
    "img/app/03-units.png",
    "Mapa de unidades publicado após o ciclo (UBS e UPA na Grande Vitória).",
    width: 85%,
  )

  == Fluxo completo do P2 — do lembrete ao desfecho

  O fluxo do P2 parte da detecção automática de dose em atraso e termina com a
  confirmação (ou recusa) registrada pela UBS e comunicada ao cidadão.

  #figura(
    "img/app/04-wallet.png",
    "Carteira vacinal: dose agendada e dose com solicitação em análise.",
    width: 100%,
  )

  A carteira ordena as doses por criticidade, exibe dias de atraso, o estado do
  agendamento e o indicador de solicitação em análise. O botão de solicitação abre o
  modal com a escolha da unidade publicada.

  #figura(
    "img/app/08-wallet-modal.png",
    "Modal de solicitação de agendamento com seleção de unidade.",
    width: 85%,
  )

  A UBS recebe a solicitação apenas se ela for endereçada à sua unidade e responde com
  data/hora futura ou motivo de recusa.

  #figura(
    "img/app/07-ubs.png",
    "Fila da UBS com solicitação pendente da unidade vinculada.",
    width: 100%,
  )

  Após a confirmação, o cidadão vê o compromisso na agenda e recebe a notificação
  correspondente, fechando o ciclo.

  #figura(
    "img/app/09-agenda.png",
    "Agenda do cidadão com a confirmação (data, hora e endereço da UBS).",
    width: 80%,
  )

  #figura(
    "img/app/10-alerts.png",
    "Alertas do cidadão: campanhas, atraso, confirmação e retorno da curadoria.",
    width: 85%,
  )

  == Acessibilidade e usabilidade

  As telas usam rótulos explícitos em formulários, contraste alto, foco visível e
  navegação por teclado nos controles principais. Mensagens de erro são apresentadas em
  linguagem natural e associadas à ação que falhou; estados vazios orientam o próximo
  passo. O layout é responsivo, com navegação inferior no celular e cabeçalho fixo no
  desktop. A validação de formulários ocorre no cliente e no servidor, evitando
  dependência apenas da interface. Como limitação, não foi conduzida uma avaliação formal
  de acessibilidade com usuários (por exemplo, WCAG AA com leitores de tela); essa
  verificação está prevista na fase de avaliação da IC.
