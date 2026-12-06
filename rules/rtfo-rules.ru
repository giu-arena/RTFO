# Regole di derivazione RTFO 1.1 (SPARQL 1.1 Update).
# Si eseguono in ordine. Scrivono solo in grafi derivati: ogni regola nel proprio grafo g:derivato/Rn,
# R4 e R5 nei grafi di stadio (uno per espressione: appunti, manoscritto, dattiloscritto, edizioni) e in g:mondo-reale,
# R7 in un grafo per stadio g:derivato/R7/<espressione>.
# Le scorciatoie (R1–R7) partono solo dalle attribuzioni sostenute da Giuseppe Arena (crm:P14_carried_out_by d:GiuseppeArena):
# le attribuzioni di altri studiosi restano interrogabili come tali, ma non producono scorciatoie.
# R4b e R6d partono invece da g:menzioni (il testo nomina l'entità): non sono interpretazioni.
# La provenienza di ogni grafo derivato (PROV-O) è scritta in g:meta.
PREFIX rtfo: <https://w3id.org/rtfo/ontology#>
PREFIX crm:  <http://www.cidoc-crm.org/cidoc-crm/>
PREFIX d:    <https://w3id.org/rtfo/data/>
PREFIX g:    <https://w3id.org/rtfo/graph/>
PREFIX cao:  <https://w3id.org/cao/>
PREFIX prov: <http://www.w3.org/ns/prov#>
PREFIX rdfs: <http://www.w3.org/2000/01/rdf-schema#>
PREFIX xsd:  <http://www.w3.org/2001/XMLSchema#>
PREFIX hico: <http://purl.org/emmedi/hico/>
PREFIX lrmoo: <http://iflastandards.info/ns/lrm/lrmoo/>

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
WHERE  { GRAPH g:rtfo { ?a a rtfo:DerivationAssignment ; rtfo:hasSubject ?tgt ; rtfo:hasObject ?src ; crm:P14_carried_out_by d:GiuseppeArena
                        FILTER NOT EXISTS { ?a rtfo:assignsRelationPropertyOfType lrmoo:R2_is_derivative_of } } } ;

# R1b — isGuidedBy (stesura → piano) dalle attribuzioni di guida sostenute da Giuseppe Arena
INSERT { GRAPH <https://w3id.org/rtfo/graph/derivato/R1b> { ?f28 rtfo:isGuidedBy ?plan } }
WHERE  { GRAPH g:rtfo { ?a a rtfo:GuidanceAssignment ; rtfo:hasSubject ?f28 ; rtfo:hasObject ?plan ; crm:P14_carried_out_by d:GiuseppeArena } } ;

# R1c — isGeneticPartOf (opera genetica → opera compiuta) dalle derivazioni R2 sostenute da Giuseppe Arena
INSERT { GRAPH <https://w3id.org/rtfo/graph/derivato/R1c> { ?gw rtfo:isGeneticPartOf ?w } }
WHERE  { GRAPH g:rtfo { ?a a rtfo:DerivationAssignment ; rtfo:assignsRelationPropertyOfType lrmoo:R2_is_derivative_of ;
                        rtfo:hasSubject ?w ; rtfo:hasObject ?gw ; crm:P14_carried_out_by d:GiuseppeArena } } ;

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

# R3b (operazioni su entità) — analogo finzionale da una trasposizione dal reale fatta su entità (sdoppiamento, fusione, ridenominazione):
# l'entità reale di partenza e l'entità finzionale risultante; vale solo se l'operazione è firmata da Giuseppe Arena
INSERT { GRAPH <https://w3id.org/rtfo/graph/derivato/R3b> { ?f rtfo:isFictionalAnalogOf ?r . ?r rtfo:isRealAnalogOf ?f } }
WHERE  { GRAPH g:rtfo { ?t a rtfo:RealToFictionalTransformation ; rtfo:transformsEntity ?r ; rtfo:yieldsEntity ?f ; crm:P14_carried_out_by d:GiuseppeArena .
                        ?f a ?fc . ?r a ?rc }
         FILTER(?fc IN (rtfo:FictionalCharacter, rtfo:FictionalEvent, rtfo:FictionalPlace, rtfo:FictionalCity, rtfo:FictionalLandscape, rtfo:FictionalBuilding))
         FILTER(?rc IN (crm:E21_Person, rtfo:RealPerson, rtfo:HistoricalEvent, rtfo:BiographicalEvent, rtfo:RealPlace, rtfo:RealCity, rtfo:RealLandscape, rtfo:RealBuilding)) } ;

# R4 — grafi di stadio: ogni attribuzione di Giuseppe Arena va nel grafo dell'espressione che la attesta (fonte con rtfo:inStage) …
INSERT { GRAPH ?stage { ?a a ?cls ; rtfo:inStage ?stage ; rtfo:hasSubject ?s ; rtfo:hasObject ?o ; rtfo:assignsRelationPropertyOfType ?pt ; rtfo:holdsBefore ?hb ; rtfo:holdsAfter ?ha } }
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

# R4b — menzioni nei grafi di stadio: la lezione o il testo che nomina un'entità va nel grafo dello stadio che lo attesta
INSERT { GRAPH ?stage { ?r rtfo:refersTo ?e } }
WHERE  { GRAPH g:menzioni { ?r rtfo:refersTo ?e }
         { GRAPH g:apparato-grasso { ?r cao:isWitnessedBy ?stage } } UNION { GRAPH g:rtfo { ?r rtfo:inStage ?stage } } } ;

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
                        VALUES ?sc { rtfo:TextChunk rtfo:Chapter rtfo:ChapterPlan rtfo:TextualUnit rtfo:ListOfCharacters rtfo:LiteraryReference rtfo:Sketch rtfo:Draft rtfo:Keyword rtfo:MarginalNote rtfo:Testimony rtfo:Letter rtfo:JournalEntry rtfo:ContextualMaterial rtfo:HistoricalDocument } ?src a ?sc } } ;
# R6d — il capitolo del romanzo nomina l'entità (lezione a testo di una voce d'apparato del capitolo che la nomina)
INSERT { GRAPH <https://w3id.org/rtfo/graph/derivato/R6> { ?ch rtfo:refersTo ?e } }
WHERE  { GRAPH g:menzioni { ?r rtfo:refersTo ?e } GRAPH g:apparato-grasso { ?u cao:hasBaseReading ?r ; rtfo:isWithin ?ch } } ;

# R7 — persistenza fra gli stadi (inerzia, come nell'Event Calculus). Vale fra testi completi (rtfo:CompleteExpression: A → dA → 1950a → 1950b),
#      non dagli appunti, che sono progetti parziali. Un'attribuzione di Giuseppe Arena che vale nello stadio ?p (attestata, R4, o già ereditata)
#      vale anche nello stadio successivo ?n (rtfo:evolvesFrom), salvo che:
#      - un'operazione la sostituisca (rtfo:overridesAttribution) e l'operazione sia attestata in ?p o in ?n (una sua fonte o un oggetto che usa ha
#        rtfo:inStage), oppure l'attribuzione nuova sia attestata in ?p o in ?n o non abbia stadio attestato: ciò che cambia dentro uno stadio
#        (fra le fasi di A) non passa allo stadio dopo;
#      - un'operazione trasformi l'entità di cui parla (rtfo:transformsEntity) alle stesse condizioni, con l'entità risultante al posto dell'attribuzione nuova.
#      Ogni attribuzione ereditata è un individuo nuovo (<attribuzione>__<stadio>) con rtfo:inStage, prov:wasDerivedFrom e
#      rtfo:inferredByPersistence true, nel grafo g:derivato/R7/<stadio>: attestato ed ereditato restano distinguibili anche in Protégé.
#      Inferenza rivedibile, a mondo chiuso. Il passo si ripete quattro volte, una per passaggio della catena appunti → A → dA → 1950a → 1950b.
INSERT { GRAPH ?out { ?a2 a ?cls ; rtfo:hasSubject ?s ; rtfo:hasObject ?o ; rtfo:assignsRelationPropertyOfType ?pt ; rtfo:inStage ?n ;
                       rtfo:hasSource ?src ; crm:P14_carried_out_by d:GiuseppeArena ; hico:hasInterpretationCriterion ?crit ;
                       prov:wasDerivedFrom ?a0 ; rtfo:inferredByPersistence true ; rdfs:label ?li , ?le } }
WHERE  { GRAPH g:rtfo { ?n rtfo:evolvesFrom ?p . ?n a rtfo:CompleteExpression . ?p a rtfo:CompleteExpression .
                        ?a0 a ?cls ; rtfo:hasSubject ?s ; rtfo:hasObject ?o ; crm:P14_carried_out_by d:GiuseppeArena .
                        FILTER(?cls IN (rtfo:StateRelation, rtfo:TraitRelation, rtfo:HumanRelation, rtfo:EventRelation, rtfo:ChapterRelation)) }
         # vale nello stadio di partenza: attestata (R4) o già ereditata (R7)
         { GRAPH ?p { ?a0 rtfo:inStage ?p } }
         UNION
         { BIND(IRI(CONCAT(STR(g:), "derivato/R7/", STRAFTER(STR(?p), STR(d:)))) AS ?pg) GRAPH ?pg { ?ai prov:wasDerivedFrom ?a0 } }
         # non già attestata nello stadio d'arrivo
         FILTER NOT EXISTS { GRAPH ?n { ?a0 rtfo:inStage ?n } }
         # sostituita da un'operazione: l'attribuzione nuova è attestata nello stadio d'arrivo, oppure in nessuno stadio
         FILTER NOT EXISTS { GRAPH g:rtfo { ?op rtfo:overridesAttribution ?a0 ; rtfo:modifiesAttribution ?m } GRAPH ?sm0 { ?m rtfo:inStage ?sm0 } FILTER(?sm0 = ?n || ?sm0 = ?p) }
         FILTER NOT EXISTS { GRAPH g:rtfo { ?op5 rtfo:overridesAttribution|rtfo:transformsEntity ?t5 ; rtfo:hasSource|crm:P16_used_specific_object ?f5
                                            FILTER(?t5 = ?a0 || ?t5 = ?s || ?t5 = ?o) }
                             GRAPH ?gf { ?f5 rtfo:inStage ?sf5 } FILTER(?sf5 = ?n || ?sf5 = ?p) }
         FILTER NOT EXISTS { GRAPH g:rtfo { ?op2 rtfo:overridesAttribution ?a0 ; rtfo:modifiesAttribution ?m2 }
                             FILTER NOT EXISTS { GRAPH g:rtfo { { ?st rtfo:evolvesFrom ?z } UNION { ?z rtfo:evolvesFrom ?st } } GRAPH ?st { ?m2 rtfo:inStage ?st } } }
         # entità trasformata: l'entità risultante è attestata nello stadio d'arrivo, oppure in nessuno stadio
         FILTER NOT EXISTS { GRAPH g:rtfo { ?op3 rtfo:transformsEntity ?x ; rtfo:yieldsEntity ?y FILTER(?x = ?s || ?x = ?o) }
                             GRAPH ?n { ?b rtfo:inStage ?n ; rtfo:hasSubject|rtfo:hasObject ?y } }
         FILTER NOT EXISTS { GRAPH g:rtfo { ?op4 rtfo:transformsEntity ?x4 ; rtfo:yieldsEntity ?y4 FILTER(?x4 = ?s || ?x4 = ?o) }
                             FILTER NOT EXISTS { GRAPH g:rtfo { { ?st4 rtfo:evolvesFrom ?z4 } UNION { ?z4 rtfo:evolvesFrom ?st4 } } GRAPH ?st4 { ?b4 rtfo:inStage ?st4 ; rtfo:hasSubject|rtfo:hasObject ?y4 } } }
         GRAPH g:rtfo { OPTIONAL { ?a0 rtfo:assignsRelationPropertyOfType ?pt } OPTIONAL { ?a0 rtfo:hasSource ?src } OPTIONAL { ?a0 hico:hasInterpretationCriterion ?crit }
                        OPTIONAL { ?a0 rdfs:label ?l0i FILTER(LANG(?l0i)="it") } OPTIONAL { ?a0 rdfs:label ?l0e FILTER(LANG(?l0e)="en") }
                        OPTIONAL { ?n rdfs:label ?ni FILTER(LANG(?ni)="it") } OPTIONAL { ?n rdfs:label ?ne FILTER(LANG(?ne)="en") } }
         BIND(STRAFTER(STR(?n), STR(d:)) AS ?nk)
         BIND(IRI(CONCAT(STR(g:), "derivato/R7/", ?nk)) AS ?out)
         BIND(IRI(CONCAT(STR(?a0), "__", ?nk)) AS ?a2)
         BIND(STRLANG(CONCAT(COALESCE(STR(?l0i), STR(?a0)), " (", COALESCE(STR(?ni), ?nk), ", ereditata per persistenza)"), "it") AS ?li)
         BIND(STRLANG(CONCAT(COALESCE(STR(?l0e), STR(?a0)), " (", COALESCE(STR(?ne), ?nk), ", inherited by persistence)"), "en") AS ?le) } ;
INSERT { GRAPH ?out { ?a2 a ?cls ; rtfo:hasSubject ?s ; rtfo:hasObject ?o ; rtfo:assignsRelationPropertyOfType ?pt ; rtfo:inStage ?n ;
                       rtfo:hasSource ?src ; crm:P14_carried_out_by d:GiuseppeArena ; hico:hasInterpretationCriterion ?crit ;
                       prov:wasDerivedFrom ?a0 ; rtfo:inferredByPersistence true ; rdfs:label ?li , ?le } }
WHERE  { GRAPH g:rtfo { ?n rtfo:evolvesFrom ?p . ?n a rtfo:CompleteExpression . ?p a rtfo:CompleteExpression .
                        ?a0 a ?cls ; rtfo:hasSubject ?s ; rtfo:hasObject ?o ; crm:P14_carried_out_by d:GiuseppeArena .
                        FILTER(?cls IN (rtfo:StateRelation, rtfo:TraitRelation, rtfo:HumanRelation, rtfo:EventRelation, rtfo:ChapterRelation)) }
         # vale nello stadio di partenza: attestata (R4) o già ereditata (R7)
         { GRAPH ?p { ?a0 rtfo:inStage ?p } }
         UNION
         { BIND(IRI(CONCAT(STR(g:), "derivato/R7/", STRAFTER(STR(?p), STR(d:)))) AS ?pg) GRAPH ?pg { ?ai prov:wasDerivedFrom ?a0 } }
         # non già attestata nello stadio d'arrivo
         FILTER NOT EXISTS { GRAPH ?n { ?a0 rtfo:inStage ?n } }
         # sostituita da un'operazione: l'attribuzione nuova è attestata nello stadio d'arrivo, oppure in nessuno stadio
         FILTER NOT EXISTS { GRAPH g:rtfo { ?op rtfo:overridesAttribution ?a0 ; rtfo:modifiesAttribution ?m } GRAPH ?sm0 { ?m rtfo:inStage ?sm0 } FILTER(?sm0 = ?n || ?sm0 = ?p) }
         FILTER NOT EXISTS { GRAPH g:rtfo { ?op5 rtfo:overridesAttribution|rtfo:transformsEntity ?t5 ; rtfo:hasSource|crm:P16_used_specific_object ?f5
                                            FILTER(?t5 = ?a0 || ?t5 = ?s || ?t5 = ?o) }
                             GRAPH ?gf { ?f5 rtfo:inStage ?sf5 } FILTER(?sf5 = ?n || ?sf5 = ?p) }
         FILTER NOT EXISTS { GRAPH g:rtfo { ?op2 rtfo:overridesAttribution ?a0 ; rtfo:modifiesAttribution ?m2 }
                             FILTER NOT EXISTS { GRAPH g:rtfo { { ?st rtfo:evolvesFrom ?z } UNION { ?z rtfo:evolvesFrom ?st } } GRAPH ?st { ?m2 rtfo:inStage ?st } } }
         # entità trasformata: l'entità risultante è attestata nello stadio d'arrivo, oppure in nessuno stadio
         FILTER NOT EXISTS { GRAPH g:rtfo { ?op3 rtfo:transformsEntity ?x ; rtfo:yieldsEntity ?y FILTER(?x = ?s || ?x = ?o) }
                             GRAPH ?n { ?b rtfo:inStage ?n ; rtfo:hasSubject|rtfo:hasObject ?y } }
         FILTER NOT EXISTS { GRAPH g:rtfo { ?op4 rtfo:transformsEntity ?x4 ; rtfo:yieldsEntity ?y4 FILTER(?x4 = ?s || ?x4 = ?o) }
                             FILTER NOT EXISTS { GRAPH g:rtfo { { ?st4 rtfo:evolvesFrom ?z4 } UNION { ?z4 rtfo:evolvesFrom ?st4 } } GRAPH ?st4 { ?b4 rtfo:inStage ?st4 ; rtfo:hasSubject|rtfo:hasObject ?y4 } } }
         GRAPH g:rtfo { OPTIONAL { ?a0 rtfo:assignsRelationPropertyOfType ?pt } OPTIONAL { ?a0 rtfo:hasSource ?src } OPTIONAL { ?a0 hico:hasInterpretationCriterion ?crit }
                        OPTIONAL { ?a0 rdfs:label ?l0i FILTER(LANG(?l0i)="it") } OPTIONAL { ?a0 rdfs:label ?l0e FILTER(LANG(?l0e)="en") }
                        OPTIONAL { ?n rdfs:label ?ni FILTER(LANG(?ni)="it") } OPTIONAL { ?n rdfs:label ?ne FILTER(LANG(?ne)="en") } }
         BIND(STRAFTER(STR(?n), STR(d:)) AS ?nk)
         BIND(IRI(CONCAT(STR(g:), "derivato/R7/", ?nk)) AS ?out)
         BIND(IRI(CONCAT(STR(?a0), "__", ?nk)) AS ?a2)
         BIND(STRLANG(CONCAT(COALESCE(STR(?l0i), STR(?a0)), " (", COALESCE(STR(?ni), ?nk), ", ereditata per persistenza)"), "it") AS ?li)
         BIND(STRLANG(CONCAT(COALESCE(STR(?l0e), STR(?a0)), " (", COALESCE(STR(?ne), ?nk), ", inherited by persistence)"), "en") AS ?le) } ;
INSERT { GRAPH ?out { ?a2 a ?cls ; rtfo:hasSubject ?s ; rtfo:hasObject ?o ; rtfo:assignsRelationPropertyOfType ?pt ; rtfo:inStage ?n ;
                       rtfo:hasSource ?src ; crm:P14_carried_out_by d:GiuseppeArena ; hico:hasInterpretationCriterion ?crit ;
                       prov:wasDerivedFrom ?a0 ; rtfo:inferredByPersistence true ; rdfs:label ?li , ?le } }
WHERE  { GRAPH g:rtfo { ?n rtfo:evolvesFrom ?p . ?n a rtfo:CompleteExpression . ?p a rtfo:CompleteExpression .
                        ?a0 a ?cls ; rtfo:hasSubject ?s ; rtfo:hasObject ?o ; crm:P14_carried_out_by d:GiuseppeArena .
                        FILTER(?cls IN (rtfo:StateRelation, rtfo:TraitRelation, rtfo:HumanRelation, rtfo:EventRelation, rtfo:ChapterRelation)) }
         # vale nello stadio di partenza: attestata (R4) o già ereditata (R7)
         { GRAPH ?p { ?a0 rtfo:inStage ?p } }
         UNION
         { BIND(IRI(CONCAT(STR(g:), "derivato/R7/", STRAFTER(STR(?p), STR(d:)))) AS ?pg) GRAPH ?pg { ?ai prov:wasDerivedFrom ?a0 } }
         # non già attestata nello stadio d'arrivo
         FILTER NOT EXISTS { GRAPH ?n { ?a0 rtfo:inStage ?n } }
         # sostituita da un'operazione: l'attribuzione nuova è attestata nello stadio d'arrivo, oppure in nessuno stadio
         FILTER NOT EXISTS { GRAPH g:rtfo { ?op rtfo:overridesAttribution ?a0 ; rtfo:modifiesAttribution ?m } GRAPH ?sm0 { ?m rtfo:inStage ?sm0 } FILTER(?sm0 = ?n || ?sm0 = ?p) }
         FILTER NOT EXISTS { GRAPH g:rtfo { ?op5 rtfo:overridesAttribution|rtfo:transformsEntity ?t5 ; rtfo:hasSource|crm:P16_used_specific_object ?f5
                                            FILTER(?t5 = ?a0 || ?t5 = ?s || ?t5 = ?o) }
                             GRAPH ?gf { ?f5 rtfo:inStage ?sf5 } FILTER(?sf5 = ?n || ?sf5 = ?p) }
         FILTER NOT EXISTS { GRAPH g:rtfo { ?op2 rtfo:overridesAttribution ?a0 ; rtfo:modifiesAttribution ?m2 }
                             FILTER NOT EXISTS { GRAPH g:rtfo { { ?st rtfo:evolvesFrom ?z } UNION { ?z rtfo:evolvesFrom ?st } } GRAPH ?st { ?m2 rtfo:inStage ?st } } }
         # entità trasformata: l'entità risultante è attestata nello stadio d'arrivo, oppure in nessuno stadio
         FILTER NOT EXISTS { GRAPH g:rtfo { ?op3 rtfo:transformsEntity ?x ; rtfo:yieldsEntity ?y FILTER(?x = ?s || ?x = ?o) }
                             GRAPH ?n { ?b rtfo:inStage ?n ; rtfo:hasSubject|rtfo:hasObject ?y } }
         FILTER NOT EXISTS { GRAPH g:rtfo { ?op4 rtfo:transformsEntity ?x4 ; rtfo:yieldsEntity ?y4 FILTER(?x4 = ?s || ?x4 = ?o) }
                             FILTER NOT EXISTS { GRAPH g:rtfo { { ?st4 rtfo:evolvesFrom ?z4 } UNION { ?z4 rtfo:evolvesFrom ?st4 } } GRAPH ?st4 { ?b4 rtfo:inStage ?st4 ; rtfo:hasSubject|rtfo:hasObject ?y4 } } }
         GRAPH g:rtfo { OPTIONAL { ?a0 rtfo:assignsRelationPropertyOfType ?pt } OPTIONAL { ?a0 rtfo:hasSource ?src } OPTIONAL { ?a0 hico:hasInterpretationCriterion ?crit }
                        OPTIONAL { ?a0 rdfs:label ?l0i FILTER(LANG(?l0i)="it") } OPTIONAL { ?a0 rdfs:label ?l0e FILTER(LANG(?l0e)="en") }
                        OPTIONAL { ?n rdfs:label ?ni FILTER(LANG(?ni)="it") } OPTIONAL { ?n rdfs:label ?ne FILTER(LANG(?ne)="en") } }
         BIND(STRAFTER(STR(?n), STR(d:)) AS ?nk)
         BIND(IRI(CONCAT(STR(g:), "derivato/R7/", ?nk)) AS ?out)
         BIND(IRI(CONCAT(STR(?a0), "__", ?nk)) AS ?a2)
         BIND(STRLANG(CONCAT(COALESCE(STR(?l0i), STR(?a0)), " (", COALESCE(STR(?ni), ?nk), ", ereditata per persistenza)"), "it") AS ?li)
         BIND(STRLANG(CONCAT(COALESCE(STR(?l0e), STR(?a0)), " (", COALESCE(STR(?ne), ?nk), ", inherited by persistence)"), "en") AS ?le) } ;
INSERT { GRAPH ?out { ?a2 a ?cls ; rtfo:hasSubject ?s ; rtfo:hasObject ?o ; rtfo:assignsRelationPropertyOfType ?pt ; rtfo:inStage ?n ;
                       rtfo:hasSource ?src ; crm:P14_carried_out_by d:GiuseppeArena ; hico:hasInterpretationCriterion ?crit ;
                       prov:wasDerivedFrom ?a0 ; rtfo:inferredByPersistence true ; rdfs:label ?li , ?le } }
WHERE  { GRAPH g:rtfo { ?n rtfo:evolvesFrom ?p . ?n a rtfo:CompleteExpression . ?p a rtfo:CompleteExpression .
                        ?a0 a ?cls ; rtfo:hasSubject ?s ; rtfo:hasObject ?o ; crm:P14_carried_out_by d:GiuseppeArena .
                        FILTER(?cls IN (rtfo:StateRelation, rtfo:TraitRelation, rtfo:HumanRelation, rtfo:EventRelation, rtfo:ChapterRelation)) }
         # vale nello stadio di partenza: attestata (R4) o già ereditata (R7)
         { GRAPH ?p { ?a0 rtfo:inStage ?p } }
         UNION
         { BIND(IRI(CONCAT(STR(g:), "derivato/R7/", STRAFTER(STR(?p), STR(d:)))) AS ?pg) GRAPH ?pg { ?ai prov:wasDerivedFrom ?a0 } }
         # non già attestata nello stadio d'arrivo
         FILTER NOT EXISTS { GRAPH ?n { ?a0 rtfo:inStage ?n } }
         # sostituita da un'operazione: l'attribuzione nuova è attestata nello stadio d'arrivo, oppure in nessuno stadio
         FILTER NOT EXISTS { GRAPH g:rtfo { ?op rtfo:overridesAttribution ?a0 ; rtfo:modifiesAttribution ?m } GRAPH ?sm0 { ?m rtfo:inStage ?sm0 } FILTER(?sm0 = ?n || ?sm0 = ?p) }
         FILTER NOT EXISTS { GRAPH g:rtfo { ?op5 rtfo:overridesAttribution|rtfo:transformsEntity ?t5 ; rtfo:hasSource|crm:P16_used_specific_object ?f5
                                            FILTER(?t5 = ?a0 || ?t5 = ?s || ?t5 = ?o) }
                             GRAPH ?gf { ?f5 rtfo:inStage ?sf5 } FILTER(?sf5 = ?n || ?sf5 = ?p) }
         FILTER NOT EXISTS { GRAPH g:rtfo { ?op2 rtfo:overridesAttribution ?a0 ; rtfo:modifiesAttribution ?m2 }
                             FILTER NOT EXISTS { GRAPH g:rtfo { { ?st rtfo:evolvesFrom ?z } UNION { ?z rtfo:evolvesFrom ?st } } GRAPH ?st { ?m2 rtfo:inStage ?st } } }
         # entità trasformata: l'entità risultante è attestata nello stadio d'arrivo, oppure in nessuno stadio
         FILTER NOT EXISTS { GRAPH g:rtfo { ?op3 rtfo:transformsEntity ?x ; rtfo:yieldsEntity ?y FILTER(?x = ?s || ?x = ?o) }
                             GRAPH ?n { ?b rtfo:inStage ?n ; rtfo:hasSubject|rtfo:hasObject ?y } }
         FILTER NOT EXISTS { GRAPH g:rtfo { ?op4 rtfo:transformsEntity ?x4 ; rtfo:yieldsEntity ?y4 FILTER(?x4 = ?s || ?x4 = ?o) }
                             FILTER NOT EXISTS { GRAPH g:rtfo { { ?st4 rtfo:evolvesFrom ?z4 } UNION { ?z4 rtfo:evolvesFrom ?st4 } } GRAPH ?st4 { ?b4 rtfo:inStage ?st4 ; rtfo:hasSubject|rtfo:hasObject ?y4 } } }
         GRAPH g:rtfo { OPTIONAL { ?a0 rtfo:assignsRelationPropertyOfType ?pt } OPTIONAL { ?a0 rtfo:hasSource ?src } OPTIONAL { ?a0 hico:hasInterpretationCriterion ?crit }
                        OPTIONAL { ?a0 rdfs:label ?l0i FILTER(LANG(?l0i)="it") } OPTIONAL { ?a0 rdfs:label ?l0e FILTER(LANG(?l0e)="en") }
                        OPTIONAL { ?n rdfs:label ?ni FILTER(LANG(?ni)="it") } OPTIONAL { ?n rdfs:label ?ne FILTER(LANG(?ne)="en") } }
         BIND(STRAFTER(STR(?n), STR(d:)) AS ?nk)
         BIND(IRI(CONCAT(STR(g:), "derivato/R7/", ?nk)) AS ?out)
         BIND(IRI(CONCAT(STR(?a0), "__", ?nk)) AS ?a2)
         BIND(STRLANG(CONCAT(COALESCE(STR(?l0i), STR(?a0)), " (", COALESCE(STR(?ni), ?nk), ", ereditata per persistenza)"), "it") AS ?li)
         BIND(STRLANG(CONCAT(COALESCE(STR(?l0e), STR(?a0)), " (", COALESCE(STR(?ne), ?nk), ", inherited by persistence)"), "en") AS ?le) }
