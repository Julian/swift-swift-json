# swift-swift-json

[![Conformance](https://github.com/ThorFuchs/swift-swift-json/actions/workflows/conformance.yml/badge.svg)](https://github.com/ThorFuchs/swift-swift-json/actions/workflows/conformance.yml)
[![Rebuild Bowtie Image](https://github.com/ThorFuchs/swift-swift-json/actions/workflows/build.yml/badge.svg)](https://github.com/ThorFuchs/swift-swift-json/actions/workflows/build.yml)
[![Swift 6.2+](https://img.shields.io/badge/Swift-6.2%2B-F05138.svg)](https://www.swift.org)
[![JSON Schema 2020-12](https://img.shields.io/badge/JSON%20Schema-2020--12-blue.svg)](https://json-schema.org/draft/2020-12)
[![License](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)

A [Bowtie](https://github.com/bowtie-json-schema/bowtie) test harness for
[Swift-JSON](https://github.com/ThorFuchs/Swift-JSON), an exact JSON library
family for Swift with a JSON Schema Draft 2020-12 validator.

Bowtie runs the official [JSON Schema Test Suite](https://github.com/json-schema-org/JSON-Schema-Test-Suite)
against many implementations and publishes the results at
[bowtie.report](https://bowtie.report). This harness lets Bowtie talk to
Swift-JSON: it reads Bowtie's requests on standard input, validates with
Swift-JSON's `JSONSchema` product and writes the results to standard output.

## Results

Draft 2020-12, Bowtie 2026.11.4, JSON Schema Test Suite `58cec05`, run locally on
2026-12-21:

| Suite | Tests | Result |
|---|---:|---|
| Validation, required | 1390 | all pass |
| Annotations | 55 | all pass with the fixes in [Swift-JSON#221](https://github.com/ThorFuchs/Swift-JSON/pull/221); 53 with Swift-JSON 1.14.0 |
| Validation, optional | 185 | 160 pass; the rest are expected, see below |

The optional failures have known causes:

- **`dependencies` (14 tests).** The keyword was split into `dependentRequired`
  and `dependentSchemas` in 2019-09. Swift-JSON implements Draft 2020-12 only.
- **Earlier drafts (2 tests).** References to draft-07 and 2019-09 meta-schemas
  are refused with a dialect error, by design.
- **High-precision decimals (9 tests).** Bowtie reads the suite with Python
  floats, so `0.123456789123456789` and `0.123456789123456788` reach every
  harness as the same number. Swift-JSON compares decimals exactly and passes
  these tests when it receives the original text.

The [Conformance](https://github.com/ThorFuchs/swift-swift-json/actions/workflows/conformance.yml)
workflow reruns both suites on every change and every week; its job summary has
the current numbers.

## What the harness supports

| | |
|---|---|
| Dialects | Draft 2020-12 (`https://json-schema.org/draft/2020-12/schema`) |
| Output | `flag` for the validation suite, `annotations` for the annotation suite |
| References | Offline, from the registry Bowtie sends with each case; nothing is fetched |
| `format` | An annotation, as Draft 2020-12 specifies by default |
| Meta-schemas | Swift-JSON's bundled, integrity-checked Draft 2020-12 meta-schemas |

Annotations are reported with their absolute keyword location, so Bowtie can
place an annotation reached through `$ref` or `$dynamicRef` at the keyword that
produced it.

## Run it yourself

You need Docker or Podman and [Bowtie](https://docs.bowtie.report/en/stable/#installation).

```sh
docker build -t localhost/swift-swift-json .

bowtie suite -i localhost/swift-swift-json 2020-12 | bowtie summary
bowtie annotation-suite -i localhost/swift-swift-json 2020-12 | bowtie summary
```

Pushes to `main` also publish the image to
`ghcr.io/thorfuchs/swift-swift-json`.

## How it works

```
Bowtie ──stdin──▶ BowtieSwiftJSON ──▶ Swift-JSON JSONSchemaCompiler / CompiledJSONSchema
       ◀─stdout──        (one JSON request and one response per line)
```

- `Sources/BowtieSwiftJSON/main.swift` implements Bowtie's IHOP protocol
  (`start`, `dialect`, `run`, `stop`) with Swift-JSON's own parser and writer,
  so numbers and strings stay exact on the way in and out.
- A case's registry becomes a `JSONSchemaRegistry`; the schema is compiled once
  per case and every test instance is validated against it.
- A schema that cannot be compiled, or an evaluation that throws, is reported
  to Bowtie as an errored case rather than crashing the harness.
- The `Dockerfile` builds a release binary with the Swift standard library
  linked in and copies Swift-JSON's resource bundle next to it, because the
  bundled meta-schemas are loaded from there.
- `Package.resolved` pins the Swift-JSON version; Dependabot proposes updates.

## Related projects

- [Swift-JSON](https://github.com/ThorFuchs/Swift-JSON): the library under test.
- [Bowtie](https://github.com/bowtie-json-schema/bowtie) and
  [bowtie.report](https://bowtie.report): the meta-validator and its public results.
- [JSON Schema Test Suite](https://github.com/json-schema-org/JSON-Schema-Test-Suite):
  the official cases Bowtie runs.
- [swift-swift-json-schema](https://github.com/bowtie-json-schema/swift-swift-json-schema):
  Bowtie's harness for the other Swift implementation,
  [ajevans99/swift-json-schema](https://github.com/ajevans99/swift-json-schema).
- [Swift-MCP-Extensions](https://github.com/ThorFuchs/Swift-MCP-Extensions):
  uses Swift-JSON to validate MCP tool schemas.

## Contributing

Bug reports and pull requests are welcome, see [CONTRIBUTING.md](CONTRIBUTING.md).
A wrong result in a test case is usually a Swift-JSON bug: please report it at
[Swift-JSON's issues](https://github.com/ThorFuchs/Swift-JSON/issues).

## License

[Apache License 2.0](LICENSE).
