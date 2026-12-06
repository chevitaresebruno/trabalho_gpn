#import "../template.typ": quadro, tabela

  #heading("Modelo de negócio e contexto")

  == O serviço, o público e o problema

  O serviço analisado é o *módulo Saúde* do superapp Cidadão Digital: um canal único,
  gratuito e georreferenciado para o cidadão da Grande Vitória consultar unidades de
  saúde e campanhas de vacinação e, a partir daí, agir — solicitar um agendamento e
  acompanhar seu desfecho. O público-alvo primário são cidadãos da região metropolitana;
  os públicos secundários são a equipe de dados e curadoria (que opera a publicação) e
  as unidades de saúde (que respondem às solicitações de agendamento).

  O problema atendido é duplo. Primeiro, a *assimetria informacional*: dados oficiais
  existem, mas estão dispersos em portais e planilhas, com atualização irregular e
  linguagem técnica. Segundo, a *baixa conversão da informação em ação*: saber que há
  uma campanha ativa não garante que o cidadão regularize o esquema vacinal, pois o
  caminho entre a informação e o atendimento costuma depender de telefone, fila ou
  deslocamento sem confirmação de vaga.

  == Proposta de valor

  O módulo Saúde entrega informação oficial *verificada e acionável*, com três
  compromissos: (i) *procedência e atualidade* — todo dado publicado tem fonte oficial
  identificada, passa por regras de qualidade e exibe a data da última sincronização;
  (ii) *curadoria com rastro* — inconsistências identificadas por cidadãos ou pela
  ingestão viram itens de curadoria com histórico, e o cidadão recebe retorno; (iii)
  *continuidade do cuidado* — a carteira vacinal detecta doses em atraso, o app lembra o
  cidadão e medeia a solicitação de agendamento com a UBS, acompanhando o desfecho. Em
  síntese: menos busca dispersa e mais ação em saúde.

  == Modelo de negócio (Business Model Canvas adaptado)

  O quadro a seguir adapta o Business Model Canvas para um serviço público digital. Não
  há cobrança pelo uso; a “receita” é o valor público gerado (acesso, transparência e
  desfechos de saúde).

  #quadro("Business Model Canvas adaptado ao módulo Saúde.", table(
    columns: 3,
    stroke: 0.6pt,
    inset: 7pt,
    align: left,
    [*Parceiros-chave* \ SESA-ES (dados de campanhas), OpenStreetMap e projetos de
      saúde aberta (unidades), UBSs municipais, Ifes e o projeto Cidadão Digital,
      prefeituras da Grande Vitória],
    [*Atividades-chave* \ Ingestão e validação de dados oficiais; curadoria de
      exceções; publicação georreferenciada; acompanhamento vacinal; mediação de
      agendamentos],
    [*Proposta de valor* \ Informação oficial verificada e acionável; lembrete e
      regularização vacinal; canal único com procedência e rastro],
    [*Recursos-chave* \ Backend de saúde e base georreferenciada; equipe de curadoria;
      APIs oficiais; aplicativo móvel (superapp)],
    [*Canais* \ Aplicativo móvel; notificações no app; repositório e documentação
      abertos],
    [*Relacionamento* \ Autoatendimento assistido; retorno da curadoria ao cidadão;
      resposta da UBS à solicitação],
    [*Segmentos* \ Cidadãos da Grande Vitória; equipe de dados/curadoria; unidades de
      saúde],
    [*Estrutura de custos* \ Desenvolvimento e operação do backend; infraestrutura de
      hospedagem; esforço de curadoria; parcerias sem transferência de recursos],
    [*Fontes de valor* \ Valor público (acesso, transparência e saúde); economia de
      deslocamentos e filas; base para políticas públicas],
  ))

  == Participantes e parceiros

  #tabela("Participantes do domínio, natureza e responsabilidades.", table(
    columns: (auto, 1fr, 1.4fr),
    stroke: (x, y) => (top: 0.6pt, bottom: if y == 0 { 0.6pt } else { 0pt }),
    inset: 6pt,
    align: left,
    table.header([*Participante*], [*Natureza*], [*Responsabilidades*]),
    [Cidadão], [Humano (externo ao app)], [Consulta dados, reporta inconsistências, decide agendar, comparece à UBS.],
    [App Cidadão Digital], [Sistema (backend de Saúde)], [Orquestra coleta, curadoria e publicação; mantém carteira e notificações; media agendamentos.],
    [SESA-ES], [Organização pública (fonte oficial)], [Fornece campanhas de vacinação e dados de referência (via API, simulada no protótipo).],
    [OpenStreetMap], [Comunidade de dados abertos], [Fornece a base geoespacial colaborativa de unidades de saúde.],
    [UBS de referência], [Organização de saúde], [Recebe solicitações da sua unidade e responde com confirmação (data/local) ou recusa (motivo).],
    [Ifes / projeto de IC], [Instituição de ensino e pesquisa], [Mantém o projeto, a infraestrutura e as parcerias institucionais; avalia o impacto.],
  ))

  == Regras de negócio relevantes

  As regras abaixo condicionam os dois processos e são referenciadas nas fichas da
  seção 4:

  + *R1 — Procedência oficial:* dados de unidades e campanhas só entram na base a partir
    de fontes oficiais ou comunitárias previstas (SESA-ES e OpenStreetMap no escopo).
  + *R2 — Qualidade antes da publicação:* registros fora da área de cobertura, sem nome
    ou com período inconsistente não são publicados; tornam-se itens de curadoria.
  + *R3 — Curadoria humana:* exceções de ingestão e reportes de cidadãos são tratados por
    uma equipe responsável, com registro de resolução e retorno ao cidadão.
  + *R4 — Publicação controlada:* a unidade pode ser retirada de circulação
    (despublicada) sem exclusão do registro histórico.
  + *R5 — Agendamento mediado:* o app encaminha a solicitação à UBS escolhida; a vaga
    só existe após confirmação explícita da unidade.
  + *R6 — Privacidade e minimização:* o módulo trata apenas os dados necessários
    (nome, e-mail, data de nascimento, registros vacinais e solicitações), em linha com a
    LGPD (BRASIL, 2018).
  + *R7 — Rastreabilidade:* toda execução de ingestão e toda transição de solicitação
    fica registrada com data, estado e responsável.
  + *R8 — Transparência da fonte:* o cidadão vê a fonte do dado e a data da última
    sincronização.

  == Delimitação de escopo

  #tabela("O que está dentro e fora do escopo do sistema e deste trabalho.", table(
    columns: (1fr, 1fr),
    stroke: none,
    inset: 6pt,
    table.header([*Dentro do escopo*], [*Fora do escopo*]),
    [Publicação georreferenciada de unidades e campanhas a partir de dados abertos oficiais (simulados no protótipo).], [Integração transacional com a regulação oficial do SUS: não há API pública de agendamento; o fluxo do P2 é mediado pelo app.],
    [Ciclo de ingestão com validação, curadoria de exceções e trilha de auditoria.], [Verificação etária por IA (ECA Digital), prevista apenas como regra transversal no projeto de IC.],
    [Carteira vacinal, detecção de atraso, notificações e solicitação de agendamento mediada pela UBS.], [Aplicação de vacinas e registro clínico oficial: ocorrem presencialmente, fora do sistema.],
    [Protótipo funcional de alta fidelidade (backend FastAPI, frontend React, PostgreSQL) usado como demonstração e evidência.], [Desenvolvimento integral do superapp e dos demais módulos (finanças, política, cultura), conduzidos pelo grupo de IC.],
    [Dois processos de negócio (P1 e P2) e uma colaboração multi-pool para cada um.], [Processos internos da SESA-ES e das prefeituras, tratados como caixas-pretas.],
  ))

  O protótipo foi implementado em FastAPI (backend) e React (frontend) por decisão do
  grupo para esta entrega, enquanto o plano da IC prevê microsserviços em Golang. A
  modelagem, os contratos de dados e as decisões de processo são independentes da
  linguagem e podem ser portados; essa diferença está registrada como limite na seção 9.
