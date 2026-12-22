# swift-swift-json

[![Conformance](https://github.com/bowtie-json-schema/swift-swift-json/actions/workflows/conformance.yml/badge.svg)](https://github.com/bowtie-json-schema/swift-swift-json/actions/workflows/conformance.yml)
[![Rebuild Bowtie Image](https://github.com/bowtie-json-schema/swift-swift-json/actions/workflows/build.yml/badge.svg)](https://github.com/bowtie-json-schema/swift-swift-json/actions/workflows/build.yml)
[![Swift 6.2+](https://img.shields.io/badge/Swift-6.2%2B-F05138.svg)](https://www.swift.org)
[![Swift-JSON 2.0.1](https://img.shields.io/badge/Swift--JSON-2.0.1-F05138.svg)](https://github.com/ThorFuchs/Swift-JSON/releases/tag/2.0.1)
[![JSON Schema 2020-12](https://img.shields.io/badge/JSON%20Schema-2020--12-blue.svg)](https://json-schema.org/draft/2020-12)
[![License](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)

A [Bowtie](https://github.com/bowtie-json-schema/bowtie) test harness for
[Swift-JSON](https://github.com/ThorFuchs/Swift-JSON), a dependency-free JSON
library family for Swift with a JSON Schema Draft 2020-12 validator, its own
ECMA-262 regular expressions and exact decimal numbers.

Bowtie runs the official [JSON Schema Test Suite](https://github.com/json-schema-org/JSON-Schema-Test-Suite)
against many implementations and publishes the results at
[bowtie.report](https://bowtie.report). This harness lets Bowtie talk to
Swift-JSON: it reads Bowtie's requests on standard input, validates with
Swift-JSON's `JSONSchema` product and writes the results to standard output.

This harness is part of the Bowtie organization
([bowtie-json-schema/bowtie#3233](https://github.com/bowtie-json-schema/bowtie/issues/3233)).
Until Swift-JSON shows up on bowtie.report, the numbers below come from this
repository's CI.

## Results

Swift-JSON 2.0.1, Draft 2020-12, Bowtie 2026.11.4, JSON Schema Test Suite
`5010d02` (2026-12-22):

| Suite | Tests | Result |
|---|---:|---|
| Validation, required | 1402 | all pass |
| Annotations | 55 | all pass |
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

The [Conformance](https://github.com/bowtie-json-schema/swift-swift-json/actions/workflows/conformance.yml)
workflow reruns all three on every change and every Monday against the latest
suite. The required and annotation suites must pass; its job summary shows the
current numbers and the suite commit.

## Try it

The image is public, so with [Bowtie](https://docs.bowtie.report/en/stable/#installation)
and Docker or Podman you can validate your own schema without building anything:

```sh
cat > schema.json <<'JSON'
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "type": "object",
  "properties": { "age": { "type": "integer", "minimum": 0 } },
  "required": ["name"]
}
JSON
echo '{"name": "Ada", "age": 36}' > good.json
echo '{"age": -1}' > bad.json

bowtie validate -i swift-swift-json schema.json good.json bad.json \
  | bowtie summary --format pretty
```

Add more `-i` options, for example `-i python-jsonschema`, to compare Swift-JSON
with other implementations on the same input.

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

## Run the suites yourself

```sh
git clone --depth 1 https://github.com/json-schema-org/JSON-Schema-Test-Suite suite
docker build -t localhost/swift-swift-json .

bowtie suite -i localhost/swift-swift-json --dialect 2020-12 suite/validation/tests | bowtie summary
bowtie suite -i localhost/swift-swift-json --dialect 2020-12 suite/validation/tests/optional | bowtie summary
bowtie annotation-suite -i localhost/swift-swift-json --dialect 2020-12 suite/annotations/tests | bowtie summary
```

Use `-i swift-swift-json`, Bowtie's short name for
`ghcr.io/bowtie-json-schema/swift-swift-json`, instead of building to test the
published image. Pushes to `main` publish it, tagged with the Swift-JSON version
and `latest`.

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
