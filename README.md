# Bailiwick College

The web site at https://bailiwickcollege.org/: a front door for a family
of sites about the DNS, drawn as the map in a tourist's pamphlet of an
old college. Each building is a link.

![Bailiwick College from the air: a brick gate, a library between two courts, a museum, an observatory and gardens by a river](docs/college.png)

| Building | Site |
|---|---|
| Library | [antiquery.org](https://antiquery.org/), four decades of DNS mailing lists |
| Museum | [rootchanges.org](https://rootchanges.org/), the DNS root zone through the ages |
| Observatory | [tldparams.org](https://tldparams.org/), DNSSEC parameters observed in the DNS, by TLD |
| Laboratory | [whybogus.org](https://whybogus.org/), why a name does not validate |
| Porter | [korimako](https://korimako.mcp.strandkip.nl/), [whēkau](https://whekau.mcp.strandkip.nl/) and [tīeke](https://tieke.mcp.strandkip.nl/), MCP servers for agents |
| Gardens | [kererū](https://doh.strandkip.nl/), an experiment with secure transport in the DNS |

The motto, *Extra fines nihil credimus*, is "we believe nothing from
outside the bounds": a resolver's rule about which records in an answer
are in bailiwick.

There are no scripts, no cookies and no requests to anybody else. Robots
get the same links in plain words at
[/llms.txt](https://bailiwickcollege.org/llms.txt).

## Building

    make         # the site, in public/: needs Python 3 and nothing else
    make test

`tools/draw` holds a small model of the college in three dimensions and
writes it out as one SVG drawing. A merge to `main` deploys to Cloudflare
Workers. [docs/setup.md](docs/setup.md) says how that was set up.

## Problems and suggestions

Open an [issue](https://github.com/strandkip/bailiwick/issues) or a pull
request.

## Licence

The code is under the ISC licence, in [LICENCE](LICENCE). It was written
mostly with an AI model, and it is not settled whether copyright applies
to such code. Where it does, those are the terms; where it does not,
nothing restricts its use.

The artwork is not covered by it: see [LICENCE.artwork](LICENCE.artwork).
The typeface is EB Garamond, under the SIL Open Font License, in
[fonts/LICENCE](fonts/LICENCE).
