// Diary export (A11). Data and photos lie next to this file; every text
// comes from data.labels (internal/messages/pdf), none is written here.
#let d = json("data.json")
#let L = d.labels

#set document(title: d.title)
#set text(lang: d.lang, size: 10pt)
#set page(
  paper: "a4",
  margin: (x: 18mm, top: 18mm, bottom: 20mm),
  footer: context text(size: 8pt, fill: luma(110))[
    #d.title #h(1fr) #L.generated #d.generated #h(1fr) #L.page #counter(page).display()
  ],
)
#set heading(numbering: none)
#show heading.where(level: 2): it => block(above: 14pt, below: 6pt, text(size: 13pt, it.body))

#text(size: 18pt, weight: "bold")[#L.heading]
#v(2pt)
#text(size: 13pt)[#d.title] \
#text(fill: luma(90))[#d.address]
#line(length: 100%, stroke: 0.5pt + luma(180))

#if d.days.len() == 0 [ #L.no_days ]

#for day in d.days [
  == #day.date
  #for s in day.shifts [
    #block(breakable: true, inset: (left: 8pt), stroke: (left: 1.5pt + luma(200)), above: 8pt, below: 8pt)[
      *#s.member* #if s.node != "" [· #s.node] #h(1fr) #s.window \
      #if s.check_in != "" [
        #L.on_site #s.check_in#if s.check_out != "" [–#s.check_out]
        #if s.unverified [ (#text(fill: rgb("#d97706"))[#L.unverified])]
      ] else [ #text(fill: rgb("#d97706"))[#L.not_arrived] ]
      #if s.percent != none [ · #L.done #s.percent %]
      · #if s.closed [#L.closed] else [#L.open]
      #if s.note != "" [ \ #L.note: #s.note]
      #if s.material != "" [ \ #L.material: #s.material]
      #if s.tasks.len() > 0 [ \ #L.tasks: #s.tasks.join(", ")]
      #if s.transcripts.len() > 0 [
        \ #L.voice: #for t in s.transcripts [ #emph["#t"] ]
      ]
      #if s.photos.len() > 0 [
        #v(4pt)
        #grid(
          columns: (1fr, 1fr, 1fr),
          gutter: 6pt,
          ..s.photos.map(p => figure(
            image(p.file, width: 100%, height: 42mm, fit: "cover"),
            caption: text(size: 8pt)[#p.label #p.time],
            supplement: none,
            numbering: none,
          )),
        )
      ]
    ]
  ]
]
