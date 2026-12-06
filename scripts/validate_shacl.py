"""Valida i dati con le forme SHACL di RTFO.
Uso (dalla cartella del pacchetto): python scripts/validate_shacl.py data/rtfo-data-derived.trig rapporto_shacl.txt"""
import sys, collections
from rdflib import Dataset, Graph
from rdflib.namespace import Namespace
from pyshacl import validate
ds=Dataset(); ds.parse(sys.argv[1],format='trig')
data=Graph()
for g in ds.graphs():
    for t in g: data.add(t)
ont=Graph()
for f in ['ontology/rtfo.ttl','ontology/rtfo-cao.ttl','ontology/rtfo-vocabularies.ttl','ontology/imports/cidoc-7.1.3.rdf','ontology/imports/lrmoo-1.1.1.rdf']: ont.parse(f)
sg=Graph(); sg.parse('ontology/rtfo-shapes.ttl')
conforms, rg, txt = validate(data, shacl_graph=sg, ont_graph=ont, inference='rdfs', advanced=True, allow_warnings=True)
open(sys.argv[2],'w',encoding='utf8').write(txt)
SH=Namespace('http://www.w3.org/ns/shacl#')
c=collections.Counter(); ex=collections.defaultdict(list)
for r in rg.subjects(SH.resultSeverity,None):
    sev=str(rg.value(r,SH.resultSeverity)).split('#')[-1]; msg=str(rg.value(r,SH.resultMessage)); node=str(rg.value(r,SH.focusNode)).split('/')[-1]
    c[(sev,msg)]+=1; ex[(sev,msg)].append(node)
print('conforme:',conforms)
for (sev,msg),n in sorted(c.items()): print(f'{sev:9s} {n:4d}  {msg[:110]}  es: {", ".join(sorted(ex[(sev,msg)])[:4])}')
