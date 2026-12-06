// template.typ — ABNT sóbrio para o relatório de GPN (Ifes/CSI)
// A4, margens 3/2/3/2 cm, corpo 12 pt, entrelinha 1,5, numeração progressiva,
// figuras/quadros/tabelas com legenda ABNT (10 pt) e fonte.

#let abnt(
  body,
  titulo: "",
  subtitulo: "",
  autor: "",
  instituicao: "Instituto Federal do Espírito Santo",
  curso: "Bacharelado em Sistemas de Informação",
  disciplina: "Gerência de Processos de Negócio",
  local: "Vitória/ES",
  ano: "2026",
) = {
  set page(
    paper: "a4",
    margin: (left: 3cm, top: 3cm, right: 2cm, bottom: 2cm),
    header: context {
      if counter(page).get().first() > 1 [
        #align(right)[#text(size: 10pt, fill: luma(60))[#counter(page).display()]]
      ]
    },
  )
  set text(font: ("Times New Roman", "Liberation Serif", "libertinus serif"), size: 12pt, lang: "pt")
  set par(justify: true, leading: 0.92em, spacing: 1.42em)
  set heading(numbering: "1.1")
  show heading: set text(size: 12pt, weight: "bold")
  show heading: it => block(below: 1.1em, it)
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    it
  }

  // Capa
  align(center)[
    #text(size: 12pt, weight: "bold")[#instituicao] \
    #v(0.25em) #text(size: 12pt)[#curso] \
    #v(0.25em) #text(size: 12pt)[#disciplina]

    #v(5.5em)
    #text(size: 16pt, weight: "bold")[#titulo]
    #v(0.7em)
    #text(size: 13pt)[#subtitulo]

    #v(6em)
    #block(align(left)[
      Integrante: #text(weight: "bold")[#autor] \
      #v(0.2em)
      #text(size: 11pt)[Trabalho em grupo unipessoal — conforme acordo com o professor]
    ])

    #v(1fr)
    #text(size: 12pt)[#local — #ano]
  ]
  pagebreak()

  // Sumário
  block(above: 1em, below: 2.2em)[
    #align(center)[#text(size: 12pt, weight: "bold")[SUMÁRIO]]
  ]
  outline(title: none, indent: auto, depth: 2)
  pagebreak()
  body
}

// Figura ABNT: legenda acima, imagem centralizada, fonte abaixo.
#let figura(
  path,
  caption,
  fonte: "elaborado pelo autor (2026).",
  width: 100%,
  height: auto,
) = {
  block(breakable: false, above: 1.4em, below: 1.4em)[
    #counter("fig").step()
    #align(center)[
      #context block(above: 0em, below: 0.6em,
        text(size: 10pt)[Figura #counter("fig").display("1") — #caption]
      )
      #image(path, width: width, height: height)
      #block(above: 0.4em, text(size: 10pt)[Fonte: #fonte])
    ]
  ]
}

// Figura em página girada (paisagem), para diagramas BPMN grandes.
#let figura-paisagem(
  path,
  caption,
  fonte: "elaborado pelo autor (2026).",
) = page(
  flipped: true,
  margin: (top: 2cm, bottom: 2cm, left: 2cm, right: 2cm),
)[
  #counter("fig").step()
  #block(breakable: false)[
    #align(center)[
      #context block(above: 0em, below: 0.5em,
        text(size: 10pt)[Figura #counter("fig").display("1") — #caption]
      )
      #image(path, height: 15.2cm)
      #block(above: 0.4em, text(size: 10pt)[Fonte: #fonte])
    ]
  ]
]

// Quadro ABNT: legenda acima, conteúdo, fonte abaixo (bordas completas).
#let quadro(caption, body, fonte: "elaborado pelo autor (2026).") = {
  block(breakable: false, above: 1.4em, below: 1.4em)[
    #counter("quadro").step()
    #context block(above: 0em, below: 0.6em,
      text(size: 10pt)[Quadro #counter("quadro").display("1") — #caption]
    )
    #body
    #block(above: 0.4em, text(size: 10pt)[Fonte: #fonte])
  ]
}

// Tabela ABNT (estilo aberto): legenda acima, conteúdo, fonte abaixo.
#let tabela(caption, body, fonte: "elaborado pelo autor (2026).") = {
  block(breakable: false, above: 1.4em, below: 1.4em)[
    #counter("tabela").step()
    #context block(above: 0em, below: 0.6em,
      text(size: 10pt)[Tabela #counter("tabela").display("1") — #caption]
    )
    #body
    #block(above: 0.4em, text(size: 10pt)[Fonte: #fonte])
  ]
}

// Texto de citação longa (recuo 4 cm, 10 pt, espaçamento simples)
#let citacao-longa(body) = block(
  inset: (left: 4cm),
  above: 1em,
  below: 1em,
  text(size: 10pt, body),
  par(justify: true, leading: 0.7em),
)

// Lista de critérios de aceitação compacta
#let criterios(items) = {
  set list(indent: 1.2em, body-indent: 0.4em, spacing: 0.45em)
  list(..items.map(item => text(size: 10.5pt, item)))
}
