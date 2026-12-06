# w3id redirect for RTFO

`rtfo/.htaccess` goes into a pull request to https://github.com/perma-id/w3id.org (create the folder `rtfo/` with this file and a short README naming the maintainer).
It redirects `https://w3id.org/rtfo/...` to the GitHub Pages of this repository (`docs/` folder), with content negotiation for the ontology (Turtle, RDF/XML, JSON-LD, HTML).
Prerequisites: GitHub Pages enabled on `main` / `docs`; release tags named `v1.1.0` etc.
