"""Esegue le regole di derivazione e registra in g:meta la provenienza (PROV-O) di ogni grafo derivato.
Uso: python scripts/run_rules.py data/rtfo-data.trig rules/rtfo-rules.ru data/rtfo-data-derived.trig"""
import sys, datetime
from rdflib import Dataset, URIRef, Literal, Namespace
from rdflib.namespace import RDF, RDFS, XSD, DCTERMS
PROV=Namespace('http://www.w3.org/ns/prov#'); D=Namespace('https://w3id.org/rtfo/data/'); G='https://w3id.org/rtfo/graph/'
FONTI=[URIRef(G+x) for x in ('rtfo','apparato-grasso')]
ds=Dataset(); ds.parse(sys.argv[1],format='trig')
before={str(g.identifier):len(g) for g in ds.graphs()}
start=datetime.datetime.now(datetime.timezone.utc).replace(microsecond=0)
ds.update(open(sys.argv[2],encoding='utf8').read())
end=datetime.datetime.now(datetime.timezone.utc).replace(microsecond=0)
meta=ds.graph(URIRef(G+'meta'))
act=D.derivazione; ga=D.GiuseppeArena; rules=URIRef('https://w3id.org/rtfo/rules/rtfo-rules.ru')
meta.add((act,RDF.type,PROV.Activity))
meta.add((act,RDFS.label,Literal('Applicazione delle regole di derivazione RTFO',lang='it'))); meta.add((act,RDFS.label,Literal('Application of the RTFO derivation rules',lang='en')))
meta.add((act,PROV.startedAtTime,Literal(start.isoformat(),datatype=XSD.dateTime))); meta.add((act,PROV.endedAtTime,Literal(end.isoformat(),datatype=XSD.dateTime)))
meta.add((act,PROV.wasAssociatedWith,ga)); meta.add((act,PROV.used,rules))
meta.add((rules,RDF.type,PROV.Plan)); meta.add((rules,RDFS.label,Literal('Regole di derivazione RTFO (SPARQL 1.1 Update)',lang='it')))
for c in FONTI: meta.add((act,PROV.used,c))
for g in ds.graphs():
    n=len(g); b=before.get(str(g.identifier),0); gid=g.identifier
    if n: print(f'{str(gid):60s} {b:6d} -> {n:6d}')
    if n and n!=b and gid not in FONTI and str(gid)!=G+'meta':
        meta.add((gid,RDF.type,PROV.Entity)); meta.add((gid,PROV.wasGeneratedBy,act)); meta.add((gid,PROV.wasAttributedTo,ga))
        meta.add((gid,PROV.wasDerivedFrom,URIRef(G+'rtfo')))
        rule=str(gid).split('/derivato/')[-1] if '/derivato/' in str(gid) else 'R4/R5'
        meta.add((gid,DCTERMS.description,Literal(f'Triple dedotte dalla regola {rule} ({n} triple), solo da attribuzioni di Giuseppe Arena.',lang='it')))
        meta.add((gid,DCTERMS.description,Literal(f'Triples inferred by rule {rule} ({n} triples), only from attributions by Giuseppe Arena.',lang='en')))
ds.bind('cao','https://w3id.org/cao/'); ds.bind('hico','http://purl.org/emmedi/hico/'); ds.bind('crit','https://w3id.org/rtfo/vocab/criterion/')
ds.serialize(sys.argv[3],format='trig')
