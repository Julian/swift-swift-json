# Security policy

This repository is a test harness: a small program that Bowtie runs in a
container to feed JSON Schema test cases to Swift-JSON. It is not meant to be
used as a library or to process untrusted input outside that setup.

## Reporting a vulnerability

Please do not open a public issue or pull request for a security problem.

- A problem in **Swift-JSON** itself (for example a schema or instance that
  makes validation hang, crash or use unbounded memory): report it privately
  at [Swift-JSON's security advisories](https://github.com/ThorFuchs/Swift-JSON/security/advisories/new).
- A problem in **this harness or its container image**: report it privately
  through **Security → Report a vulnerability** on this repository
  ([private vulnerability reporting](https://docs.github.com/en/code-security/security-advisories/guidance-on-reporting-and-writing-information-about-vulnerabilities/privately-reporting-a-security-vulnerability)).

We aim to acknowledge a report within 3 working days. If you are unsure where a
problem belongs, report it here and we will route it.

## Supported versions

Only the latest commit on `main` and the image built from it are supported.
