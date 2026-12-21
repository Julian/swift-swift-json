// A Bowtie test harness for Swift-JSON's JSON Schema 2020-12 validator.
// It speaks Bowtie's IHOP protocol (version 1): one JSON request per line on
// standard input, one JSON response per line on standard output.

import Foundation
import JSON
import JSONSchema

let draft202012 = "https://json-schema.org/draft/2020-12/schema"

struct HarnessError: Error, CustomStringConvertible {
  let description: String
}

func log(_ message: String) {
  FileHandle.standardError.write(Data((message + "\n").utf8))
}

func object(_ members: [(String, JSON)]) throws -> JSON {
  .object(try JSONObject(members: members.map { JSONMember($0.0, value: $0.1) }))
}

func string(_ value: String?) -> JSON {
  value.map(JSON.string) ?? .null
}

let writer = JSONWriter()

func send(_ response: JSON) throws {
  let line = try writer.writeString(response) + "\n"
  FileHandle.standardOutput.write(Data(line.utf8))
}

func operatingSystem() -> String {
  #if os(Linux)
    return "Linux"
  #elseif os(macOS)
    return "macOS"
  #else
    return "unknown"
  #endif
}

func startResponse() throws -> JSON {
  try object([
    ("version", .number(JSONNumber(integer: 1))),
    (
      "implementation",
      try object([
        ("language", "swift"),
        ("name", "swift-json"),
        ("version", string(swiftJSONVersion)),
        ("homepage", "https://github.com/ThorFuchs/Swift-JSON"),
        ("issues", "https://github.com/ThorFuchs/Swift-JSON/issues"),
        ("source", "https://github.com/ThorFuchs/Swift-JSON"),
        ("dialects", .array([.string(draft202012)])),
        ("os", .string(operatingSystem())),
        ("os_version", .string(ProcessInfo.processInfo.operatingSystemVersionString)),
        ("language_version", string(swiftVersion)),
      ])
    ),
  ])
}

func errored(_ seq: JSON, _ error: any Error) throws -> JSON {
  try object([
    ("seq", seq),
    ("errored", true),
    ("context", try object([("message", .string(String(describing: error)))])),
  ])
}

func annotation(_ item: JSONEvaluationAnnotation) throws -> JSON {
  // Bowtie locates an annotation by where its keyword sits in the schema, not by the
  // evaluation path through $ref. The absolute location gives that; Bowtie maps the
  // root resource and resources embedded in it back to the root schema.
  let location: (String, JSON) =
    if let absolute = item.absoluteKeywordLocation {
      ("absoluteKeywordLocation", .string(absolute.string))
    } else {
      ("keywordLocation", .string(fragment(item.keywordLocation.string)))
    }
  return try object([
    ("keyword", .string(item.keyword.string)),
    ("instanceLocation", .string(item.instanceLocation.string)),
    location,
    ("annotation", item.value),
  ])
}

/// Writes a JSON Pointer as a URI fragment (RFC 6901, section 6).
func fragment(_ pointer: String) -> String {
  let allowed = Set(
    "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-._~!$&'()*+,;=:@/?".utf8)
  var result = "#"
  for byte in pointer.utf8 {
    if allowed.contains(byte) {
      result.unicodeScalars.append(Unicode.Scalar(byte))
    } else {
      result += "%" + String(byte, radix: 16, uppercase: true).leftPadded(to: 2)
    }
  }
  return result
}

extension String {
  func leftPadded(to width: Int) -> String {
    String(repeating: "0", count: max(0, width - count)) + self
  }
}

func run(_ request: JSONObject) throws -> JSON {
  let seq = request["seq"] ?? .null
  guard let testCase = request["case"]?.objectValue,
    let schema = testCase["schema"],
    let tests = testCase["tests"]?.arrayValue
  else { throw HarnessError(description: "malformed run request") }
  let wantsAnnotations = request["output"]?.stringValue == "annotations"

  do {
    var documents: [JSONSchemaDocument] = []
    for member in testCase["registry"]?.objectValue?.members ?? [] {
      documents.append(
        try JSONSchemaDocument(member.value, retrievalURI: JSONSchemaURI(member.key.string)))
    }
    let registry = try JSONSchemaRegistry(documents: documents)
    let options = JSONSchemaOptions(
      output: wantsAnnotations ? .basic : .flag, collectAnnotations: wantsAnnotations)
    let compiled = try JSONSchemaCompiler(options: options).compile(
      JSONSchemaDocument(schema), registry: registry)

    var results: [JSON] = []
    for test in tests {
      guard let instance = test.objectValue?["instance"] else {
        throw HarnessError(description: "test without instance")
      }
      let result = try compiled.validate(instance, options: options)
      if wantsAnnotations {
        let annotations = result.isValid ? try result.annotations.map(annotation) : []
        results.append(
          try object([("valid", .boolean(result.isValid)), ("annotations", .array(annotations))]))
      } else {
        results.append(try object([("valid", .boolean(result.isValid))]))
      }
    }
    return try object([("seq", seq), ("results", .array(results))])
  } catch {
    return try errored(seq, error)
  }
}

let parser = JSONParser()
var started = false

while let line = readLine(strippingNewline: true) {
  if line.isEmpty { continue }
  guard let request = try parser.parse(line).objectValue,
    let command = request["cmd"]?.stringValue
  else {
    log("unreadable request: \(line.prefix(200))")
    exit(1)
  }
  switch command {
  case "start":
    guard request["version"] == .number(JSONNumber(integer: 1)) else {
      log("unsupported IHOP version")
      exit(1)
    }
    started = true
    try send(startResponse())
  case "dialect":
    precondition(started, "dialect before start")
    // Schemas without $schema are treated as Draft 2020-12, the only dialect offered.
    try send(object([("ok", true)]))
  case "run":
    precondition(started, "run before start")
    try send(run(request))
  case "stop":
    precondition(started, "stop before start")
    exit(0)
  default:
    log("unknown command: \(command)")
    exit(1)
  }
}
