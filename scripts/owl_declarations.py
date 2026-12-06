# Dichiarazioni OWL per gli RDFS ufficiali di CIDOC CRM e LRMoo: senza di esse l'OWL API tratta
# domini, codomini e sottoproprieta' come semplici annotazioni e il reasoner non ne tiene conto.
import rdflib
from rdflib.namespace import RDF,RDFS,OWL
out=rdflib.Graph(); out.bind('owl',OWL)
O=rdflib.URIRef('https://w3id.org/rtfo/ontology/owl-declarations')
out.add((O,RDF.type,OWL.Ontology))
out.add((O,RDFS.comment,rdflib.Literal("Dichiarazioni OWL (classi, proprietà oggetto e datatype) per gli RDFS ufficiali di CIDOC CRM 7.1.3 e LRMoo 1.1.1. Non aggiunge assiomi: tipizza soltanto i termini perché i reasoner OWL ne usino domini, codomini e gerarchie.",lang='it')))
n=0
for f in ['ontology/imports/cidoc-7.1.3.rdf','ontology/imports/lrmoo-1.1.1.rdf']:
    g=rdflib.Graph(); g.parse(f)
    for c in g.subjects(RDF.type,RDFS.Class): out.add((c,RDF.type,OWL.Class)); n+=1
    for p in g.subjects(RDF.type,RDF.Property):
        rng=list(g.objects(p,RDFS.range))
        lit=any(r in (RDFS.Literal,) or str(r).startswith('http://www.w3.org/2001/XMLSchema#') for r in rng)
        out.add((p,RDF.type,OWL.DatatypeProperty if lit else OWL.ObjectProperty)); n+=1
out.serialize('ontology/imports/rtfo-owl-declarations.ttl',format='turtle'); print(n,'dichiarazioni')
