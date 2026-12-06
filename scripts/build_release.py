"""Rigenera i file derivati dell'ontologia e il file unico ontologia + dati.
Uso (dalla cartella del pacchetto): python scripts/build_release.py
  ontology/rtfo.owl, rtfo.jsonld, rtfo.nt      il modulo principale in altri formati
  ontology/rtfo-full.ttl, rtfo-full.owl        modulo principale, apparato, vocabolari, allineamenti e dichiarazioni OWL insieme (per Protégé)
  rtfo-ontologia-e-dati.ttl                    ontologia completa e dati (tutti i grafi uniti) in un solo file Turtle
  rtfo-popolata.ttl                            versione popolata per Protégé: ontologia, CIDOC CRM e LRMoo inclusi (senza owl:imports),
                                               dati di ricerca e inferenze delle regole, senza l'apparato"""
from rdflib import Graph, Dataset, URIRef, Literal
from rdflib.namespace import RDF, OWL, DCTERMS, XSD, RDFS
O='ontology/'
core=Graph(); core.parse(O+'rtfo.ttl')
for fmt,ext in (('xml','owl'),('json-ld','jsonld'),('nt','nt')): core.serialize(O+'rtfo.'+ext,format=fmt)
full=Graph()
for p,n in core.namespaces(): full.bind(p,n)
for f in ['rtfo.ttl','rtfo-cao.ttl','rtfo-vocabularies.ttl','alignments/rtfo-align-cao.ttl','alignments/rtfo-align-geno.ttl','alignments/rtfo-align-prov.ttl','alignments/rtfo-align-rico.ttl','imports/rtfo-owl-declarations.ttl']:
    g=Graph(); g.parse(O+f)
    for p,n in g.namespaces(): full.bind(p,n,override=False)
    for t in g:
        if t[1]==RDF.type and t[2]==OWL.Ontology and str(t[0])!='https://w3id.org/rtfo/ontology': continue
        full.add(t)
# le intestazioni dei moduli restano nei file dei moduli: nel file unico vale l'intestazione principale
for s in [s for s in full.subjects() if str(s) in ('https://w3id.org/rtfo/vocab','https://w3id.org/rtfo/ontology/cao','https://w3id.org/rtfo/ontology/owl-declarations') or str(s).startswith('https://w3id.org/rtfo/align/')]:
    for t in list(full.triples((s,None,None))): full.remove(t)
full.serialize(O+'rtfo-full.ttl',format='turtle'); full.serialize(O+'rtfo-full.owl',format='xml')
ds=Dataset(); ds.parse('data/rtfo-data.trig',format='trig')
all_=Graph()
for p,n in full.namespaces(): all_.bind(p,n)
for p,n in ds.namespaces(): all_.bind(p,n,override=False)
for t in full: all_.add(t)
for s,p,o,g in ds.quads((None,None,None,None)): all_.add((s,p,o))
all_.serialize('rtfo-ontologia-e-dati.ttl',format='turtle')
print('rtfo.ttl',len(core),'| rtfo-full',len(full),'| ontologia e dati',len(all_))

# versione popolata per Protégé (5/12/2026)
pop=Graph()
for p,n in all_.namespaces(): pop.bind(p,n)
for t in full: pop.add(t)
for f in ['imports/cidoc-7.1.3.rdf','imports/lrmoo-1.1.1.rdf']:
    g=Graph(); g.parse(O+f)
    for t in g:
        if t[1]==RDF.type and t[2]==OWL.Ontology: continue
        if t[1] in (OWL.imports,OWL.versionIRI,OWL.versionInfo): continue
        pop.add(t)
ont=URIRef('https://w3id.org/rtfo/ontology')
for o in list(pop.objects(ont,OWL.imports)): pop.remove((ont,OWL.imports,o))
dd=Dataset(); dd.parse('data/rtfo-data-derived.trig',format='trig')
for s,p,o,g in dd.quads((None,None,None,None)):
    if str(g)=='https://w3id.org/rtfo/graph/apparato-grasso': continue
    if isinstance(o,Literal) and o.datatype==XSD.date: o=Literal(str(o)+'T00:00:00',datatype=XSD.dateTime)
    pop.add((s,p,o))
# individui dichiarati come owl:NamedIndividual (OWL 2: Protégé li elenca e li tratta come individui)
for x in set(s for s,p,o,g in dd.quads((None,RDF.type,None,None)) if str(g)!="https://w3id.org/rtfo/graph/apparato-grasso"):
    if isinstance(x,URIRef) and not set(pop.objects(x,RDF.type))&{OWL.Class,OWL.ObjectProperty,OWL.DatatypeProperty,OWL.AnnotationProperty,OWL.Ontology,OWL.Restriction}: pop.add((x,RDF.type,OWL.NamedIndividual))
pop.add((ont,RDFS.comment,Literal("Versione popolata (rtfo-popolata.ttl): ontologia, vocabolari, modulo CAO, CIDOC CRM 7.1.3 e LRMoo 1.1.1 inclusi senza owl:imports, dati di ricerca (g:rtfo) e inferenze delle regole R0–R5, senza l'apparato di Grasso. I dati di riferimento restano in data/rtfo-data.trig.","it")))
pop.add((ont,RDFS.comment,Literal("Populated version (rtfo-popolata.ttl): ontology, vocabularies, CAO module, CIDOC CRM 7.1.3 and LRMoo 1.1.1 included without owl:imports, research data (g:rtfo) and the inferences of rules R0–R5, without Grasso's apparatus. The reference data remain in data/rtfo-data.trig.","en")))
pop.serialize('rtfo-popolata.ttl',format='turtle')
print('rtfo-popolata',len(pop))
