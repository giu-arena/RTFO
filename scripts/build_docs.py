"""Documentazione HTML di RTFO (bilingue it/en) per GitHub Pages.
Scrive docs/ontology/indice-bilingue.html dai moduli in ontology/ e dai dati pubblicati (conteggi d'uso).
Uso (dalla cartella del pacchetto): python scripts/build_docs.py"""
import os, html, collections, re
from rdflib import Graph, Dataset, URIRef, RDF, RDFS, OWL, Namespace, Literal
SKOS=Namespace('http://www.w3.org/2004/02/skos/core#'); SH=Namespace('http://www.w3.org/ns/shacl#'); DCT=Namespace('http://purl.org/dc/terms/')
R='https://w3id.org/rtfo/ontology#'; O='ontology/'
core=Graph(); core.parse(O+'rtfo.ttl'); cao=Graph(); cao.parse(O+'rtfo-cao.ttl')
voc=Graph(); voc.parse(O+'rtfo-vocabularies.ttl'); shp=Graph(); shp.parse(O+'rtfo-shapes.ttl')
T=core+cao
ds=Dataset(default_union=True); ds.parse('data/rtfo-data-derived.trig',format='trig')
inst=collections.Counter(o for s,o in ds.subject_objects(RDF.type)); use=collections.Counter(p for s,p,o in ds.triples((None,None,None)))
PFX=[(R,'rtfo:'),('http://www.cidoc-crm.org/cidoc-crm/','crm:'),('http://iflastandards.info/ns/lrm/lrmoo/','lrmoo:'),('https://www.ica.org/standards/RiC/ontology#','rico:'),
     ('https://w3id.org/cao/','cao:'),('http://www.w3.org/2000/01/rdf-schema#','rdfs:'),('http://www.w3.org/2001/XMLSchema#','xsd:'),('http://www.w3.org/2002/07/owl#','owl:'),
     ('http://www.w3.org/ns/prov#','prov:'),('https://w3id.org/rtfo/vocab/','vocab:'),('http://www.w3.org/2004/02/skos/core#','skos:')]
EXT={'crm:':'https://cidoc-crm.org/Entity/{}/version-7.1.3','lrmoo:':'https://repository.ifla.org/handle/20.500.14598/3677'}
def q(x):
    s=str(x)
    for p,n in PFX:
        if s.startswith(p): return n+s[len(p):]
    return s
def e(s): return html.escape(str(s))
def link(x):
    s=str(x);
    if s.startswith(R): return f'<a href="#{s[len(R):]}"><code>{e(q(x))}</code></a>'
    return f'<a href="{e(s)}"><code>{e(q(x))}</code></a>'
def lab(g,x,lang):
    for l in g.objects(x,RDFS.label):
        if getattr(l,'language',None)==lang: return str(l)
    return ''
def defs(g,x,lang): return [str(d) for d in g.objects(x,SKOS.definition) if getattr(d,'language',None)==lang]
def notes(g,x): return [str(d) for d in list(g.objects(x,SKOS.scopeNote))+list(g.objects(x,RDFS.comment))]
cls=sorted({c for c in T.subjects(RDF.type,OWL.Class) if str(c).startswith(R)},key=lambda c:str(c).lower())
ops=sorted({p for p in T.subjects(RDF.type,OWL.ObjectProperty) if str(p).startswith(R)},key=lambda c:str(c).lower())
dps=sorted({p for p in T.subjects(RDF.type,OWL.DatatypeProperty) if str(p).startswith(R)},key=lambda c:str(c).lower())
ont=URIRef('https://w3id.org/rtfo/ontology')
meta={k:[str(v) for v in core.objects(ont,p)] for k,p in [('ver',OWL.versionInfo),('viri',OWL.versionIRI),('prior',OWL.priorVersion),('lic',DCT.license),('cit',DCT.bibliographicCitation),('mod',DCT.modified),('creator',DCT.creator)]}
desc_it=[str(d) for d in core.objects(ont,DCT.description) if d.language=='it'][0]; desc_en=[str(d) for d in core.objects(ont,DCT.description) if d.language=='en'][0]
# albero delle classi
children=collections.defaultdict(list)
for c in cls:
    sups=[s for s in T.objects(c,RDFS.subClassOf) if str(s).startswith(R)]
    if not sups: children[None].append(c)
    for s in sups: children[s].append(c)
def tree(node,seen=()):
    out='<ul>'
    for c in sorted(children[node],key=lambda c:str(c).lower()):
        if c in seen: continue
        out+=f'<li>{link(c)} <span class="it">{e(lab(T,c,"it"))}</span>'+(tree(c,seen+(c,)) if children[c] else '')+'</li>'
    return out+'</ul>'
def entry(x,kind):
    loc=str(x)[len(R):]
    h=f'<section class="term" id="{e(loc)}"><h3><code>rtfo:{e(loc)}</code> <span class="kind">{kind}</span></h3>'
    h+=f'<p class="labels"><span lang="en">{e(lab(T,x,"en"))}</span> · <span lang="it">{e(lab(T,x,"it"))}</span></p>'
    h+=f'<p class="iri">IRI: <code>{e(str(x))}</code></p>'
    for d in defs(T,x,'en'): h+=f'<p lang="en"><strong>EN</strong> {e(d)}</p>'
    for d in defs(T,x,'it'): h+=f'<p lang="it"><strong>IT</strong> {e(d)}</p>'
    for n in notes(T,x): h+=f'<p class="note">{e(n)}</p>'
    rows=[]
    if kind=='class':
        sup=[s for s in T.objects(x,RDFS.subClassOf) if isinstance(s,URIRef)]
        if sup: rows.append(('Superclasses',', '.join(link(s) for s in sup)))
        sub=sorted(T.subjects(RDFS.subClassOf,x),key=str)
        if sub: rows.append(('Subclasses',', '.join(link(s) for s in sub)))
        eq=list(T.objects(x,OWL.equivalentClass))+list(T.objects(x,SKOS.closeMatch))+list(T.objects(x,SKOS.exactMatch))
        if eq: rows.append(('Matches',', '.join(link(s) for s in eq if isinstance(s,URIRef))))
        dom=sorted(T.subjects(RDFS.domain,x),key=str); rng=sorted(T.subjects(RDFS.range,x),key=str)
        if dom: rows.append(('Domain of',', '.join(link(s) for s in dom)))
        if rng: rows.append(('Range of',', '.join(link(s) for s in rng)))
        rows.append(('Instances in the case study',str(inst.get(x,0))))
    else:
        for lbl,p in (('Domain',RDFS.domain),('Range',RDFS.range),('Subproperty of',RDFS.subPropertyOf),('Inverse',OWL.inverseOf)):
            v=[s for s in T.objects(x,p) if isinstance(s,URIRef)]
            if lbl=='Inverse': v+= [s for s in T.subjects(OWL.inverseOf,x)]
            if v: rows.append((lbl,', '.join(link(s) for s in sorted(set(v),key=str))))
        rows.append(('Uses in the case study',str(use.get(x,0))))
    h+='<dl>'+''.join(f'<dt>{e(a)}</dt><dd>{b}</dd>' for a,b in rows)+'</dl></section>'
    return h
# vocabolari
vhtml=''
for sch in sorted(set(voc.subjects(RDF.type,SKOS.ConceptScheme)),key=str):
    vhtml+=f'<h3 id="v-{e(str(sch).rstrip("/").split("/")[-1])}"><code>{e(str(sch))}</code> — {e(lab(voc,sch,"en") or next((str(l) for l in voc.objects(sch,SKOS.prefLabel) if l.language=="en"),""))} · {e(next((str(l) for l in voc.objects(sch,SKOS.prefLabel) if l.language=="it"),""))}</h3><table><tr><th>Concept</th><th>EN</th><th>IT</th><th>Broader</th><th>Definition</th></tr>'
    for c in sorted(voc.subjects(SKOS.inScheme,sch),key=str):
        pl=lambda l: next((str(x) for x in voc.objects(c,SKOS.prefLabel) if x.language==l),'')
        br=', '.join(q(b) for b in voc.objects(c,SKOS.broader))
        df=' '.join(str(d) for d in voc.objects(c,SKOS.definition))
        vhtml+=f'<tr><td><code>{e(q(c))}</code></td><td>{e(pl("en"))}</td><td>{e(pl("it"))}</td><td>{e(br)}</td><td>{e(df)}</td></tr>'
    vhtml+='</table>'
# SHACL
shtml='<table><tr><th>Shape</th><th>Target</th><th>Messages</th></tr>'
for s in sorted(set(shp.subjects(RDF.type,SH.NodeShape)),key=str):
    tg=', '.join(q(t) for t in list(shp.objects(s,SH.targetClass))+list(shp.objects(s,SH.targetSubjectsOf)))
    msgs=[str(m) for m in shp.objects(s,SH.message)]+[str(m) for pr in shp.objects(s,SH.property) for m in shp.objects(pr,SH.message)]
    shtml+=f'<tr><td><code>{e(str(s).split("#")[-1])}</code></td><td>{e(tg)}</td><td>{"<br>".join(e(m) for m in msgs)}</td></tr>'
shtml+='</table>'
CSS='''
:root{--bg:#fbfaf7;--fg:#1d1b18;--mut:#6b655c;--acc:#7a2e1c;--line:#e4dfd5;--card:#ffffff;--code:#f3efe7}
@media (prefers-color-scheme:dark){:root{--bg:#161513;--fg:#ece8e1;--mut:#a39d93;--acc:#e28d6c;--line:#33302b;--card:#1e1c19;--code:#26231f}}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--fg);font:16px/1.6 Georgia,"Iowan Old Style",serif}
header,main,footer{max-width:960px;margin:0 auto;padding:0 16px}header{padding-top:40px;border-bottom:1px solid var(--line)}
h1{font-size:2.1rem;margin:.2em 0}h2{margin-top:2.2em;border-bottom:1px solid var(--line);padding-bottom:.2em}h3{margin-bottom:.2em}
a{color:var(--acc)}code{font:0.88em ui-monospace,SFMono-Regular,Menlo,monospace;background:var(--code);padding:0 .25em;border-radius:3px}
.kind{font:600 .72rem system-ui,sans-serif;text-transform:uppercase;letter-spacing:.06em;color:var(--mut);margin-left:.4em}
.term{background:var(--card);border:1px solid var(--line);border-radius:8px;padding:12px 18px;margin:14px 0}
.labels{margin:.1em 0;color:var(--mut)}.iri{font-size:.85rem;color:var(--mut);overflow-wrap:anywhere}.note{font-size:.92rem;color:var(--mut)}
dl{display:grid;grid-template-columns:max-content 1fr;gap:.2em 1em;font-size:.93rem}dt{color:var(--mut)}dd{margin:0;overflow-wrap:anywhere}
table{border-collapse:collapse;width:100%;font-size:.88rem;display:block;overflow-x:auto}th,td{border-bottom:1px solid var(--line);padding:4px 8px;text-align:left;vertical-align:top}
.meta{display:grid;grid-template-columns:max-content 1fr;gap:.2em 1em;font-size:.95rem}.it{color:var(--mut);font-size:.9em}
nav ul{columns:2;font-size:.92rem}ul ul{margin:0}.toc a{text-decoration:none}footer{color:var(--mut);font-size:.85rem;padding:40px 16px}
@media(max-width:600px){nav ul{columns:1}dl,.meta{grid-template-columns:1fr}}'''
idx=lambda xs:'<p class="toc">'+' · '.join(f'<a href="#{e(str(x)[len(R):])}">{e(str(x)[len(R):])}</a>' for x in xs)+'</p>'
page=f'''<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>RTFO — Real-To-Fictional Ontology</title><style>{CSS}</style>
<link rel="alternate" type="text/turtle" href="rtfo.ttl"><link rel="alternate" type="application/rdf+xml" href="rtfo.owl"><link rel="alternate" type="application/ld+json" href="rtfo.jsonld"></head><body>
<header><p class="kind">Ontology documentation · documentazione</p><h1>Real-To-Fictional Ontology (RTFO)</h1>
<div class="meta"><span>IRI</span><code>https://w3id.org/rtfo/ontology</code><span>Version</span><span>{e(meta["ver"][0])} — <code>{e(meta["viri"][0])}</code></span>
<span>Prior version</span><code>{e(meta["prior"][0])}</code><span>Author</span><span>{e(str(core.value(URIRef(meta["creator"][0]),RDFS.label) or meta["creator"][0]))} (<a href="{e(meta["creator"][0])}">{e(meta["creator"][0])}</a>)</span><span>Modified</span><span>{e(meta["mod"][0])}</span>
<span>License</span><a href="{e(meta["lic"][0])}">CC BY 4.0</a><span>Cite</span><span>{e(meta["cit"][0])}</span>
<span>Download</span><span><a href="rtfo.ttl">Turtle</a> · <a href="rtfo.owl">RDF/XML</a> · <a href="rtfo.jsonld">JSON-LD</a> · <a href="rtfo.nt">N-Triples</a> · <a href="rtfo-full.ttl">full (Protégé)</a></span></div>
<p lang="en">{e(desc_en)}</p><p lang="it" class="it">{e(desc_it)}</p></header>
<main><nav><h2>Contents</h2><ul><li><a href="#modules">Modules</a></li><li><a href="#hierarchy">Class hierarchy</a></li><li><a href="#classes">Classes ({len(cls)})</a></li>
<li><a href="#objprops">Object properties ({len(ops)})</a></li><li><a href="#dataprops">Datatype properties ({len(dps)})</a></li><li><a href="#vocabs">Vocabularies</a></li><li><a href="#shapes">SHACL shapes</a></li><li><a href="#model">Modelling notes</a></li></ul></nav>
<h2 id="modules">Modules</h2><table><tr><th>Module</th><th>IRI</th><th>File</th><th>Content</th></tr>
<tr><td>Core</td><td><code>https://w3id.org/rtfo/ontology</code></td><td><a href="rtfo.ttl">rtfo.ttl</a></td><td>classes and properties; imports CIDOC CRM 7.1.3, LRMoo 1.1.1, RiC-O 1.1</td></tr>
<tr><td>Vocabularies</td><td><code>https://w3id.org/rtfo/vocab</code></td><td><a href="rtfo-vocabularies.ttl">rtfo-vocabularies.ttl</a></td><td>SKOS schemes: operations on fictional entities and on the text, narratological categories, interpretation criteria, genetic roles, reading causes</td></tr>
<tr><td>Critical apparatus</td><td><code>https://w3id.org/rtfo/ontology/cao</code></td><td><a href="rtfo-cao.ttl">rtfo-cao.ttl</a></td><td>Critical Apparatus Ontology terms used, and RTFO reading properties</td></tr>
<tr><td>Shapes</td><td><code>https://w3id.org/rtfo/shapes</code></td><td><a href="rtfo-shapes.ttl">rtfo-shapes.ttl</a></td><td>SHACL validation (Violation, Warning, Info)</td></tr>
<tr><td>Alignments</td><td><code>https://w3id.org/rtfo/align/…</code></td><td><a href="alignments/rtfo-align-cao.ttl">CAO</a>, <a href="alignments/rtfo-align-geno.ttl">genetic criticism</a>, <a href="alignments/rtfo-align-prov.ttl">PROV-O</a>, <a href="alignments/rtfo-align-rico.ttl">RiC-O</a>, <a href="alignments/rtfo-v1.0-mapping.ttl">v1.0 → v1.1</a></td><td>mappings to related vocabularies; terms of v1.0 replaced in v1.1</td></tr>
<h2 id="hierarchy">Class hierarchy</h2>{tree(None)}
<h2 id="classes">Classes</h2>{idx(cls)}{"".join(entry(c,"class") for c in cls)}
<h2 id="objprops">Object properties</h2>{idx(ops)}{"".join(entry(p,"object property") for p in ops)}
<h2 id="dataprops">Datatype properties</h2>{idx(dps)}{"".join(entry(p,"datatype property") for p in dps)}
<h2 id="vocabs">Vocabularies</h2>{vhtml}
<h2 id="shapes">SHACL shapes</h2>{shtml}
<h2 id="model">Modelling notes</h2>
<p lang="en"><strong>Factoids.</strong> Every interpretive statement is a <code>crm:E13_Attribute_Assignment</code> (subclasses <code>rtfo:StateRelation</code>, <code>rtfo:SimilarityRelation</code>, <code>rtfo:DerivationAssignment</code>…) with subject (<code>rtfo:hasSubject</code>), object (<code>rtfo:hasObject</code>), source (<code>rtfo:hasSource</code>), the person who holds it (<code>crm:P14_carried_out_by</code>) and the criterion it rests on (<code>hico:hasInterpretationCriterion</code>: stated in the source, contemporary document, later testimony, critical interpretation). Attributions by different scholars coexist; derived shortcuts (<code>rtfo:evolvesTo</code>, <code>rtfo:isAvantTextOf</code>, <code>rtfo:isFictionalAnalogOf</code>) are generated by the SPARQL rules only from the attributions of the author of the dataset.</p>
<p lang="en"><strong>Stages.</strong> Each genetic stage (notes, manuscript A, typescript dA, the two 1950 editions) is an <code>lrmoo:F2_Expression</code> of the work, linked by <code>rtfo:evolvesFrom</code>; materials point to their stage with <code>rtfo:inStage</code>. The rules copy into a graph named after each expression the attributions attested at that stage. <code>rtfo:TextModificationEvent</code> records an operation as a comparison between a starting and a resulting attribution (retention, alteration, transfer, reversion, invention).</p>
<p lang="en"><strong>Apparatus.</strong> Each apparatus entry of the critical edition is a <code>cao:VariationUnit</code> with one <code>cao:Reading</code> per witness and phase; the apparatus note of the edition is kept with <code>crm:P3_has_note</code>. Entries whose reading order could not be derived safely carry <code>rtfo:apparatusWarning</code>.</p>
</main><footer>Generated from the ontology files by <code>scripts/build_docs.py</code>. RTFO {e(meta["ver"][0])}.</footer></body></html>'''
os.makedirs('docs/ontology',exist_ok=True)
open('docs/ontology/indice-bilingue.html','w',encoding='utf-8').write(page)
print('classi',len(cls),'prop. oggetto',len(ops),'prop. dato',len(dps),'KB',len(page)//1024)
