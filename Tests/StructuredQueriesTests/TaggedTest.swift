import StructuredQueries
import Tagged
import Testing

extension Tagged: _OptionalPromotable where RawValue: _OptionalPromotable {}
extension Tagged: QueryBindable where RawValue: QueryBindable {}
extension Tagged: QueryDecodable where RawValue: QueryDecodable {}
extension Tagged: QueryExpression where RawValue: QueryExpression {
  public var queryFragment: QueryFragment {
    rawValue.queryFragment
  }
}

extension Tagged: QueryRepresentable where RawValue: QueryRepresentable {
  public typealias QueryOutput = Tagged<Tag, RawValue.QueryOutput>
  public var queryOutput: QueryOutput {
    QueryOutput(rawValue: self.rawValue.queryOutput)
  }
  public init(queryOutput: QueryOutput) {
    self.init(rawValue: RawValue(queryOutput: queryOutput.rawValue))
  }
}

extension Tagged: SQLiteType where RawValue: SQLiteType {
  public static var typeAffinity: SQLiteTypeAffinity {
    RawValue.typeAffinity
  }
}

// ---
struct LUUID: Equatable {
  let uuidString: String
}

extension LUUID: QueryBindable {
  public var queryBinding: QueryBinding {
    .text(uuidString)
  }
}
extension LUUID: QueryDecodable {
  struct DecodingError: Swift.Error {}
  init(decoder: inout some QueryDecoder) throws {
    guard let uuidString = try decoder.decode(String.self)
    else { throw DecodingError() }
    self = LUUID(uuidString: uuidString)
  }
}

@Test
func testTaggedOptional() {
  assertQuery(TaggedItem.all) {
    """
    SELECT "taggedItem"."id", "taggedItem"."tag", "taggedItem"."maybeTag"
    FROM "taggedItem"
    """
  } results: {
    """
    The operation couldn’t be completed. (StructuredQueriesTests.LUUID.DecodingError error 1.)
    """
  }
}


