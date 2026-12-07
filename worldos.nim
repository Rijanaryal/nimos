# WORLDOS — browser interface written in Nim
# Build: nim js -d:release worldos.nim
# Output: worldos.js

import std/[dom, tables, strutils]

const styles = """
:root{color-scheme:dark;--bg:#070b14;--panel:#101827;--line:#26364d;--text:#eaf2ff;--muted:#8fa3c2;--blue:#7dd3fc;--violet:#a78bfa}
*{box-sizing:border-box}body{margin:0;background:radial-gradient(ellipse at 50% 0%,#182b48 0%,var(--bg) 52%);color:var(--text);font:15px/1.5 system-ui,-apple-system,Segoe UI,sans-serif;min-height:100vh}
header{display:flex;align-items:center;justify-content:space-between;padding:22px 5vw;border-bottom:1px solid #ffffff12;position:sticky;top:0;background:#070b14d9;backdrop-filter:blur(16px);z-index:3}
.brand{display:flex;gap:12px;align-items:center;font-weight:800;letter-spacing:.18em}.orb{width:34px;height:34px;border:1px solid var(--blue);border-radius:50%;box-shadow:0 0 25px #7dd3fc55;position:relative}.orb:after{content:"";position:absolute;inset:7px;border:1px solid var(--violet);border-radius:50%}
.tag{color:var(--muted);font-size:11px;letter-spacing:.15em}
main{max-width:1200px;margin:auto;padding:54px 24px 70px}.hero{text-align:center;margin-bottom:38px}.eyebrow{color:var(--blue);font-size:11px;letter-spacing:.22em;font-weight:700}
h1{font-size:clamp(38px,7vw,76px);line-height:1.02;letter-spacing:-.055em;margin:14px 0;background:linear-gradient(100deg,#fff,#9edfff 48%,#b8a5ff);background-clip:text;color:transparent}
.lead{color:var(--muted);max-width:590px;margin:0 auto 26px}
.search{display:flex;max-width:600px;margin:auto;background:#111c2d;border:1px solid var(--line);border-radius:16px;padding:7px;box-shadow:0 18px 60px #0005}
.search input{flex:1;min-width:0;background:transparent;border:0;color:var(--text);padding:12px 14px;outline:none}.search button{background:linear-gradient(135deg,#7dd3fc,#a78bfa);color:#07111e;border:0;border-radius:11px;padding:0 18px;font-weight:700;cursor:pointer}
.layout{display:grid;grid-template-columns:minmax(0,1.45fr) minmax(260px,.8fr);gap:18px}.panel{background:linear-gradient(145deg,#111b2cdd,#0b1220ee);border:1px solid var(--line);border-radius:22px;overflow:hidden}.panel-head{padding:20px 22px;border-bottom:1px solid #ffffff0c;display:flex;justify-content:space-between;align-items:center}.panel-head h2{font-size:14px;margin:0;letter-spacing:.04em}.panel-head span{color:var(--muted);font-size:11px}
.map{height:410px;position:relative;overflow:hidden;background:radial-gradient(ellipse at 50% 50%,#19324a 0%,#0a1423 65%)}.gridlines{position:absolute;inset:0;background-image:linear-gradient(#8ddcff0b 1px,transparent 1px),linear-gradient(90deg,#8ddcff0b 1px,transparent 1px);background-size:42px 42px;mask-image:radial-gradient(ellipse,#000 25%,transparent 78%)}
.ring{position:absolute;border:1px solid #7dd3fc22;border-radius:50%;left:50%;top:50%;transform:translate(-50%,-50%)}.ring.one{width:280px;height:280px}.ring.two{width:390px;height:390px}.ring.three{width:510px;height:510px}
.node{position:absolute;transform:translate(-50%,-50%);border:1px solid #7dd3fc55;background:#10263b;color:#dff5ff;border-radius:999px;padding:10px 15px;cursor:pointer;font-size:12px;white-space:nowrap;box-shadow:0 0 24px #7dd3fc16;transition:.2s}.node:hover,.node.active{background:#1d4261;border-color:var(--blue);box-shadow:0 0 28px #7dd3fc44;transform:translate(-50%,-50%) scale(1.07)}.node.center{left:50%;top:50%;padding:15px 20px;font-weight:800;font-size:14px;border-color:#a78bfa88;background:#251e48}.node.n1{left:25%;top:29%}.node.n2{left:76%;top:25%}.node.n3{left:79%;top:70%}.node.n4{left:28%;top:77%}.node.n5{left:50%;top:13%}
.detail{padding:22px}.detail h3{font-size:25px;margin:7px 0 12px}.detail p{color:var(--muted);font-size:13px}.chips{display:flex;flex-wrap:wrap;gap:8px;margin:18px 0}.chip{font-size:11px;border:1px solid var(--line);border-radius:99px;padding:6px 10px;color:#b8c9e2}.source{border-top:1px solid #ffffff10;padding-top:15px;color:#7187a6;font-size:11px}
.explore{display:grid;grid-template-columns:repeat(3,1fr);gap:12px;margin-top:18px}.tile{padding:17px;border:1px solid var(--line);border-radius:16px;background:#0e1726;cursor:pointer;text-align:left;color:var(--text);transition:.2s}.tile:hover{border-color:#7dd3fc77;transform:translateY(-2px)}.tile b{display:block;margin-bottom:5px}.tile small{color:var(--muted)}
footer{text-align:center;color:#637894;font-size:11px;margin-top:35px}
@media(max-width:760px){header{padding:16px 20px}.layout{grid-template-columns:1fr}.map{height:360px}.node{font-size:10px;padding:8px 10px}.node.n1{left:20%}.node.n2{left:78%}.node.n3{left:82%}.node.n4{left:19%}.explore{grid-template-columns:1fr}}
"""

type Knowledge = object
  name: string
  description: string
  tags: string

let knowledge = {
  "Nepal": Knowledge(name: "Nepal", description: "A starting point for exploring the country's geography, heritage, people, technology, and emerging ideas.", tags: "Himalayas · Culture · Innovation"),
  "Geography": Knowledge(name: "Geography", description: "Explore the Himalayas, river systems, landscapes, and how geography shapes communities and opportunity.", tags: "Mountains · Rivers · Climate"),
  "Culture": Knowledge(name: "Culture", description: "Discover languages, traditions, architecture, art, and the stories communities preserve across generations.", tags: "Heritage · Languages · Art"),
  "Technology": Knowledge(name: "Technology", description: "Follow Nepal's software ecosystem, digital services, research, startups, and emerging technology communities.", tags: "Software · Startups · Research"),
  "Future": Knowledge(name: "Future", description: "Explore ideas for sustainable development, education, infrastructure, and the next generation of innovation.", tags: "Ideas · Sustainability · Vision"),
  "Himalayas": Knowledge(name: "Himalayas", description: "A vast mountain system influencing climate, biodiversity, travel, and life across South Asia.", tags: "Mountains · Ecosystems · Earth")
}.toTable

proc renderDetail(key: string) =
  let item = knowledge.getOrDefault(key, knowledge["Nepal"])
  let detail = document.getElementById("detail")
  if detail != nil:
    detail.innerHTML = "<div class='eyebrow'>SELECTED KNOWLEDGE NODE</div><h3>" & item.name & "</h3><p>" & item.description & "</p><div class='chips'><span class='chip'>" & item.tags.replace(" · ", "</span><span class='chip'>") & "</span></div><div class='source'>WORLDOS CONCEPT NODE · Sources and references will be added in the next build.</div>"

proc selectNode(event: Event) =
  let target = cast[HTMLElement](event.target)
  if target != nil:
    let key = target.getAttribute("data-node")
    if key.len > 0:
      renderDetail(key)
      let nodes = document.querySelectorAll(".node")
      for i in 0 ..< nodes.length:
        cast[HTMLElement](nodes.item(i)).classList.remove("active")
      target.classList.add("active")

proc startSearch(event: Event) =
  event.preventDefault()
  let input = document.getElementById("query")
  if input != nil:
    let value = cast[HTMLInputElement](input).value.strip()
    if value.len > 0:
      renderDetail(value)
      let note = document.getElementById("search-note")
      if note != nil:
        note.innerText = "Exploration seed: " & value & " · Try clicking a map node."

proc init() =
  let style = document.createElement("style")
  style.innerHTML = styles
  document.head.appendChild(style)

  document.body.innerHTML = """
<header><div class="brand"><div class="orb"></div><span>WORLDOS</span></div><div class="tag">A LIVING KNOWLEDGE WORLD</div></header>
<main>
<section class="hero"><div class="eyebrow">EXPLORE · CONNECT · UNDERSTAND</div><h1>The world is<br>more connected.</h1><p class="lead">A living digital atlas of places, ideas, technology, and the connections that shape our future.</p>
<form class="search" id="search-form"><input id="query" placeholder="Search a place, idea, or discovery..." autocomplete="off"><button type="submit">Explore ↗</button></form><p id="search-note" class="tag" style="margin-top:12px">START WITH A NODE BELOW</p></section>
<section class="layout"><article class="panel"><div class="panel-head"><h2>KNOWLEDGE MAP</h2><span>DEMO · NEPAL REGION</span></div><div class="map"><div class="gridlines"></div><div class="ring one"></div><div class="ring two"></div><div class="ring three"></div>
<button class="node center active" data-node="Nepal">NEPAL</button><button class="node n1" data-node="Geography">Geography</button><button class="node n2" data-node="Culture">Culture</button><button class="node n3" data-node="Technology">Technology</button><button class="node n4" data-node="Future">Future</button><button class="node n5" data-node="Himalayas">Himalayas</button></div></article>
<aside class="panel"><div class="panel-head"><h2>DISCOVERY</h2><span>NODE 01</span></div><div id="detail" class="detail"><div class="eyebrow">SELECTED KNOWLEDGE NODE</div><h3>Nepal</h3><p>A starting point for exploring the country's geography, heritage, people, technology, and emerging ideas.</p><div class="chips"><span class="chip">Himalayas</span><span class="chip">Culture</span><span class="chip">Innovation</span></div><div class="source">WORLDOS CONCEPT NODE · Sources and references will be added in the next build.</div></div></aside></section>
<section class="explore"><button class="tile" data-node="Geography"><b>01 / Geography</b><small>Landscapes and natural systems</small></button><button class="tile" data-node="Culture"><b>02 / Culture</b><small>People, heritage, and stories</small></button><button class="tile" data-node="Technology"><b>03 / Technology</b><small>Ideas shaping tomorrow</small></button></section>
<footer>WORLDOS · A CONCEPT PROTOTYPE BUILT WITH NIM</footer>
</main>
"""
  document.addEventListener("click", selectNode)
  let form = document.getElementById("search-form")
  if form != nil:
    form.addEventListener("submit", startSearch)

when isMainModule:
  init()
