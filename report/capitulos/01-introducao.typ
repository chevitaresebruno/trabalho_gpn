  #heading("Introdução")

  A fragmentação dos serviços públicos digitais é um problema conhecido: dados de saúde,
  finanças, cultura e política vivem em portais distintos, com cadastros e linguagens
  próprias. No Brasil, iniciativas como o gov.br centralizam parte desse acesso,
  mas a experiência ainda é distante do modelo de *super aplicativos* consolidado pelo
  WeChat chinês, que integra mensageria, pagamentos e serviços em uma única plataforma
  (LIU; CHAN; LEE, 2022). O projeto de Iniciação Científica *Cidadão Digital* propõe
  transpor esse modelo para a cidadania na Grande Vitória/ES, por meio de um aplicativo
  móvel modular com módulos de finanças, saúde, inovação, educação fiscal, cultura e
  política (IFES, 2026).

  Este trabalho concentra-se no *módulo Saúde*. O projeto de IC descreve-o originalmente
  como uma vitrine georreferenciada de UBSs, UPAs e campanhas de vacinação, alimentada
  por APIs abertas da SESA-ES e do OpenStreetMap. Uma vitrine, porém, não constitui, por
  si só, um processo de negócio: para que a informação chegue correta ao cidadão e para
  que ele consiga agir a partir dela, é preciso modelar e apoiar processos que envolvem
  *múltiplos participantes, decisões e exceções*. É exatamente esse recorte que o
  trabalho da disciplina exige.

  #underline[Problema.] Como publicar dados oficiais de saúde de forma confiável e,
  a partir deles, apoiar o cidadão na regularização vacinal, envolvendo órgãos públicos,
  comunidade de dados abertos, unidades de saúde e o próprio cidadão?

  #underline[Objetivo.] Conceber o sistema de informação do módulo Saúde a partir de um
  modelo de negócio, modelando dois processos de negócio que compartilham participantes
  e dados — a publicação de dados de saúde (P1) e o acompanhamento vacinal mediado pelo
  aplicativo (P2) —, com requisitos, histórias de usuário, modelos BPMN, validação
  comportamental, protótipo de interfaces e matriz de rastreabilidade. Além da modelagem,
  o grupo unipessoal desenvolveu um *protótipo funcional* do módulo, utilizado como
  protótipo de alta fidelidade e como evidência comportamental dos fluxos modelados.

  #underline[Justificativa.] O domínio da saúde foi escolhido por reunir, de forma
  natural, colaboração entre organizações (SESA-ES, UBS, OpenStreetMap), dados abertos
  oficiais e impacto social direto. O trabalho dialoga com os temas sugeridos pela
  disciplina — atenção primária, agendamento e regulação de vagas na rede pública — e com
  o projeto de IC no qual os artefatos produzidos serão reaproveitados na fase de
  requisitos e prototipação.

  #underline[Método.] O percurso seguiu a lógica de Design Science Research (HEVNER et
  al., 2004): modelo de negócio e delimitação de escopo; requisitos e histórias de
  usuário; modelagem dos processos em BPMN 2.0.2 (OMG, 2013); validação por traces e
  análise estrutural; projeto de interfaces com protótipo funcional; e rastreabilidade
  ponta a ponta. Os modelos foram gerados e validados por ferramentas próprias
  (gerador BPMN com verificação de DI, semântica e *round-trip*; renderização pelo motor
  bpmn.io; verificação de compatibilidade com bpmn-moddle), complementadas por testes
  automatizados do protótipo.

  O documento está organizado de modo a corresponder aos itens obrigatórios do
  enunciado: a seção 2 trata do modelo de negócio e contexto (item 4.1); a seção 3, dos
  requisitos e histórias (4.2); a seção 4, do inventário e descrição dos processos
  (4.3); a seção 5, dos modelos BPMN e colaborações (4.4); a seção 6, da validação dos
  modelos (4.5); a seção 7, do projeto das interfaces (4.6); e a seção 8, da
  rastreabilidade e arquitetura conceitual (4.7). A seção 9 encerra com resultados,
  limites e trabalhos futuros.
