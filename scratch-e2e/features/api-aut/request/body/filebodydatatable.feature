@full @api @request @body
Feature: Scratch example — test-data-file body requests with DataTable, every structural combination

  Exercises:
  `When a '<method>' request to (AUT|[name]) path '<path>', [json|xml|yaml] file [<filename>];` + a DataTable.
  Three areas of test;
  1. File-sourced json body with a JSON-Path/Value DataTable override
  2. File-sourced xml body with an XPath/Value DataTable override
  3. File-sourced yaml body with JSON-Path/Value DataTable override (yaml shares json's
  JSON-Path convention — see APIUtils.resolveRequestHTTPBody's own doc comment for why)
  bin and bare/text files cannot take DataTable — opaque/binary content has no
  structure to mutate.

  Background: Scratch Target App is running
    Given Application [Scratch Target App] is running

  Scenario Outline: <bodyKind> file body + DataTable — <methodQuoted> to <target>
    Excersize Method quoting using single or double quotes across request target identified
    by name or AUT, with path/value DataTable override on top of file-sourced
    json/xml/yaml body.
    When a <methodQuoted> request to <target> path '/my-body', [<bodyKind>] file [<filename>];
      | <pathColumn> | Value   |
      | <path>       | updated |
    Examples:
      | methodQuoted | target               | bodyKind | filename               | pathColumn | path |
      | 'POST'       | AUT                  | json     | request-body/base.json | JSON-Path  | $.a  |
      | "POST"       | [Scratch Target App] | json     | request-body/base.json | JSON-Path  | $.a  |
      | 'PUT'        | AUT                  | xml      | request-body/base.xml  | XPath      | /a   |
      | "PUT"        | [Scratch Target App] | xml      | request-body/base.xml  | XPath      | /a   |
      | 'DELETE'     | AUT                  | yaml     | request-body/base.yaml | JSON-Path  | $.a  |
      | "WIBBLE"     | [Scratch Target App] | yaml     | request-body/base.yaml | JSON-Path  | $.a  |

  Scenario Outline: file body + DataTable (<Logging Level>) — <bodyKind>
    Crosses logging level with representative json file-sourced body + DataTable
    override.
    Given Logging level is set to [<Logging Level>]
    When a 'POST' request to AUT path '/my-body', [<bodyKind>] file [<filename>];
      | JSON-Path | Value   |
      | $.a       | updated |
    Examples:
      | Logging Level         | bodyKind | filename               |
      | Test Information      | json     | request-body/base.json |
      | Test Debug            | json     | request-body/base.json |
      | Framework Information | json     | request-body/base.json |
      | Framework Debug       | json     | request-body/base.json |

  Scenario Outline: file body + DataTable (<Logging Level>) — <bodyKind>
    Crosses logging level with representative json file-sourced body + DataTable
    override.
    Given Logging level is set to [<Logging Level>]
    When a 'POST' request to AUT path '/my-body', [<bodyKind>] file [request-body/base.json];
      | JSON-Path | Value      |
      | $.a       | updated    |
      | $.b       | <filename> |
    Examples:
      | Logging Level         | bodyKind | filename                         |
      | Test Information      | json     | file:request-body/base.json      |
      | Test Debug            | json     | file:request-body/base.json      |
      | Framework Information | json     | file:request-body/base.json      |
      | Framework Debug       | json     | file:request-body/base.json      |
      | Test Information      | json     | file:request-body/base.xml       |
      | Test Debug            | json     | file:request-body/base.xml       |
      | Framework Information | json     | file:request-body/base.xml       |
      | Framework Debug       | json     | file:request-body/base.xml       |
      | Test Information      | json     | file,json:request-body/base.json |
      | Test Debug            | json     | file,json:request-body/base.json |
      | Framework Information | json     | file,json:request-body/base.json |
      | Framework Debug       | json     | file,json:request-body/base.json |
      | Test Information      | json     | file,number:request-body/number.txt    |
      | Test Debug            | json     | file,number:request-body/number.txt    |
      | Framework Information | json     | file,boolean:request-body/boolean.txt  |
      | Framework Debug       | json     | file,boolean:request-body/boolean.txt  |

  Scenario Outline: file body + DataTable (<Logging Level>) — <bodyKind>
    Crosses logging level with representative json file-sourced body + DataTable
    override.
    Given Logging level is set to [<Logging Level>]
    When a 'POST' request to AUT path '/my-body', [<bodyKind>] file [request-body/base.xml];
      | XPath | Value      |
      | /a    | updated    |
      | /a/b  | <filename> |
    Examples:
      | Logging Level         | bodyKind | filename                       |
      | Test Information      | xml      | file:request-body/base.xml     |
      | Test Debug            | xml      | file:request-body/base.xml     |
      | Framework Information | xml      | file:request-body/base.xml     |
      | Framework Debug       | xml      | file:request-body/base.xml     |
      | Test Information      | xml      | file:request-body/base.json    |
      | Test Debug            | xml      | file:request-body/base.json    |
      | Framework Information | xml      | file:request-body/base.json    |
      | Framework Debug       | xml      | file:request-body/base.json    |

  Scenario: yaml file body + DataTable — a spread of ValueExpression casts on the Value column
    Casts number:/boolean:/json: against yaml-sourced body — every other yaml row
    elsewhere in this file sets only plain string.
    When a 'POST' request to AUT path '/my-body', [yaml] file [request-body/base.yaml];
      | JSON-Path | Value                |
      | $.a       | number:99            |
      | $.b       | boolean:true         |
      | $.c       | json:{"nested":true} |

  Scenario: 'xml:' casts a DataTable Value cell to splice a whole element into a file-sourced xml body
    Replaces existing element in file-sourced body. Fixture
    testdata/request-body/base.xml is '<a>1</a>' — 'xml:' never targets attribute,
    so this is element-level replace.
    When a 'POST' request to AUT path '/my-body', [xml] file [request-body/base.xml];
      | XPath   | Value                                     |
      | /a      | xml:<a region="east">more bye</a>         |

  Scenario: 'file,xml:' loads a separate fragment file and splices it in via the Value column
    Fixture testdata/request-body/fragment.xml holds standalone element, loaded fresh
    for Value cell, independent of body's own source file.
    When a 'POST' request to AUT path '/my-body', [xml] file [request-body/base.xml];
      | XPath | Value                               |
      | /a    | file,xml:request-body/fragment.xml  |

  Scenario: the XPath column is always detokenised for a file-sourced xml body too — independent of the Value column's own 'detokenise' verb
    'setting;defaultValue: "a"' resolves to 'a', targeting root element '/a' for
    file-sourced body.
    When a 'POST' request to AUT path '/my-body', [xml] file [request-body/base.xml];
      | XPath                          | Value   |
      | /<%setting;defaultValue: "a"%> | updated |
