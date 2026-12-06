# RTFO — Real-To-Fictional Ontology

[![License: CC BY 4.0](https://img.shields.io/badge/License-CC%20BY%204.0-lightgrey.svg)](https://creativecommons.org/licenses/by/4.0/) [![Documentation](https://img.shields.io/badge/docs-pyLODE-blue)](https://w3id.org/rtfo/ontology) [![Diagram](https://img.shields.io/badge/diagram-WebVOWL-orange)](https://service.tib.eu/webvowl/#iri=https://giu-arena.github.io/RTFO/ontology/rtfo.owl)

**RTFO** is an OWL 2 ontology and a knowledge graph for the genesis of literary works: textual and biographical avant-text, the genetic apparatus, and the transposition of real people, places and events into fiction. Every interpretation is a signed attribution (factoid) that states who holds it, on which source and with which criterion, so that readings by different scholars can be compared. The case study is Cesare Pavese's *La luna e i falò* (1950).

*RTFO è un'ontologia OWL 2 e un grafo di conoscenza per la genesi delle opere letterarie: avantesto testuale e biografico, apparato genetico, trasposizione di persone, luoghi ed eventi reali nella finzione. Ogni interpretazione è un'attribuzione firmata: dice chi la sostiene, su quale fonte e con quale criterio. Caso di studio: Cesare Pavese, La luna e i falò.*

- Ontology IRI: `https://w3id.org/rtfo/ontology` — version 1.1.0 (`https://w3id.org/rtfo/ontology/1.1.0`)
- Documentation: https://giu-arena.github.io/RTFO/ontology/
- SPARQL in the browser: https://giu-arena.github.io/RTFO/sparql.html
- Article: Arena, G. (2025). *Humanities* 14(8), 162. https://doi.org/10.3390/h14080162

## Repository
| Folder | Content |
| --- | --- |
| `ontology/` | `rtfo.ttl` (core; also `.owl`, `.jsonld`, `.nt`), `rtfo-vocabularies.ttl`, `rtfo-cao.ttl`, `rtfo-shapes.ttl`, `alignments/`, `imports/` (CIDOC CRM 7.1.3, LRMoo 1.1.1, RiC-O 1.1 — used directly in the data for archival description and letters —, OWL declarations), `catalog-v001.xml`, `rtfo-full.ttl` (open this in Protégé) |
| `data/` | `rtfo-data.trig` (named graphs), `rtfo-data-derived.trig` (with the rule inferences), `abbreviazioni.csv` (third-party texts shortened in the public version) |
| `rtfo-popolata.ttl` | populated version for Protégé: ontology (with CIDOC CRM and LRMoo, no imports to resolve), research data and rule inferences in one file; without the apparatus |
| `rtfo-ontologia-e-dati.ttl` | ontology and all data graphs (apparatus included) in a single Turtle file |
| `rules/` | SPARQL Update rules R0–R6 (`rtfo-rules.ru`) |
| `queries/` | competency questions (SPARQL), including the queries of the article (`cq_art_*`) |
| `tests/` | SHACL validation, integrity checks, competency-question counts |
| `scripts/` | rules, validation, release and documentation build |
| `docs/` | GitHub Pages: ontology documentation made with pyLODE (`ontology/index.html`, Italian `index-it.html`, vocabularies, apparatus module), bilingual index with usage counts, SPARQL page |
| `endpoint/` | local Fuseki SPARQL server (Docker) |
| `w3id/` | redirect rules for w3id.org |
| `rtfo_ontology/` | **version 1.0 (2025)**, the ontology published with the article in *Humanities*: kept unchanged for reference (also in tag `v1.0`); not used by 1.1.0 |

## Data in numbers (1.1.0)
536 attributions (455 by G. Arena; 62 by M. Grasso; 12 by A. Di Silvestro; 4 by F. Vaccaneo; 3 by A. Sichera), each with source and interpretation criterion; 117 operations (104 on fictional entities); 322 pages and 224 zones of the manuscript and the notes; 5,398 apparatus entries of the critical edition.

## Use
- Open `rtfo-popolata.ttl` in Protégé to browse classes and individuals together and run a reasoner (HermiT: consistent); open `ontology/rtfo-full.ttl` for the ontology alone (the catalogue resolves the imports offline).
- Regenerate the documentation: `python scripts/build_docs.py` then `python scripts/build_pylode.py` (needs `pip install pylode`).
- Regenerate the inferences: `python scripts/run_rules.py data/rtfo-data.trig rules/rtfo-rules.ru data/rtfo-data-derived.trig`
- Run the tests: `python tests/run_tests.py data/rtfo-data-derived.trig` (requires `rdflib`, `pyshacl`).
- Local endpoint: `cd endpoint && docker compose up`.

## Named graphs
- `g:rtfo`: the research graph (attributions, texts, avant-text, characters, places, operations).
- `g:apparato-grasso`: the genetic apparatus of M. Grasso's critical edition (2020), encoded with the Critical Apparatus Ontology.
- `g:derivato/R0` … `g:derivato/R3b`: rule inferences, one graph per rule.
- One graph per genetic stage (`d:E_Appunti_API10`, `d:E_Manuscript_API10`, `d:E_Typescript_FE16RomanziIV`, `d:E_Edition1950a`, `d:E_Edition1950b`) and `g:mondo-reale` (the real world as told by the testimonies).
- `g:meta`: provenance (PROV-O).

Shortcuts (`rtfo:evolvesTo`, `rtfo:isAvantTextOf`, `rtfo:isFictionalAnalogOf`) and stage graphs are derived only from the attributions held by G. Arena; attributions by other scholars remain queryable in their names. Prefix `g:` = `https://w3id.org/rtfo/graph/`, `d:` = `https://w3id.org/rtfo/data/`.

## Licence
See `LICENSE`. Ontology and public data CC BY 4.0; code MIT.

## Versions
1.0 (2025): `rtfo_ontology/rtfo_v1.0_abox.owl`, kept unchanged in this folder and in tag `v1.0` (release *RTFO 1.0 (2025)*). 1.1.0: see `CHANGELOG.md` and release *RTFO 1.1.0*.
