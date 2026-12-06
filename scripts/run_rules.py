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
import re
def blocco(s,i):
    """testo fra la graffa aperta in s[i] e la sua chiusa"""
    d=0
    for j in range(i,len(s)):
        if s[j]=='{': d+=1
        elif s[j]=='}':
            d-=1
            if d==0: return s[i+1:j],j
    raise ValueError('graffe')
def esegui(testo):
    """Esegue le regole una per una. Ogni INSERT { GRAPH G { T } } WHERE { W } è valutato come CONSTRUCT { T } WHERE { W }
    (per ogni valore di G se G è una variabile): stesso risultato di SPARQL Update, ma molto più veloce con rdflib."""
    pre='\n'.join(l for l in testo.splitlines() if l.startswith('PREFIX'))
    corpo='\n'.join(l for l in testo.splitlines() if not l.startswith('PREFIX') and not l.lstrip().startswith('#'))
    i=0
    while True:
        k=corpo.find('INSERT',i)
        if k<0: break
        a=corpo.index('{',k); tpl,e=blocco(corpo,a)
        w=corpo.index('WHERE',e); b=corpo.index('{',w); where,e2=blocco(corpo,b); i=e2+1
        if 'GRAPH ?out' in tpl: continue  # R7: eseguita da persistenza() qui sotto
        t0=datetime.datetime.now()
        for m in re.finditer(r'GRAPH\s+(\S+)\s*\{',tpl):
            gname=m.group(1); trip,_=blocco(tpl,m.end()-1)
            if gname.startswith('?'):
                vals=[r[0] for r in ds.query(pre+f'\nSELECT DISTINCT {gname} WHERE {{{where}}}') if r[0] is not None]
            else:
                vals=[None]
            for v in vals:
                wh=where if v is None else where+f'\nFILTER({gname} = <{v}>)'
                res=ds.query(pre+f'\nCONSTRUCT {{{trip}}} WHERE {{{wh}}}')
                if v is None:
                    gi=gname
                    for pfx,ns in [(l.split()[1][:-1],l.split()[2].strip('<>')) for l in pre.splitlines()]:
                        if gi.startswith(pfx+':'): gi=ns+gi[len(pfx)+1:]
                    v=gi.strip('<>')
                G=ds.graph(URIRef(v))
                for t in res: G.add(t)
        print(f'  regola {tpl.strip()[:50]!r}: {(datetime.datetime.now()-t0).seconds} s',file=sys.stderr,flush=True)
def persistenza():
    """R7, la stessa regola del file rtfo-rules.ru (che resta la definizione), eseguita in Python perché in rdflib
    la versione SPARQL richiede alcuni minuti per ogni passaggio fra stadi."""
    R=Namespace('https://w3id.org/rtfo/ontology#'); CRM=Namespace('http://www.cidoc-crm.org/cidoc-crm/')
    HICO=Namespace('http://purl.org/emmedi/hico/'); Dn='https://w3id.org/rtfo/data/'
    rt=ds.graph(URIRef(G+'rtfo'))
    CL={R.StateRelation,R.TraitRelation,R.HumanRelation,R.EventRelation,R.ChapterRelation}
    prev={n:p for n,p in rt.subject_objects(R.evolvesFrom)}
    stadi=set(prev)|set(prev.values())
    stadi={s for s in stadi if (s,RDF.type,R.CompleteExpression) in rt}  # l'inerzia vale fra testi completi, non dagli appunti
    prev={n:p for n,p in prev.items() if n in stadi and p in stadi}
    att={s:{a for a in ds.graph(s).subjects(R.inStage,s)} for s in stadi}
    def in_stadio(x,s): return x in att[s]
    def menzionata(y,s):
        g=ds.graph(s); return any((b,R.hasSubject,y) in g or (b,R.hasObject,y) in g for b in att[s])
    A={a for a in rt.subjects(CRM.P14_carried_out_by,URIRef(Dn+'GiuseppeArena')) if set(rt.objects(a,RDF.type))&CL}
    valide={s:set(att[s]) for s in stadi}
    # stadio di un'operazione: lo stadio delle sue fonti e degli oggetti che usa (rtfo:hasSource, crm:P16_used_specific_object)
    def stadi_op(op):
        out=set()
        for pr in (R.hasSource,CRM.P16_used_specific_object):
            for x in rt.objects(op,pr):
                for gg in ds.graphs():
                    out|=set(gg.objects(x,R.inStage))
        return out
    # ordine dei passaggi lungo la catena
    ordine=[];fatti=set(stadi)-set(prev)
    while len(ordine)<len(prev):
        for n,p in prev.items():
            if p in fatti and n not in fatti: ordine.append((p,n)); fatti.add(n)
    n_tot=0
    for p,n in ordine:
        nk=str(n)[len(Dn):]; out=ds.graph(URIRef(G+'derivato/R7/'+nk))
        ni=next((l for l in rt.objects(n,RDFS.label) if l.language=='it'),nk); ne=next((l for l in rt.objects(n,RDFS.label) if l.language=='en'),nk)
        for a0 in sorted(valide[p]&A):
            if a0 in att[n]: continue
            s=rt.value(a0,R.hasSubject); o=rt.value(a0,R.hasObject); blocca=False
            for op in rt.subjects(R.overridesAttribution,a0):
                for m in rt.objects(op,R.modifiesAttribution):
                    so=stadi_op(op)
                    if n in so or p in so or in_stadio(m,n) or in_stadio(m,p) or not any(in_stadio(m,x) for x in stadi): blocca=True
            for op in rt.subjects(R.transformsEntity,None):
                for x in rt.objects(op,R.transformsEntity):
                    if x not in (s,o): continue
                    for y in rt.objects(op,R.yieldsEntity):
                        so=stadi_op(op)
                        if n in so or p in so or menzionata(y,n) or not any(menzionata(y,z) for z in stadi): blocca=True
            if blocca: continue
            a2=URIRef(str(a0)+'__'+nk)
            for c in set(rt.objects(a0,RDF.type))&CL: out.add((a2,RDF.type,c))
            for pr in (R.hasSubject,R.hasObject,R.assignsRelationPropertyOfType,R.hasSource,HICO.hasInterpretationCriterion):
                for v in rt.objects(a0,pr): out.add((a2,pr,v))
            out.add((a2,R.inStage,n)); out.add((a2,CRM.P14_carried_out_by,URIRef(Dn+'GiuseppeArena')))
            out.add((a2,PROV.wasDerivedFrom,a0)); out.add((a2,R.inferredByPersistence,Literal(True)))
            li=next((l for l in rt.objects(a0,RDFS.label) if l.language=='it'),str(a0)); le=next((l for l in rt.objects(a0,RDFS.label) if l.language=='en'),str(a0))
            out.add((a2,RDFS.label,Literal(f'{li} ({ni}, ereditata per persistenza)',lang='it')))
            out.add((a2,RDFS.label,Literal(f'{le} ({ne}, inherited by persistence)',lang='en')))
            valide[n].add(a0); n_tot+=1
        print(f'  R7 {str(p)[len(Dn):]} -> {nk}: {len(out)} triple',file=sys.stderr)
esegui(open(sys.argv[2],encoding='utf8').read())
persistenza()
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
        if rule.startswith('R7'):
            meta.add((gid,DCTERMS.description,Literal(f'Attribuzioni di Giuseppe Arena ereditate per persistenza (regola R7, inferenza rivedibile a mondo chiuso): {n} triple.',lang='it')))
            meta.add((gid,DCTERMS.description,Literal(f'Attributions by Giuseppe Arena inherited by persistence (rule R7, defeasible closed-world inference): {n} triples.',lang='en')))
        else:
            meta.add((gid,DCTERMS.description,Literal(f'Triple dedotte dalle regole {rule} ({n} triple), dalle attribuzioni di Giuseppe Arena e dalle menzioni (g:menzioni).',lang='it')))
            meta.add((gid,DCTERMS.description,Literal(f'Triples inferred by rules {rule} ({n} triples), from the attributions by Giuseppe Arena and from the mentions (g:menzioni).',lang='en')))
ds.bind('cao','https://w3id.org/cao/'); ds.bind('hico','http://purl.org/emmedi/hico/'); ds.bind('crit','https://w3id.org/rtfo/vocab/criterion/')
ds.serialize(sys.argv[3],format='trig')
