// CV（日本語・英語）を data/*.yml から生成する。
// 生成は scripts/build-cv.sh から行う（直接なら次のとおり）:
//   quarto typst compile cv/cv.typ cv/cv-ja.pdf --root . --input lang=ja
//   quarto typst compile cv/cv.typ cv/cv-en.pdf --root . --input lang=en
// 「（発表予定）」・未開始の期間の判定と冒頭の「〜現在」の日付は，生成した日を基準にする。

#let lang = sys.inputs.at("lang", default: "ja")
#let ja = lang == "ja"
#let L(ja-text, en-text) = if ja { ja-text } else { en-text }

// ---- データ ----
#let load(name) = yaml("/data/" + name + ".yml")
#let profile = load("cv")
#let education = load("education")
#let awards = load("awards")
#let fellowships = load("fellowships")
#let wip = load("wip")
#let experience = load("experience")
#let teaching = load("teaching")
#let presentations = load("presentations")

// 英語版では key_en があればそちらを使う
#let f(item, key) = {
  if not ja and (key + "_en") in item { item.at(key + "_en") } else { item.at(key, default: none) }
}

// ---- 日付 ----
#let today = datetime.today()
#let today-iso = today.display("[year]-[month]-[day]")
#let today-ym = today.display("[year]-[month]")
#let months = ("Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec")
// "2026-04" → 2026.04 / Apr 2026，"present" → 現在 / Present
#let ym(s) = {
  let s = str(s)
  if s == "present" { return L("現在", "Present") }
  let parts = s.split("-")
  if ja { parts.at(0) + "." + parts.at(1) } else { months.at(int(parts.at(1)) - 1) + " " + parts.at(0) }
}
// 期間の表記。start が生成した月より先（未開始）なら end: present は出さない
//   2026-04 – present → 2026.04 – 現在，2026-12 – present（未開始）→ 2026.12 –
#let span(item) = {
  let upcoming = str(item.start) > today-ym
  let end = item.at("end", default: none)
  let s = ym(item.start) + " – "
  if end != none and not (upcoming and str(end) == "present") { s += ym(end) }
  s
}

// ---- 体裁 ----
#set document(title: L("履歴書（CV）", "Curriculum Vitae") + " – " + f(profile, "name"))
#set page(paper: "a4", margin: (x: 20mm, y: 18mm), numbering: "1 / 1")
// 和文フォントは scripts/build-cv.sh が OS に合わせて渡す（Mac はヒラギノ明朝，Linux/GitHub Actions は Noto Serif CJK JP）
#let cjk-font = sys.inputs.at("cjk", default: "Noto Serif CJK JP")
#set text(
  font: ("Libertinus Serif", cjk-font),
  size: 10pt,
  lang: lang,
)
#set par(leading: 0.65em)
#show link: set text(fill: rgb("#1a4f8b"))

#show heading.where(level: 1): it => block(above: 1.3em, below: 0.7em, {
  text(size: 11.5pt, weight: "bold", it.body)
  v(-0.55em)
  line(length: 100%, stroke: 0.5pt)
})
#show heading.where(level: 2): it => block(above: 0.8em, below: 0.5em, text(size: 10pt, weight: "bold", it.body))

// 1項目：左の列に日付（灰色），右の列に名称（太字）とその下の補足（少し小さく）
#let date-col = L(7.6em, 8.6em)
#let entry(title, when, details: none) = block(above: 0.85em, below: 0.85em,
  grid(columns: (date-col, 1fr), column-gutter: 1.2em,
    text(fill: luma(35%), when),
    {
      title
      if details != none { for d in details { block(above: 0.4em, text(size: 9.5pt, d)) } }
    }))

// ---- 冒頭 ----
#align(center, {
  text(size: 17pt, weight: "bold", f(profile, "name"))
  if ja { h(0.8em); text(size: 12pt, profile.name_sub) }
})
#grid(
  columns: (1fr, auto),
  [Web: #link(profile.web, profile.web.replace("https://", ""))],
  L(
    today.display("[year]年[month padding:none]月[day padding:none]日現在"),
    "As of " + today.display("[month repr:long] [day padding:none], [year]"),
  ),
)

// ---- 学歴 ----
= #L("学歴", "Education")
#for e in education.filter(e => e.at("cv", default: true) != false) {
  entry(strong(f(e, "name")), span(e), details: f(e, "details"))
}

// ---- 研究関心 ----
= #L("研究関心", "Research Interests")
#f(profile, "interests").join(L("，", ", "))

// ---- 受賞歴 ----
= #L("受賞歴", "Awards")
#for a in awards {
  entry(strong(f(a, "name")), ym(a.date), details: (f(a, "org"),))
}

// ---- フェローシップ・経済支援 ----
= #L("フェローシップ・経済支援", "Fellowships and Financial Support")
#for x in fellowships {
  let info = (f(x, "amount"), f(x, "note")).filter(v => v != none)
  entry(strong(f(x, "name")), span(x), details: if info.len() > 0 { (info.join(L("．", ". ")),) })
}

// ---- 進行中の研究 ----
= #L("進行中の研究", "Work in Progress")
#enum(..wip.map(w => {
  w.title
  if "coauthors" in w { " (with " + w.coauthors.join(", ", last: " and ") + ")" }
  // 英文の中なので，日本語版でも半角の括弧と区切りを使う
  // リンクは URL を出さず，ラベルを [Label] の形でクリックできるようにする
  if "links" in w {
    " "
    w.links.map(l => link(l.url, "[" + l.label + "]")).join(" ")
  }
}))

// ---- 学会発表 ----
#let SELF = ("伊藤晴人", "Haruto Ito")
// "Haruto Ito" → "Ito, H."
#let short-name(n) = {
  let p = n.split(" ")
  p.last() + ", " + p.first().first() + "."
}
#let bold-self(names, fmt) = names.map(n => if n in SELF { strong(fmt(n)) } else { fmt(n) })

// "Haruto Ito" → "H. Ito"（英語版で2人目以降の著者に使う）
#let initial-name(n) = {
  let p = n.split(" ")
  p.first().first() + ". " + p.last()
}
// 英語版の著者列：1人目は "Ito, H."，2人目以降は "K. Fujiwara"，最後は ", and"
#let en-authors(names) = {
  let xs = names.enumerate().map(((i, n)) => {
    let s = if i == 0 { short-name(n) } else { initial-name(n) }
    if n in SELF { strong(s) } else { s }
  })
  if xs.len() == 2 { xs.join(" and ") } else { xs.join(", ", last: ", and ") }
}

#let pres(p) = {
  let year = str(p.date).slice(0, 4)
  let upcoming = str(p.at("date_end", default: p.date)) >= today-iso
  let in-ja = p.at("language", default: "en") == "ja"
  if ja and in-ja {
    // 日本語版・和文の発表
    bold-self(p.authors, n => n).join("，")
    "（" + year + "）．" + p.title + "，" + p.event
    if "venue" in p { "，" + p.venue }
    "．"
    if upcoming { "（発表予定）" }
  } else if ja {
    // 日本語版・英文の発表（著者名は英語版と同じ書式）
    en-authors(p.authors)
    " (" + year + "). " + p.title + ", " + p.event
    if "venue" in p { ", " + p.venue }
    "."
    if upcoming { "（発表予定）" }
  } else {
    // 英語版：著者. "タイトル." 学会名（斜体）, 会場, 月 年. (注記)
    let parts = str(p.date).split("-")
    let when = months.at(int(parts.at(1)) - 1) + " " + parts.at(0)
    en-authors(f(p, "authors"))
    ". \u{201C}" + f(p, "title") + ".\u{201D} "
    emph(f(p, "event"))
    if "venue" in p { ", " + f(p, "venue") }
    ", " + when + "."
    let notes = ()
    if in-ja { notes.push("in Japanese") }
    if upcoming { notes.push("scheduled") }
    if notes.len() > 0 { " (" + notes.join("; ") + ")" }
  }
}

#let confs = presentations.filter(p => p.type == "conference").sorted(key: p => str(p.date))

= #L("学会発表", "Conference Presentations")
#if ja {
  // 日本語版：国内・国際に分けて古い順
  let domestic = confs.filter(p => p.at("language", default: "en") == "ja")
  let international = confs.filter(p => p.at("language", default: "en") != "ja")
  if domestic.len() > 0 [
    == 国内学会
    #enum(..domestic.map(pres))
  ]
  if international.len() > 0 [
    == 国際学会
    #enum(..international.map(pres))
  ]
} else {
  // 英語版：分けずに新しい順
  enum(..confs.rev().map(pres))
}

// ---- 教育活動 ----
= #L("教育活動", "Teaching Experience")
// term はリストで書くと行を分けて表示する（例：[2026年度, Aセメスター]）
#for t in teaching {
  let term = f(t, "term")
  if type(term) == array { term = term.join(linebreak()) }
  entry(strong(f(t, "name")), term, details: f(t, "details"))
}

// ---- 職歴 ----
= #L("インターンシップ・職歴", "Employment and Internships")
#for x in experience {
  entry(strong(f(x, "name")), span(x), details: f(x, "details"))
}

// ---- その他 ----
= #L("その他", "Other")
#L("所属学会：", "Memberships: ")#f(profile, "memberships").join(L("，", ", "))
