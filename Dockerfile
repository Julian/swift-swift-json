FROM swift:6.2-noble AS build
WORKDIR /app
COPY Package.swift Package.resolved ./
RUN swift package resolve
COPY Sources ./Sources

# Record the Swift-JSON and Swift versions for Bowtie's start response.
RUN SWIFT_JSON_VERSION=$(sed -n '/"identity" : "swift-json"/,/"version"/s/.*"version" : "\([^"]*\)".*/\1/p' Package.resolved) \
 && LANGUAGE_VERSION=$(swift --version 2>&1 | sed -n 's/.*Swift version \([^ ]*\).*/\1/p' | head -n 1) \
 && printf 'let swiftJSONVersion: String? = "%s"\nlet swiftVersion: String? = "%s"\n' "$SWIFT_JSON_VERSION" "$LANGUAGE_VERSION" \
    > Sources/BowtieSwiftJSON/Version.swift \
 && cat Sources/BowtieSwiftJSON/Version.swift

# Swift-JSON ships the Draft 2020-12 meta-schemas as a resource bundle,
# which has to sit next to the executable.
RUN swift build -c release --static-swift-stdlib \
 && BIN="$(swift build -c release --show-bin-path)" \
 && mkdir /harness \
 && cp "$BIN/BowtieSwiftJSON" /harness/ \
 && cp -R "$BIN"/*.resources /harness/

FROM ubuntu:24.04
COPY --from=build /harness /harness
CMD ["/harness/BowtieSwiftJSON"]
