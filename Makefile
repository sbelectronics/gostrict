.PHONY: test build fmt vet clean

test:
	go test -v ./...

build:
	go build ./...

fmt:
	go fmt ./...

vet:
	go vet ./...

clean:
	go clean
