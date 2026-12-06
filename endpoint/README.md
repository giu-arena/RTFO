# Local SPARQL endpoint (Fuseki)

```
cd endpoint
docker compose up
```
Then open http://localhost:3030 (dataset `rtfo`, endpoint `http://localhost:3030/rtfo/sparql`). The data and the ontology modules are loaded in memory at start-up from `../data` and `../ontology`.
The data are in named graphs. To query all of them at once (as the queries in `../queries/` expect), add `FROM <urn:x-arq:UnionGraph>` after `SELECT …`, or call the endpoint with `default-graph-uri=urn:x-arq:UnionGraph`. To query a single stage or source, use `GRAPH <https://w3id.org/rtfo/graph/...>`.

Check the image version on first use.
