// Template de slides — apresentação do trabalho de GPN (16:9, estética sóbria)

#set page(
  paper: "presentation-16-9",
  margin: (x: 1.8cm, y: 1.3cm),
  numbering: "1",
  number-align: right,
)
#set text(font: ("Liberation Sans", "DejaVu Sans"), size: 17pt, fill: rgb("#1e293b"))
#set par(justify: false, leading: 0.85em, spacing: 0.9em)

#let teal = rgb("#0f766e")
#let teal-soft = rgb("#f0fdfa")
#let gray = rgb("#64748b")

#let slide(title, body) = page[
  #block(above: 0em, below: 0.35em)[
    #text(size: 24pt, weight: "bold", fill: teal)[#title]
  ]
  #line(length: 100%, stroke: 0.7pt + rgb("#cbd5e1"))
  #v(0.55em)
  #body
]

#let tag(body, fill: teal-soft, stroke: teal) = box(
  fill: fill,
  stroke: stroke,
  inset: (x: 0.6em, y: 0.25em),
  radius: 0.35em,
  text(size: 12pt, fill: rgb("#134e4a"), body),
)

#let kpi(value, label) = block[
  #text(size: 24pt, weight: "bold", fill: teal)[#value]
  #v(0.05em)
  #text(size: 10pt, fill: gray)[#label]
]

#let note(body) = block(
  fill: rgb("#f8fafc"),
  stroke: rgb("#e2e8f0"),
  inset: 0.8em,
  radius: 0.4em,
  text(size: 13pt, body),
)
