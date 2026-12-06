#import "../template.typ": quadro, tabela

#heading("Modelo de negócio e contexto")

  == O serviço, o público e a proposta de valor

  O serviço é o *módulo Saúde* do superapp Cidadão Digital: canal único, gratuito e
  georreferenciado para o cidadão da Grande Vitória consultar unidades e campanhas e,
  a partir daí, agir — solicitar um agendamento e acompanhar seu desfecho. O público
  primário são os cidadãos da região metropolitana; os secundários, a equipe de dados e
  curadoria e as unidades de saúde. O problema é duplo: *assimetria informacional* (dados
  oficiais dispersos e desatualizados) e *baixa conversão em ação* (saber da campanha não
  garante agendar, pois o caminho depende de telefone, fila ou deslocamento incerto).

  A proposta de valor é informação oficial *verificada e acionável*, com três
  compromissos: procedência e atualidade (fonte identificada, data de sincronização e
  regras de qualidade); curadoria com rastro (reportes de cidadãos e exceções tratados
  com retorno); e continuidade do cuidado (detecção de atraso, lembrete e agendamento
  mediado com a UBS). Como serviço público, o valor gerado é acesso, transparência e
  desfechos de saúde, não receita.

  == Modelo de negócio (Business Model Canvas adaptado)

  #quadro("Business Model Canvas adaptado ao módulo Saúde.", table(
    columns: 3,
    stroke: 0.6pt,
    inset: 7pt,
    align: left,
    [*Parceiros-chave* \ SESA-ES (campanhas), OpenStreetMap (unidades), UBSs, Ifes e
      projeto Cidadão Digital, prefeituras],
    [*Atividades-chave* \ Ingestão e validação de dados; curadoria de exceções;
      publicação georreferenciada; acompanhamento vacinal; mediação de agendamentos],
    [*Proposta de valor* \ Informação oficial verificada e acionável; lembrete e
      regularização vacinal; canal único com procedência e rastro],
    [*Recursos-chave* \ Backend de saúde e base georreferenciada; equipe de curadoria;
      APIs oficiais; aplicativo móvel],
    [*Canais* \ Aplicativo móvel; notificações no app; repositório e documentação abertos],
    [*Relacionamento* \ Autoatendimento assistido; retorno da curadoria; resposta da UBS],
    [*Segmentos* \ Cidadãos; equipe de dados/curadoria; unidades de saúde],
    [*Estrutura de custos* \ Desenvolvimento e operação do backend; hospedagem; esforço
      de curadoria; parcerias sem transferência de recursos],
    [*Fontes de valor* \ Valor público (acesso, transparência e saúde); economia de
      deslocamentos; base para políticas públicas],
  ))

  == Participantes e parceiros

  #tabela("Participantes do domínio e responsabilidades.", table(
    columns: (auto, 1fr, 1.4fr),
    stroke: (x, y) => (top: 0.6pt, bottom: if y == 0 { 0.6pt } else { 0pt }),
    inset: 6pt,
    align: left,
    table.header([*Participante*], [*Natureza*], [*Responsabilidades*]),
    [Cidadão], [Humano (externo ao app)], [Consulta, reporta inconsistências, decide agendar e comparece à UBS.],
    [App Cidadão Digital], [Sistema (backend de Saúde)], [Orquestra coleta, curadoria e publicação; mantém carteira e notificações; media agendamentos.],
    [SESA-ES], [Organização pública (fonte oficial)], [Fornece campanhas de vacinação (API simulada no protótipo).],
    [OpenStreetMap], [Comunidade de dados abertos], [Fornece a base geoespacial de unidades de saúde.],
    [UBS de referência], [Organização de saúde], [Recebe solicitações da unidade e responde com confirmação ou recusa.],
    [Ifes / projeto de IC], [Instituição de ensino e pesquisa], [Mantém o projeto e as parcerias; avalia o impacto.],
  ))

  == Regras de negócio e delimitação de escopo

  + *R1 — Procedência oficial:* dados só entram a partir de fontes previstas (SESA-ES e
    OpenStreetMap no escopo).
  + *R2 — Qualidade antes da publicação:* registros inválidos não são publicados; viram
    itens de curadoria.
  + *R3 — Curadoria humana:* exceções e reportes têm tratamento com registro e retorno.
  + *R4 — Publicação controlada:* unidade pode ser despublicada sem exclusão do registro.
  + *R5 — Agendamento mediado:* a vaga só existe após confirmação explícita da UBS.
  + *R6 — Privacidade:* apenas dados necessários, em linha com a LGPD (BRASIL, 2018).
  + *R7 — Rastreabilidade:* execuções de ingestão e transições de solicitação registradas.
  + *R8 — Transparência:* o cidadão vê fonte e data da última sincronização.

  #tabela("Dentro e fora do escopo do sistema e do trabalho.", table(
    columns: (1fr, 1fr),
    stroke: none,
    inset: 6pt,
    table.header([*Dentro do escopo*], [*Fora do escopo*]),
    [Publicação georreferenciada de unidades e campanhas (dados oficiais simulados no protótipo).], [Integração transacional com a regulação oficial do SUS; o fluxo do P2 é mediado pelo app.],
    [Ciclo de ingestão com validação, curadoria e auditoria.], [Verificação etária por IA (ECA Digital), apenas regra transversal na IC.],
    [Carteira vacinal, detecção de atraso, notificações e solicitação mediada pela UBS.], [Aplicação de vacinas e registro clínico oficial, realizados presencialmente.],
    [Protótipo funcional (FastAPI, React, PostgreSQL) como demonstração.], [Demais módulos do superapp e desenvolvimento integral do app (grupo de IC).],
    [Dois processos de negócio (P1 e P2) com uma colaboração multi-pool cada.], [Processos internos da SESA-ES e das prefeituras (caixas-pretas).],
  ))

  O protótipo usa FastAPI por decisão do grupo para esta entrega; a IC prevê Golang em
  produção. A modelagem e os contratos de dados são independentes da linguagem.
