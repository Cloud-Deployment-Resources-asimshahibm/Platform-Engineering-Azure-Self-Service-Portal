.PHONY: secrets deploy verify destroy build
secrets: ; ./scripts/set-secrets.sh
deploy:  ; ./scripts/deploy.sh
verify:  ; ./scripts/verify.sh
destroy: ; ./scripts/destroy.sh
build:   ; cd portal && corepack enable && yarn install --immutable && yarn tsc && yarn --cwd packages/backend build
