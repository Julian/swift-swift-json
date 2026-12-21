# swift-swift-json

A [Bowtie](https://github.com/bowtie-json-schema/bowtie) test harness for
[Swift-JSON](https://github.com/ThorFuchs/Swift-JSON)'s JSON Schema Draft 2020-12 validator.

It answers `flag` runs for the validation suite and `annotations` runs for the annotation suite.
Swift-JSON supports Draft 2020-12 only, resolves references offline from the registry Bowtie sends,
and treats `format` as an annotation (its default).

Build and run it locally:

```sh
docker build -t localhost/swift-swift-json .
bowtie suite -i localhost/swift-swift-json 2020-12
bowtie annotation-suite -i localhost/swift-swift-json 2020-12
```
