"""Pagine di documentazione standard (pyLODE, profilo OntPub) in inglese e in italiano.
Uso (dalla cartella del pacchetto): python scripts/build_pylode.py"""
import subprocess, sys, os, tempfile
from rdflib import Graph, Literal
from rdflib.namespace import RDFS, SKOS, DCTERMS
os.makedirs('docs/ontology',exist_ok=True)
LANGP={RDFS.label,DCTERMS.title,SKOS.prefLabel,SKOS.definition,RDFS.comment,DCTERMS.description,SKOS.historyNote,SKOS.editorialNote,SKOS.scopeNote}
def onelang(src,lang,out):
    g=Graph().parse(src)
    for s,p,o in list(g):
        if p in LANGP and isinstance(o,Literal) and o.language and o.language!=lang: g.remove((s,p,o))
    g.serialize(out,format='turtle')
for lang,suffix in (('en',''),('it','-it')):
    for src,name,prof in (('ontology/rtfo.ttl','index','ontpub'),('ontology/rtfo-cao.ttl','cao','ontpub'),('ontology/rtfo-vocabularies.ttl','vocab','vocpub')):
        tmp=tempfile.mktemp(suffix='.ttl'); onelang(src,lang,tmp)
        out=f'docs/ontology/{name}{suffix}.html'
        subprocess.run([sys.executable,'-m','pylode',tmp,'-p',prof,'-c','true','-s','true','-o',out],check=True)
        os.remove(tmp); print(out)
