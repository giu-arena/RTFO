"""Test di RTFO. Uso (dalla cartella del pacchetto): python tests/run_tests.py data/rtfo-data-derived.trig [--aggiorna]
1) SHACL (deve essere conforme, nessuna Violation);
2) controlli di integrità (tests/controlli.py): ogni controllo deve dare 0 righe;
3) query di competenza (queries/*.rq): il numero di righe non deve scendere sotto quello registrato in tests/attesi.json.
Con --aggiorna registra i conteggi attuali come nuovi attesi."""
import sys, os, json, glob, subprocess
from rdflib import Dataset, Graph
from pyshacl import validate
sys.path.insert(0, os.path.dirname(__file__)); from controlli import PRE, CONTROLLI
ds=Dataset(default_union=True); ds.parse(sys.argv[1],format='trig')
ok=True
# 1. SHACL
data=Graph()
for g in ds.graphs():
    for t in g: data.add(t)
ont=Graph()
for f in ['ontology/rtfo.ttl','ontology/rtfo-vocabularies.ttl','ontology/rtfo-cao.ttl','ontology/imports/cidoc-7.1.3.rdf','ontology/imports/lrmoo-1.1.1.rdf']: ont.parse(f)
sg=Graph(); sg.parse('ontology/rtfo-shapes.ttl')
conf,rg,_=validate(data,shacl_graph=sg,ont_graph=ont,inference='rdfs',advanced=True,allow_warnings=True)
print(('OK   ' if conf else 'FAIL ')+'SHACL conforme'); ok&=conf
# 2. controlli
for nome,q in CONTROLLI.items():
    rows=list(ds.query(PRE+q)); good=len(rows)==0; ok&=good
    print(('OK   ' if good else 'FAIL ')+f'{nome}: {len(rows)}'+('' if good else '  es. '+', '.join(str(r[0]).split('/')[-1] for r in rows[:4])))
# 3. query di competenza
att_path='tests/attesi.json'; att=json.load(open(att_path)) if os.path.exists(att_path) else {}
now={}
for q in sorted(glob.glob('queries/*.rq')):
    n=os.path.basename(q); now[n]=len(list(ds.query(open(q,encoding='utf8').read())))
    if '--aggiorna' in sys.argv: print(f'     {n}: {now[n]} righe'); continue
    exp=att.get(n); good= exp is None or now[n]>=exp; ok&=good
    print(('OK   ' if good else 'FAIL ')+f'{n}: {now[n]} righe (attese almeno {exp})')
if '--aggiorna' in sys.argv: json.dump(now,open(att_path,'w'),indent=1); print('attesi aggiornati')
print('\nESITO:', 'tutti i test superati' if ok else 'ci sono test falliti'); sys.exit(0 if ok else 1)
