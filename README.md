# RTFO — Real-To-Fictional Ontology

[![License: CC BY 4.0](https://img.shields.io/badge/License-CC%20BY%204.0-lightgrey.svg)](https://creativecommons.org/licenses/by/4.0/) [![Documentation](https://img.shields.io/badge/docs-pyLODE-blue)](https://w3id.org/rtfo/ontology) [![Diagram](https://img.shields.io/badge/diagram-WebVOWL-orange)](https://service.tib.eu/webvowl/#iri=https://giu-arena.github.io/RTFO/ontology/rtfo.owl)

**RTFO** is an OWL 2 ontology and a knowledge graph for the genesis of literary works: textual and biographical avant-text, the genetic apparatus, and the transposition of real people, places and events into fiction. Every interpretation is a signed attribution (factoid) that states who holds it, on which source and with which criterion, so that readings by different scholars can be compared. The case study is Cesare Pavese's *La luna e i falò* (1950).

*RTFO è un'ontologia OWL 2 e un grafo di conoscenza per la genesi delle opere letterarie: avantesto testuale e biografico, apparato genetico, trasposizione di persone, luoghi ed eventi reali nella finzione. Ogni interpretazione è un'attribuzione firmata: dice chi la sostiene, su quale fonte e con quale criterio. Caso di studio: Cesare Pavese, La luna e i falò.*

- Ontology IRI: `https://w3id.org/rtfo/ontology` — version 1.1.0 (`https://w3id.org/rtfo/ontology/1.1.0`)
- Documentation: https://giu-arena.github.io/RTFO/ontology/
- SPARQL in the browser: https://giu-arena.github.io/RTFO/sparql.html
- Article: Arena, G. (2025). *Humanities* 14(8), 162. https://doi.org/10.3390/h14080162

## Files
| File or folder | Content |
| --- | --- |
| `rtfo-completo.ttl` | **the whole ontology in one file**: classes, properties and all individuals (research data, the apparatus of the critical edition, the mentions of characters and places, the derived links), with CIDOC CRM 7.1.3 and LRMoo 1.1.1 included. Open it in Protégé and run HermiT. |
| `rtfo-struttura.owl` | the structure only (classes, properties, axioms, vocabularies), with CIDOC CRM and LRMoo included; no individuals. |
| `ontology/` | the modules published at `https://w3id.org/rtfo/…`: `rtfo.ttl` (core), `rtfo-vocabularies.ttl` (SKOS), `rtfo-cao.ttl` (critical apparatus), `rtfo-shapes.ttl` (SHACL), `alignments/` (CAO, GENO, PROV-O, RiC-O; map of the 1.0 terms and individuals) |
| `rules/` | the SPARQL file that produces the derived links included in `rtfo-completo.ttl` |
| `docs/` | the web pages: documentation of the ontology and SPARQL in the browser |

Each attribution carries the stage of the text it belongs to (`rtfo:inStage`); attributions carried into a later stage because nothing changes them there have `rtfo:inferredByPersistence true` and `prov:wasDerivedFrom` the original attribution. Derived links come only from the attributions held by G. Arena; attributions by other scholars remain queryable in their names. Third-party texts are shortened in the public version.

## Data in numbers (1.1.0)
699 attributions (619 by G. Arena; 61 by M. Grasso; 12 by A. Di Silvestro; 4 by F. Vaccaneo; 3 by A. Sichera), each with source and interpretation criterion; 135 genetic operations (112 between stages of the text or within one stage, 17 from the real to the fictional, 1 within the fiction, 5 on the text); 322 folios and 224 page zones of the manuscript and the notes; 5,404 apparatus entries of the critical edition (5,398 variation units and 6 notes). 1,805 mentions of characters and places in the texts.

## Licence
See `LICENSE`. Ontology and public data CC BY 4.0; code MIT (`LICENSE-CODE`).

## Versions
1.0 (2025): release *RTFO 1.0 (2025)*, tag `v1.0`. 1.1.0: see `CHANGELOG.md` and the release *RTFO 1.1.0*.
