# Controlli di integrità RTFO: ogni voce è una SELECT che deve restituire 0 righe.
PRE = """PREFIX rtfo: <https://w3id.org/rtfo/ontology#>
PREFIX crm: <http://www.cidoc-crm.org/cidoc-crm/>
PREFIX rdfs: <http://www.w3.org/2000/01/rdf-schema#>
PREFIX hico: <http://purl.org/emmedi/hico/>
PREFIX d: <https://w3id.org/rtfo/data/>
PREFIX cao: <https://w3id.org/cao/>
PREFIX rdf: <http://www.w3.org/1999/02/22-rdf-syntax-ns#>
"""
CONTROLLI = {
 "TME senza attribuzione di partenza o di arrivo":
   "SELECT ?m WHERE { { ?m a rtfo:TextModificationEvent . FILTER NOT EXISTS { ?m rtfo:overridesAttribution ?a } } UNION { ?m a rtfo:TextModificationEvent . FILTER NOT EXISTS { ?m rtfo:modifiesAttribution ?b } } }",
 "TME senza tipo di operazione":
   "SELECT ?m WHERE { ?m a rtfo:TextModificationEvent . FILTER NOT EXISTS { ?m rtfo:hasOperationType ?o } }",
 "TME che puntano ad attribuzioni inesistenti":
   "SELECT ?m ?a WHERE { ?m rtfo:overridesAttribution|rtfo:modifiesAttribution ?a . FILTER NOT EXISTS { ?a rtfo:hasSubject ?s } }",
 "Attribuzioni di Grasso senza pagina":
   "SELECT ?a WHERE { ?a crm:P14_carried_out_by d:MiryamGrasso . FILTER NOT EXISTS { ?a rtfo:sourceLocus ?l } }",
 "Voci d'apparato senza stadio (solo quelle senza lezioni CAO: per le altre lo stadio è calcolato e manca solo se la lezione entra dopo dA)":
   "SELECT ?e WHERE { ?e a rtfo:ApparatusEntry . FILTER NOT EXISTS { ?e rtfo:inStage ?s } FILTER NOT EXISTS { ?e cao:hasReading ?r } }",
 "Lezioni CAO senza testimone o senza testo":
   "SELECT ?r WHERE { ?r a cao:Reading . FILTER NOT EXISTS { ?r cao:isWitnessedBy ?w . ?r rdf:value ?v } }",
 "Lezione a testo diversa dal lemma":
   "SELECT ?e WHERE { GRAPH <https://w3id.org/rtfo/graph/apparato-grasso> { ?e rtfo:lemma ?l ; cao:hasBaseReading ?b . ?b rdf:value ?v . FILTER(?v != ?l) } }",
 "Voci CAO senza carta di A":
   "SELECT ?e WHERE { GRAPH <https://w3id.org/rtfo/graph/apparato-grasso> { ?e a cao:VariationUnit . FILTER NOT EXISTS { ?e rtfo:isOnPage ?p } } }",
 "Catene di correzione che cambiano testimone":
   "SELECT ?a WHERE { ?a cao:wasCorrectedTo ?b . ?a cao:isWitnessedBy ?w1 . ?b cao:isWitnessedBy ?w2 . FILTER(?w1 != ?w2) }",
 "Passi a stampa senza capitolo":
   "SELECT ?t WHERE { ?t a rtfo:TextChunk . FILTER NOT EXISTS { ?t rtfo:isPassageOf ?c } }",
 "Passi a stampa ancora legati con isTextualPartOf":
   "SELECT ?t WHERE { ?t a rtfo:TextChunk ; rtfo:isTextualPartOf ?c }",
 "Fonti citate che non esistono nel grafo":
   "SELECT DISTINCT ?f WHERE { ?a rtfo:hasSource ?f . FILTER NOT EXISTS { ?f a ?c } }",
 "IRI malformati (un IRI dentro un altro)":
   "SELECT ?s WHERE { ?s ?p ?o . FILTER(isIRI(?o) && CONTAINS(STR(?o), \"/data/http\")) }",
 "Testimonianze senza testo né nota":
   "SELECT ?t WHERE { ?t a rtfo:Testimony . FILTER NOT EXISTS { ?t rtfo:hasTextContent ?x } FILTER NOT EXISTS { ?t rtfo:hasNote ?n } }",
}
CONTROLLI.update({
 "Attribuzioni senza criterio o senza chi le sostiene":
   "SELECT ?a WHERE { GRAPH <https://w3id.org/rtfo/graph/rtfo> { ?a rtfo:hasSubject ?s . FILTER NOT EXISTS { ?a hico:hasInterpretationCriterion ?c . ?a crm:P14_carried_out_by ?p } } }",
 "Scorciatoie dedotte da attribuzioni non di Giuseppe Arena":
   "SELECT ?x WHERE { GRAPH <https://w3id.org/rtfo/graph/derivato/R1> { ?x rtfo:evolvesTo ?y } FILTER NOT EXISTS { GRAPH <https://w3id.org/rtfo/graph/rtfo> { ?a a rtfo:DerivationAssignment ; rtfo:hasSubject ?y ; rtfo:hasObject ?x ; crm:P14_carried_out_by d:GiuseppeArena } } }",
 "Riferimenti a nodi senza tipo nelle attribuzioni":
   "SELECT DISTINCT ?o WHERE { GRAPH <https://w3id.org/rtfo/graph/rtfo> { ?a rtfo:hasSubject|rtfo:hasObject ?o . FILTER(isIRI(?o) && STRSTARTS(STR(?o), 'https://w3id.org/rtfo/data/')) } FILTER NOT EXISTS { ?o a ?c } }",
})
