# Regole di derivazione RTFO 1.1 (SPARQL 1.1 Update).
# Si eseguono in ordine. Scrivono solo in grafi derivati: ogni regola nel proprio grafo g:derivato/Rn,
# R4 e R5 nei grafi di stadio (uno per espressione: appunti, manoscritto, dattiloscritto, edizioni) e in g:mondo-reale.
# Le scorciatoie (R1–R6) partono solo dalle attribuzioni sostenute da Giuseppe Arena (crm:P14_carried_out_by d:GiuseppeArena):
# le attribuzioni di altri studiosi restano interrogabili come tali, ma non producono scorciatoie.
# La provenienza di ogni grafo derivato (PROV-O) è scritta in g:meta.
PREFIX rtfo: <https://w3id.org/rtfo/ontology#>
PREFIX crm:  <http://www.cidoc-crm.org/cidoc-crm/>
PREFIX d:    <https://w3id.org/rtfo/data/>
PREFIX g:    <https://w3id.org/rtfo/graph/>

# R0 — le attribuzioni anche in CIDOC CRM puro: le proprietà RTFO sono sottoproprietà di P140, P141, P17, P14, P177;
#      qui le si materializza per chi interroga in CIDOC CRM senza ragionatore.
INSERT { GRAPH <https://w3id.org/rtfo/graph/derivato/R0> { ?a crm:P140_assigned_attribute_to ?s } }
WHERE  { GRAPH g:rtfo { ?a rtfo:hasSubject ?s } } ;
INSERT { GRAPH <https://w3id.org/rtfo/graph/derivato/R0> { ?a crm:P141_assigned ?o } }
WHERE  { GRAPH g:rtfo { ?a rtfo:hasObject ?o } } ;
INSERT { GRAPH <https://w3id.org/rtfo/graph/derivato/R0> { ?a crm:P17_was_motivated_by ?o } }
WHERE  { GRAPH g:rtfo { ?a rtfo:hasSource ?o } } ;
INSERT { GRAPH <https://w3id.org/rtfo/graph/derivato/R0> { ?a crm:P14_carried_out_by ?o } }
WHERE  { GRAPH g:rtfo { ?a rtfo:carriedOutBy ?o } } ;
INSERT { GRAPH <https://w3id.org/rtfo/graph/derivato/R0> { ?a crm:P177_assigned_property_of_type ?o } }
WHERE  { GRAPH g:rtfo { ?a rtfo:assignsRelationPropertyOfType ?o } } ;

# R1 — evolvesTo dalle derivazioni sostenute da Giuseppe Arena
INSERT { GRAPH <https://w3id.org/rtfo/graph/derivato/R1> { ?src rtfo:evolvesTo ?tgt . ?tgt rtfo:evolvesFrom ?src } }
WHERE  { GRAPH g:rtfo { ?a a rtfo:DerivationAssignment ; rtfo:hasSubject ?tgt ; rtfo:hasObject ?src ; crm:P14_carried_out_by d:GiuseppeArena } } ;

# R2 — isAvantTextOf dai ruoli genetici sostenuti da Giuseppe Arena
INSERT { GRAPH <https://w3id.org/rtfo/graph/derivato/R2> { ?doc rtfo:isAvantTextOf ?w } }
WHERE  { GRAPH g:rtfo { ?a a rtfo:GeneticRoleAssignment ; rtfo:hasSubject ?doc ; rtfo:hasObject ?w ; crm:P14_carried_out_by d:GiuseppeArena } } ;

# R3a — analogo finzionale da una somiglianza sostenuta da Giuseppe Arena
INSERT { GRAPH <https://w3id.org/rtfo/graph/derivato/R3a> { ?f rtfo:isFictionalAnalogOf ?r . ?r rtfo:isRealAnalogOf ?f } }
WHERE  { GRAPH g:rtfo { ?s a rtfo:SimilarityRelation ; rtfo:hasSubject ?f ; rtfo:hasObject ?r ; crm:P14_carried_out_by d:GiuseppeArena } } ;

# R3b — analogo finzionale da una trasposizione dal reale, se entrambe le attribuzioni collegate sono di Giuseppe Arena
INSERT { GRAPH <https://w3id.org/rtfo/graph/derivato/R3b> { ?f rtfo:isFictionalAnalogOf ?r . ?r rtfo:isRealAnalogOf ?f } }
WHERE  { GRAPH g:rtfo { ?t a rtfo:RealToFictionalTransformation ; rtfo:overridesAttribution ?old ; rtfo:modifiesAttribution ?new .
                        ?old rtfo:hasSubject ?r ; crm:P14_carried_out_by d:GiuseppeArena .
                        ?new rtfo:hasSubject ?f ; crm:P14_carried_out_by d:GiuseppeArena .
                        ?f a ?fc . ?r a ?rc }
         FILTER(?fc IN (rtfo:FictionalCharacter, rtfo:FictionalEvent, rtfo:FictionalPlace, rtfo:FictionalCity, rtfo:FictionalLandscape, rtfo:FictionalBuilding))
         FILTER(?rc IN (crm:E21_Person, rtfo:RealPerson, rtfo:HistoricalEvent, rtfo:BiographicalEvent, rtfo:RealPlace, rtfo:RealCity, rtfo:RealLandscape, rtfo:RealBuilding)) } ;

# R4 — grafi di stadio: ogni attribuzione di Giuseppe Arena va nel grafo dell'espressione che la attesta (fonte con rtfo:inStage) …
INSERT { GRAPH ?stage { ?a a ?cls ; rtfo:hasSubject ?s ; rtfo:hasObject ?o ; rtfo:assignsRelationPropertyOfType ?pt ; rtfo:holdsBefore ?hb ; rtfo:holdsAfter ?ha } }
WHERE  { GRAPH g:rtfo { ?a a ?cls ; rtfo:hasSubject ?s ; rtfo:hasObject ?o ; rtfo:hasSource ?src ; crm:P14_carried_out_by d:GiuseppeArena .
                        OPTIONAL { ?a rtfo:assignsRelationPropertyOfType ?pt } OPTIONAL { ?a rtfo:holdsBefore ?hb } OPTIONAL { ?a rtfo:holdsAfter ?ha }
                        FILTER(?cls IN (rtfo:StateRelation, rtfo:TraitRelation, rtfo:HumanRelation, rtfo:EventRelation, rtfo:ChapterRelation)) }
         GRAPH ?gs { ?src rtfo:inStage ?stage }
         # lo stadio dato dall'apparato vale solo se il grafo di ricerca non dà già lo stadio della fonte
         FILTER NOT EXISTS { FILTER(?gs = g:apparato-grasso) GRAPH g:rtfo { ?src rtfo:inStage ?other } } } ;

# … o nel grafo del mondo reale, se la fonte è un documento di contesto e il soggetto non è un'entità finzionale
INSERT { GRAPH g:mondo-reale { ?a a ?cls ; rtfo:hasSubject ?s ; rtfo:hasObject ?o ; rtfo:assignsRelationPropertyOfType ?pt } }
WHERE  { GRAPH g:rtfo { ?a a ?cls ; rtfo:hasSubject ?s ; rtfo:hasObject ?o ; rtfo:hasSource ?src ; crm:P14_carried_out_by d:GiuseppeArena .
                        OPTIONAL { ?a rtfo:assignsRelationPropertyOfType ?pt }
                        FILTER(?cls IN (rtfo:StateRelation, rtfo:TraitRelation, rtfo:HumanRelation, rtfo:EventRelation))
                        ?src a ?sc }
         FILTER(?sc IN (rtfo:Testimony, rtfo:ContextualMaterial, rtfo:JournalEntry, rtfo:Letter, rtfo:HistoricalDocument))
         FILTER NOT EXISTS { GRAPH g:rtfo { ?s a ?fc } FILTER(?fc IN (rtfo:FictionalEntity, rtfo:FictionalCharacter, rtfo:FictionalPlace, rtfo:FictionalCity, rtfo:FictionalBuilding, rtfo:FictionalLandscape, rtfo:FictionalEvent)) } } ;

# R5 — scorciatoie leggibili negli stessi grafi: hasState / hasTrait
INSERT { GRAPH ?sg { ?s rtfo:hasState ?o } }
WHERE  { GRAPH ?sg { ?a a rtfo:StateRelation ; rtfo:hasSubject ?s ; rtfo:hasObject ?o } FILTER(?sg NOT IN (g:rtfo, g:apparato-grasso, g:meta)) FILTER(!STRSTARTS(STR(?sg), STR(g:derivato))) } ;
INSERT { GRAPH ?sg { ?s rtfo:hasTrait ?o } }
WHERE  { GRAPH ?sg { ?a a rtfo:TraitRelation ; rtfo:hasSubject ?s ; rtfo:hasObject ?o } FILTER(?sg NOT IN (g:rtfo, g:apparato-grasso, g:meta)) FILTER(!STRSTARTS(STR(?sg), STR(g:derivato))) } ;

# R6 — collegamenti diretti tra entità, capitoli e fonti, perché ogni individuo mostri i suoi legami anche in Protégé.
#      Solo dalle attribuzioni sostenute da Giuseppe Arena; nessuna nuova interpretazione.
# R6a — partecipanti e luoghi degli eventi della storia (da rtfo:EventRelation)
INSERT { GRAPH <https://w3id.org/rtfo/graph/derivato/R6> { ?ev rtfo:hasFictionalParticipant ?c } }
WHERE  { GRAPH g:rtfo { ?a a rtfo:EventRelation ; rtfo:hasSubject ?ev ; rtfo:hasObject ?c ; rtfo:assignsRelationPropertyOfType ?t ; crm:P14_carried_out_by d:GiuseppeArena .
                        ?c a rtfo:FictionalCharacter }
         FILTER(?t IN (d:eventParticipant, d:eventAgent, d:eventVictim)) } ;
INSERT { GRAPH <https://w3id.org/rtfo/graph/derivato/R6> { ?ev rtfo:fictionallyTookPlaceIn ?p } }
WHERE  { GRAPH g:rtfo { ?a a rtfo:EventRelation ; rtfo:hasSubject ?ev ; rtfo:hasObject ?p ; rtfo:assignsRelationPropertyOfType d:eventPlace ; crm:P14_carried_out_by d:GiuseppeArena .
                        ?p a ?pc }
         FILTER(?pc IN (rtfo:FictionalPlace, rtfo:FictionalCity, rtfo:FictionalBuilding, rtfo:FictionalLandscape)) } ;
# R6b — il capitolo racconta l'evento (da rtfo:ChapterRelation)
INSERT { GRAPH <https://w3id.org/rtfo/graph/derivato/R6> { ?ch rtfo:refersTo ?ev } }
WHERE  { GRAPH g:rtfo { ?a a rtfo:ChapterRelation ; rtfo:hasSubject ?ev ; rtfo:hasObject ?ch ; crm:P14_carried_out_by d:GiuseppeArena . ?ev a rtfo:FictionalEvent } } ;
# R6c — il documento d'avantesto, il passo del romanzo o la fonte biografica parla dell'entità (fonte di un'attribuzione su di essa)
INSERT { GRAPH <https://w3id.org/rtfo/graph/derivato/R6> { ?src rtfo:refersTo ?e } }
WHERE  { GRAPH g:rtfo { ?a crm:P14_carried_out_by d:GiuseppeArena ; rtfo:hasSubject ?e ; rtfo:hasSource ?src .
                        VALUES ?ec { rtfo:FictionalCharacter rtfo:FictionalEvent rtfo:FictionalPlace rtfo:FictionalCity rtfo:FictionalBuilding rtfo:FictionalLandscape rtfo:RealPerson crm:E21_Person rtfo:RealPlace rtfo:RealCity rtfo:RealBuilding rtfo:RealLandscape rtfo:RealEvent rtfo:BiographicalEvent rtfo:HistoricalEvent } ?e a ?ec .
                        VALUES ?sc { rtfo:TextChunk rtfo:Chapter rtfo:ChapterPlan rtfo:TextualUnit rtfo:ListOfCharacters rtfo:LiteraryReference rtfo:Sketch rtfo:Draft rtfo:Keyword rtfo:MarginalNote rtfo:Testimony rtfo:Letter rtfo:JournalEntry rtfo:ContextualMaterial rtfo:HistoricalDocument } ?src a ?sc } } ;
INSERT { GRAPH <https://w3id.org/rtfo/graph/derivato/R6> { ?src rtfo:refersTo ?e } }
WHERE  { GRAPH g:rtfo { ?a crm:P14_carried_out_by d:GiuseppeArena ; rtfo:hasObject ?e ; rtfo:hasSource ?src .
                        VALUES ?ec { rtfo:FictionalCharacter rtfo:FictionalEvent rtfo:FictionalPlace rtfo:FictionalCity rtfo:FictionalBuilding rtfo:FictionalLandscape rtfo:RealPerson crm:E21_Person rtfo:RealPlace rtfo:RealCity rtfo:RealBuilding rtfo:RealLandscape rtfo:RealEvent rtfo:BiographicalEvent rtfo:HistoricalEvent } ?e a ?ec .
                        VALUES ?sc { rtfo:TextChunk rtfo:Chapter rtfo:ChapterPlan rtfo:TextualUnit rtfo:ListOfCharacters rtfo:LiteraryReference rtfo:Sketch rtfo:Draft rtfo:Keyword rtfo:MarginalNote rtfo:Testimony rtfo:Letter rtfo:JournalEntry rtfo:ContextualMaterial rtfo:HistoricalDocument } ?src a ?sc } }
