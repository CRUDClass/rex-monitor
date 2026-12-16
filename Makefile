GO ?= go
VERSION ?= 0.1.1

.PHONY: build test vet release

build:
	$(GO) build -trimpath -ldflags "-s -w" -o bin/rex-monitor ./cmd/rex-monitor

test:
	$(GO) test ./...

vet:
	$(GO) vet ./...

release:
	VERSION=$(VERSION) ./scripts/release.sh
