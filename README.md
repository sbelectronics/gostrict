# gostrict

`gostrict` is a profanity and inappropriate-language classifier designed for short, user-visible ASCII strings (such as player names and place names). It is a Go port of the core algorithm from [rustrict](https://github.com/finnbear/rustrict).

Like `rustrict`, `gostrict` avoids the classic Scunthorpe problem. Legitimate words like "Crassus", "Conspicuous", "assassin", and "glass" pass through smoothly, while evasive profanity like "$hit", "f*u*c*k", and "shhhhit" are reliably caught.

## Features

- **Rich Classification:** Supports multiple categories (`Profane`, `Offensive`, `Sexual`, `Mean`, `Evasive`) and severity levels (`Mild`, `Moderate`, `Severe`). You get a bitset back and decide your own policy.
- **Resistant to Evasion:** Designed to catch intentional attempts to bypass filters:
  - **Leet substitutions:** Catches alternative spellings like `$hit` or `@ss`.
  - **Repeated characters:** Catches drawn-out words like `craaaap`.
  - **Punctuation spacing:** Catches separated characters like `f*u*c*k` or `f.u.c.k` while properly respecting hard spaces.
  - **Self-censoring:** Recognizes common self-censoring patterns as still inappropriate.
- **Resistant to False Positives:**
  - Solves the Scunthorpe problem: A benign word (e.g. "**ass**assin") containing a profanity substring is properly allowed.
  - Multi-word safety: Protects benign word combinations (e.g. "pu**sh it**").
  - Includes an explicit "safe phrase" list for known false positive edge-cases.
- **Fast & Lightweight:**
  - `O(n)` analysis speed using a custom Trie (no expensive Regex).
  - **Self-contained:** The dictionaries are embedded directly in the binary using `go:embed`. There are no runtime data files and no dependencies outside the Go standard library.

## Limitations vs rustrict

Because `gostrict` was built to validate standard ASCII inputs (like game handles), it intentionally omits some of the heavier chat-focused features from `rustrict`:
- Evaluates ASCII only (drops Unicode confusables, diacritic folding, and Bi-directional Unicode).
- It classifies only; it does not replace profanity with asterisks (`***`).
- Does not maintain per-user context state or chat history scoring.

## Installation

```bash
go get github.com/sbelectronics/gostrict
```

## Usage

```go
package main

import (
	"fmt"
	"github.com/sbelectronics/gostrict"
)

func main() {
	text := "This is a clean string."
	
	// Quick check using the default reject mask
	if gostrict.IsInappropriate(text) {
		fmt.Println("Text is inappropriate!")
	} else {
		fmt.Println("Text is okay.")
	}
	
	// Analyze in detail to get the exact categories and severity
	result := gostrict.Analyze(text)
	
	if result.Is(gostrict.Profane) {
		fmt.Println("Text contains profanity.")
	}
	if result.Is(gostrict.Severe) {
		fmt.Println("Text contains severe language.")
	}
}
```

## Customizing the Censor

If you need to layer your own vocabulary on top of the built-in dictionary, you can create a custom `Censor` instance:

```go
censor := gostrict.New()

// Teach it a new profanity with a specific category and severity
censor.AddWord("znorp", gostrict.Offensive|gostrict.Severe)

// Allow-list a specific phrase to cancel any profanity it contains
censor.AddSafe("znorptown")
```

## Development

Use the included `Makefile` for standard Go development commands.

Run unit tests:
```bash
make test
```

## License

This project includes data from [rustrict](https://github.com/finnbear/rustrict), which is dual-licensed under the MIT and Apache 2.0 licenses. See `LICENSE-rustrict.md` and `data/README.md` for more details.
