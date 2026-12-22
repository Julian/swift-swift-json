# Contributing

Thank you for helping. This repository only connects Swift-JSON to Bowtie, so
most changes are small.

## Where does it belong?

- **A test case gives the wrong result.** That is almost always a Swift-JSON
  bug. Please report it at [Swift-JSON's issues](https://github.com/ThorFuchs/Swift-JSON/issues)
  with the case from the Bowtie report.
- **The harness crashes, misreads a Bowtie request or reports results in the
  wrong shape.** Open an issue here with the bug template.
- **A change in Bowtie's protocol or shared workflows.** Open an issue here and
  link the Bowtie change.

## Rules

- Keep the harness small: one source file, no dependency other than Swift-JSON.
- Swift 6.2 or later, Swift 6 language mode.
- Never fetch schemas from the network; references resolve only from the
  registry Bowtie sends.
- A harness failure is reported to Bowtie as an errored case, not a crash.
- Format Swift sources with `swift format` (configuration in `.swift-format`).

## Checks before a pull request

```sh
swift format lint --strict --recursive Sources
git clone --depth 1 https://github.com/json-schema-org/JSON-Schema-Test-Suite suite
docker build -t localhost/swift-swift-json .
bowtie suite -i localhost/swift-swift-json --dialect 2020-12 suite/validation/tests | bowtie summary --show failures
bowtie annotation-suite -i localhost/swift-swift-json --dialect 2020-12 suite/annotations/tests | bowtie summary --show failures
```

CI runs the same checks: `build.yml` builds and smoke-tests the image with
Bowtie's shared harness workflow, and `conformance.yml` runs the required, optional and annotation suites.

## Commits and pull requests

- One topic per pull request.
- Commit subjects in the imperative ("Add …", "Fix …").
- Pull requests are merged once CI is green.

## License

By contributing you agree that your contribution is licensed under the
[Apache License 2.0](LICENSE).
