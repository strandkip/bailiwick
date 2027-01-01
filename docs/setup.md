# Deploying Bailiwick College

Done once. After that, every push to `main` that passes the tests is
deployed by GitHub Actions. The domain, bailiwickcollege.org, has to be a
zone in the same Cloudflare account.

## 1. The first deploy, and the domain

In a clone of this repository, with Node.js 22.13 or later and Python 3:

    npm ci
    make
    npx wrangler login
    npx wrangler deploy --domain bailiwickcollege.org

`login` opens a browser to ask Cloudflare for permission. The deploy makes
the Worker and attaches the domain to it, with its address records and
certificate. The domain is given here and not in `wrangler.jsonc` because
the token that GitHub gets, next, may change this one Worker and nothing in
the zone. Later deploys leave the domain as it is.

## 2. The deploy token

Until GitHub has a token, the **deploy** job fails. In a clone of
strandkip/conventions, on a machine with curl, jq and a signed-in gh(1):

    tools/deploy-token bailiwick

It prints a link that makes a token for it to work with, asks for that
token, and does the rest. It needs this repository to be public, since
GitHub's environments are not free for private ones.

## 3. Check that it works

    curl -sI https://bailiwickcollege.org/
    curl -s https://bailiwickcollege.org/llms.txt
