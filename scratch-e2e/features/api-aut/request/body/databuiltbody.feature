@full @api @request @body
Feature: Scratch example — JSON/XML body built entirely from a DataTable, every structural combination

  Exercises:
  `When a '<method>' request to (AUT|[name]) path '<path>', [json|xml] body;` + a
  DataTable — no literal/file base at all. `[json]` builds from nothing (empty `{}`)
  purely by DataTable's own JSON-Path/Value rows; `[xml]` builds from nothing too — the
  first XPath row's own path creates the document's root element, since XML has no
  JSON-`{}`-equivalent empty-but-valid literal to start from (see
  `@controlium/utils`'s `XmlUtils.updateXMLDocument`'s own doc comment for the
  underlying mechanism). `yaml`/bare body still have no equivalent — opaque text has no
  structure for a DataTable to mutate at all, and `yaml` has no established "build from
  nothing" convention the way `json`/`xml` now both do.
  Areas of test, per kind:
  1. A single flat row
  2. Multiple rows, nested paths, and (`json` only) a spread of ValueExpression casts
  on the Value column (plain string, number:, boolean:, json:)
  Identifying target by name or AUT.

  Background: Scratch Target App is running
    Given Application [Scratch Target App] is running

  Scenario Outline: (<Logging Level>) - [json] body built entirely from a DataTable — <methodQuoted> to <target>
    Excersize Method quoting using single or double quotes across request target identified
    by name or AUT, with single flat JSON-Path/Value row.
    When setting [Log Level] is '<Logging Level>'
    And a <methodQuoted> request to <target> path '/my-body', [json] body;
      | JSON-Path | Value                |
      | $.name    | [[random;letters;5]] |
    Examples:
      | Logging Level         | methodQuoted | target               |
      | Test Information      | 'POST'       | AUT                  |
      | Test Information      | "POST"       | [Scratch Target App] |
      | Test Information      | 'PUT'        | AUT                  |
      | Test Information      | "DELETE"     | [Scratch Target App] |
      | Test Debug            | 'POST'       | AUT                  |
      | Test Debug            | "POST"       | [Scratch Target App] |
      | Test Debug            | 'PUT'        | AUT                  |
      | Test Debug            | "DELETE"     | [Scratch Target App] |
      | Framework Information | 'POST'       | AUT                  |
      | Framework Information | "POST"       | [Scratch Target App] |
      | Framework Information | 'PUT'        | AUT                  |
      | Framework Information | "DELETE"     | [Scratch Target App] |
      | Framework Debug       | 'POST'       | AUT                  |
      | Framework Debug       | "POST"       | [Scratch Target App] |
      | Framework Debug       | 'PUT'        | AUT                  |
      | Framework Debug       | "DELETE"     | [Scratch Target App] |

  Scenario Outline: (<Logging Level>) - [json] multiple rows, nested paths, and a spread of ValueExpression casts
    Excersize nested-path creation (JsonUtils.updateJSONObject building missing intermediate
    objects/arrays along the way) and every cast kind a DataTable Value cell supports.
    Given setting [Log Level] is '<Logging Level>'
    When a 'POST' request to AUT path '/my-body', [json] body;
      | JSON-Path      | Value                                            |
      | $.name         | Bob                                              |
      | $.age          | number:42                                        |
      | $.active       | boolean:true                                     |
      | $.address.city | London                                           |
      | $.tags[0]      | admin                                            |
      | $.tags[1]      | json:"editor"                                    |
      | $.profile      | detokenise,json:{"nested": <%random;from('true','false')%>} |
    Examples:
      | Logging Level         |
      | Error                 |
      | Test Information      |
      | Test Debug            |
      | Framework Information |
      | Framework Debug       |

  Scenario: [json] an array of objects, built purely from indexed paths — $.items[0].name/$.items[1].name-shaped
    Builds whole array of sibling objects, not just one nested object — each missing
    index/property created same way as any other nested-path row above.
    When a 'POST' request to AUT path '/my-body', [json] body;
      | JSON-Path         | Value |
      | $.items[0].name   | Alice |
      | $.items[0].age    | number:30 |
      | $.items[1].name   | Bob   |
      | $.items[1].age    | number:40 |

  Scenario Outline: [json] body built entirely from a DataTable (<Logging Level>)
    Crosses logging level with representative DataTable-built JSON body.
    Given setting [Log Level] is '<Logging Level>'
    When a 'POST' request to AUT path '/my-body', [json] body;
      | JSON-Path | Value                      |
      | $.name    | Bob                        |
      | $.age     | detokenise,number:<%random;digits;2%> |
    Examples:
      | Logging Level         |
      | Test Information      |
      | Test Debug            |
      | Framework Information |
      | Framework Debug       |

  Scenario Outline: (<Logging Level>) - [xml] body built entirely from a DataTable — <methodQuoted> to <target>
    Single flat XPath/Value row — the row's own path creates the document's root element
    from nothing, the XML equivalent of [json]'s own empty-{} start above.
    When setting [Log Level] is '<Logging Level>'
    And a <methodQuoted> request to <target> path '/my-body', [xml] body;
      | XPath     | Value                |
      | /user/name | [[random;letters;5]] |
    Examples:
      | Logging Level         | methodQuoted | target               |
      | Test Information      | 'POST'       | AUT                  |
      | Test Information      | "POST"       | [Scratch Target App] |
      | Test Information      | 'PUT'        | AUT                  |
      | Test Information      | "DELETE"     | [Scratch Target App] |
      | Test Debug            | 'POST'       | AUT                  |
      | Test Debug            | "POST"       | [Scratch Target App] |
      | Framework Information | 'POST'       | AUT                  |
      | Framework Debug       | 'POST'       | AUT                  |

  Scenario: [xml] multiple rows cascade below the root created by the first row
    The first row's own leading step ('/user') creates the root since the document
    starts genuinely empty; every row after that is an ordinary cascade onto the
    now-existing root, same as any other missing-step create.
    When a 'POST' request to AUT path '/my-body', [xml] body;
      | XPath      | Value |
      | /user/name | Bob   |
      | /user/age  | 42    |
      | /user/address/city | London |

  Scenario: [xml] a single row with a deep, entirely-missing path creates every intermediate element
    One row, four missing levels (/a, /a/b, /a/b/c, /a/b/c/d) — every one of them
    created by this one row alone, the root included.
    When a 'POST' request to AUT path '/my-body', [xml] body;
      | XPath     | Value |
      | /a/b/c/d  | deep  |

  Scenario Outline: [xml] body built entirely from a DataTable (<Logging Level>)
    Crosses logging level with representative DataTable-built XML body.
    Given setting [Log Level] is '<Logging Level>'
    When a 'POST' request to AUT path '/my-body', [xml] body;
      | XPath      | Value                           |
      | /user/name | Bob                             |
      | /user/age  | detokenise:<%random;digits;2%>  |
    Examples:
      | Logging Level         |
      | Test Information      |
      | Test Debug            |
      | Framework Information |
      | Framework Debug       |
