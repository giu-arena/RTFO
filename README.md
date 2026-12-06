# RTFO — Real-To-Fictional Ontology

[![License: CC BY 4.0](https://img.shields.io/badge/License-CC%20BY%204.0-lightgrey.svg)](https://creativecommons.org/licenses/by/4.0/) [![Documentation](https://img.shields.io/badge/docs-pyLODE-blue)](https://w3id.org/rtfo/ontology) [![Diagram](https://img.shields.io/badge/diagram-WebVOWL-orange)](https://service.tib.eu/webvowl/#iri=https://giu-arena.github.io/RTFO/ontology/rtfo.owl)

**RTFO** is an OWL 2 ontology and a knowledge graph for the genesis of literary works: textual and biographical avant-text, the genetic apparatus, and the transposition of real people, places and events into fiction. Every interpretation is a signed attribution (factoid) that states who holds it, on which source and with which criterion, so that readings by different scholars can be compared. The case study is Cesare Pavese's *La luna e i falò* (1950).

*RTFO è un'ontologia OWL 2 e un grafo di conoscenza per la genesi delle opere letterarie: avantesto testuale e biografico, apparato genetico, trasposizione di persone, luoghi ed eventi reali nella finzione. Ogni interpretazione è un'attribuzione firmata: dice chi la sostiene, su quale fonte e con quale criterio. Caso di studio: Cesare Pavese, La luna e i falò.*

- Ontology IRI: `https://w3id.org/rtfo/ontology` — version 1.1.0 (`https://w3id.org/rtfo/ontology/1.1.0`)
- Documentation: https://giu-arena.github.io/RTFO/ontology/
- SPARQL in the browser: https://giu-arena.github.io/RTFO/sparql.html
- Article: Arena, G. (2025). *Humanities* 14(8), 162. https://doi.org/10.3390/h14080162

## Two files to start from
- **`rtfo-struttura.owl`**: the structure only, in OWL (RDF/XML): classes, properties, axioms, SKOS vocabularies, apparatus module and alignments, with CIDOC CRM 7.1.3 and LRMoo 1.1.1 included (no imports to resolve). No data.
- **`rtfo-completo.ttl`**: the structure and all the population in one Turtle file: research data, the apparatus of the critical edition, the mentions of characters and places in the texts, and the inferences of rules R0–R7. Each stage attribution carries `rtfo:inStage`; attributions inherited by persistence (R7) carry `rtfo:inferredByPersistence true`. Open it in Protégé and run HermiT.

## Repository
| Folder | Content |
| --- | --- |
| `ontology/` | `rtfo.ttl` (core; also `.owl`, `.jsonld`, `.nt`), `rtfo-vocabularies.ttl`, `rtfo-cao.ttl`, `rtfo-shapes.ttl`, `alignments/` (CAO, GENO, PROV-O, RiC-O; map of the 1.0 terms), `imports/` (CIDOC CRM 7.1.3, LRMoo 1.1.1, RiC-O 1.1 — used directly in the data for archival description and letters —, OWL declarations), `catalog-v001.xml`, `rtfo-full.ttl` (all modules together, without CIDOC CRM and LRMoo) |
| `data/` | `rtfo-data.trig` (named graphs), `rtfo-data-derived.trig` (with the rule inferences, one graph per rule and per stage); third-party texts are shortened in the public version |
| `rtfo-struttura.owl` | the structure only (see above) |
| `rtfo-completo.ttl` | structure, all data and all rule inferences (see above) |
| `rules/` | SPARQL Update rules R0–R7 (`rtfo-rules.ru`) |
| `queries/` | competency questions (SPARQL), including the queries of the article (`cq_art_*`) |
| `scripts/` | `run_rules.py` (apply the rules), `validate_shacl.py` (check the data against the SHACL shapes) |
| `docs/` | GitHub Pages: ontology documentation made with pyLODE (`ontology/index.html`, Italian `index-it.html`, vocabularies, apparatus module), bilingual index with usage counts, SPARQL page |
| `endpoint/` | local Fuseki SPARQL server (Docker) |
| `rtfo_ontology/` | **version 1.0 (2025)**, the ontology published with the article in *Humanities*: kept unchanged for reference (also in tag `v1.0`); not used by 1.1 |

## Data in numbers (1.1.0)
695 attributions (615 by G. Arena; 61 by M. Grasso; 12 by A. Di Silvestro; 4 by F. Vaccaneo; 3 by A. Sichera), each with source and interpretation criterion; 130 genetic operations (107 between stages of the text or within one stage, 17 from the real to the fictional, 1 within the fiction, 5 on the text); 322 folios and 224 page zones of the manuscript and the notes; 5,404 apparatus entries of the critical edition (5,398 variation units and 6 notes). 1,805 mentions of characters and places in the texts.

## Use
- Open `rtfo-completo.ttl` in Protégé to browse classes and individuals together and run a reasoner (HermiT: consistent); open `rtfo-struttura.owl` for the structure alone.
- Regenerate the inferences: `python scripts/run_rules.py data/rtfo-data.trig rules/rtfo-rules.ru data/rtfo-data-derived.trig`
- Validate the data: `python scripts/validate_shacl.py data/rtfo-data-derived.trig report.txt` (requires `rdflib`, `pyshacl`).
- Local endpoint: `cd endpoint && docker compose up`.

## Named graphs
- `g:rtfo`: the research graph (attributions, texts, avant-text, characters, places, operations).
- `g:apparato-grasso`: the genetic apparatus of M. Grasso's critical edition (2020), encoded with the Critical Apparatus Ontology.
- `g:menzioni`: the texts that name a character or a place (`rtfo:refersTo` from an apparatus reading or from a text of the notes or of the novel to the entity). The match uses the name forms of each entity (`skos:hiddenLabel`); it is not an interpretation.
- `g:derivato/R0` … `g:derivato/R3b` (with `R1b`, plans that guided the writing of a chapter, and `R1c`, the genetic work of the novel) and `g:derivato/R6`: rule inferences, one graph per rule.
- `g:derivato/R7/<stage>`: attributions inherited by persistence (see below).
- One graph per genetic stage with the attributions and mentions it attests (rules R4, R4b and R5: `d:E_Appunti_API10`, `d:E_Manuscript_API10`, `d:E_Typescript_FE16RomanziIV`, `d:E_Edition1950b`) and `g:mondo-reale` (the real world as told by the testimonies).
- `g:meta`: provenance (PROV-O).

**Persistence (R7).** An attribution held in one complete text holds in the next one (manuscript A → typescript dA → 1950a → 1950b) unless a recorded operation of that stage replaces it or transforms the entity it is about: the principle of inertia, as in the Event Calculus. The notes are not a starting point, because they are partial plans: what they say passes to the novel only through an attribution attested in A. It is a defeasible, closed-world inference: where a change is not yet recorded, an outdated attribution may be carried forward. Inherited attributions are new individuals (`<attribution>__<stage>`) with `rtfo:inStage`, `prov:wasDerivedFrom` the attested attribution and `rtfo:inferredByPersistence true`. The rule is defined in SPARQL in `rtfo-rules.ru`; `run_rules.py` executes it in Python for speed.

Shortcuts (`rtfo:evolvesTo`, `rtfo:isAvantTextOf`, `rtfo:isFictionalAnalogOf`, `rtfo:hasState`, `rtfo:hasTrait`, `rtfo:hasFictionalParticipant`, `rtfo:fictionallyTookPlaceIn`, `rtfo:refersTo`) and stage graphs are derived only from the attributions held by G. Arena; attributions by other scholars remain queryable in their names. Prefix `g:` = `https://w3id.org/rtfo/graph/`, `d:` = `https://w3id.org/rtfo/data/`.

## Licence
See `LICENSE`. Ontology and public data CC BY 4.0; code MIT.

## Versions
1.0 (2025): `rtfo_ontology/rtfo_v1.0_abox.owl`, kept unchanged in this folder and in tag `v1.0` (release *RTFO 1.0 (2025)*). 1.1.0: see `CHANGELOG.md` and the release *RTFO 1.1.0*.
