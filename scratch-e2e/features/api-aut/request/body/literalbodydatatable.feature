@full @api @request @body
Feature: Scratch example — quoted-literal body requests with DataTable, every structural combination

  Exercises:
  `When a '<method>' request to (AUT|[name]) path '<path>', [json|xml] body '<content>';` + a DataTable.
  Two areas of test;
  1. Literal json body with a JSON-Path/Value DataTable override
  2. Literal xml body with an XPath/Value DataTable override
  Test areas also excersize single/double-quotes usage for Method and body, and a spread of
  ValueExpression casts on the DataTable's own Value column (plain string, number:, boolean:).
  Identifying target by name or AUT.
  Bare body cannot take DataTable, so not tested here. yaml also unreachable —
  quoted-literal step patterns' kind-word regex recognises only json/xml/text. See
  filebodydatatable.feature for yaml + DataTable via file-sourced body instead.

  Background: Scratch Target App is running
    Given Application [Scratch Target App] is running

  Scenario Outline: literal json body + DataTable — <methodQuoted> to <target>, <bodyQuoted>
    Excersize Method and body quoting using single or double quotes across
    request target identified by name or AUT, with a JSON-Path/Value DataTable override —
    including number:/boolean: casts on the Value column.
    When a <methodQuoted> request to <target> path '/my-body', [json] body <bodyQuoted>;
      | JSON-Path | Value        |
      | $.a       | 2            |
      | $.b       | new          |
      | $.c       | number:99    |
      | $.d       | boolean:true |
    Examples:
      | methodQuoted | target               | bodyQuoted |
      | 'POST'       | AUT                  | '{"a":1}'  |
      | "POST"       | AUT                  | "{'a':1}"  |
      | 'POST'       | [Scratch Target App] | '{"a":1}'  |
      | "POST"       | [Scratch Target App] | "{'a':1}"  |
      | 'PUT'        | AUT                  | '{"a":1}'  |
      | "DELETE"     | AUT                  | "{'a':1}"  |
      | 'PUT'        | [Scratch Target App] | '{"a":1}'  |
      | "DELETE"     | [Scratch Target App] | "{'a':1}"  |

  Scenario Outline: literal xml body + DataTable — <methodQuoted> to <target>, <bodyQuoted>
    Excersize Method and body quoting using single or double quotes across
    request target identified by name or AUT, with an XPath/Value DataTable override.
    When a <methodQuoted> request to <target> path '/my-body', [xml] body <bodyQuoted>;
      | XPath | Value   |
      | /a    | updated |
    Examples:
      | methodQuoted | target               | bodyQuoted |
      | 'POST'       | AUT                  | '<a>1</a>' |
      | "POST"       | AUT                  | "<a>1</a>" |
      | 'POST'       | [Scratch Target App] | '<a>1</a>' |
      | "POST"       | [Scratch Target App] | "<a>1</a>" |
      | 'PUT'        | AUT                  | '<a>1</a>' |
      | "DELETE"     | AUT                  | "<a>1</a>" |
      | 'PUT'        | [Scratch Target App] | '<a>1</a>' |
      | "DELETE"     | [Scratch Target App] | "<a>1</a>" |

  Scenario: the XPath column is always detokenised — independent of the Value column's own 'detokenise' verb
    Targets element by name resolved at run time. Path column detokenises by default
    ('Detokenise XPath column' setting) — no step wording needed.
    'setting;defaultValue: "a"' resolves to 'a', targeting same root element '/a'.
    When a 'POST' request to AUT path '/my-body', [xml] body '<a>1</a>';
      | XPath                              | Value   |
      | /<%setting;defaultValue: "a"%>     | updated |

  Scenario: 'xml:' casts a DataTable Value cell to splice a whole element in — replace and create
    Replaces existing element wholesale (tag, attributes, content — not merge) and
    creates brand-new element same way. XPath column addresses node; fragment's own
    root tag supplies what gets spliced in.
    When a 'POST' request to AUT path '/my-body', [xml] body '<a><b>1</b><c>2</c></a>';
      | XPath       | Value                                            |
      | /a/b        | xml:<b wibble="wobble">more bye</b>              |
      | /a/newchild | xml:<newchild region="east">created</newchild>   |

  Scenario: 'xml:' composes with 'detokenise'/'file' — the spliced fragment can be detokenised or file-sourced first
    'detokenise' resolves token inside fragment's own text before xml: parses it;
    'file' loads fragment from file first. Fixture testdata/request-body/fragment.xml
    holds standalone element. 'file,detokenise,xml:' (third row) loads, resolves
    token in loaded content, then casts — fixture
    testdata/request-body/fragmentToken.xml.
    When a 'POST' request to AUT path '/my-body', [xml] body '<a><b>1</b><c>2</c><d>3</d></a>';
      | XPath | Value                                                        |
      | /a/b  | detokenise,xml:<b wibble="<%setting;defaultValue: 'wobble'%>">resolved</b> |
      | /a/c  | file,xml:request-body/fragment.xml                          |
      | /a/d  | file,detokenise,xml:request-body/fragmentToken.xml          |

  Scenario: cross-protocol — a JSON-Path DataTable row sets a property to literal XML text
    JSON string value is just text — no special handling. Plain (uncast) Value cell
    sets literal string; 'xml:' would splice fragment instead.
    When a 'POST' request to AUT path '/my-body', [json] body '{"a":1}';
      | JSON-Path  | Value              |
      | $.payload  | <a><b>1</b></a>    |

  Scenario: cross-protocol — an XPath DataTable row sets an element's text to literal JSON text
    XML element text is just text — no special handling. Plain (uncast) Value cell
    sets literal string.
    When a 'POST' request to AUT path '/my-body', [xml] body '<a><payload>x</payload></a>';
      | XPath        | Value       |
      | /a/payload   | {"b":1}     |

  Scenario: '_undefined'/'_null' sentinel behaviour on the JSON-Path DataTable Value column — bare, cast, and composed forms
    - Bare '_undefined' deletes property; bare '_null' sets real `null`.
    - 'json:_undefined'/'json:_null' (unquoted) behave same, though neither valid
      JSON syntax alone.
    - 'file,json:...'/'detokenise,json:<%...%>' compose through loading/detokenising
      to same bare behaviour.
    - Quoted 'json:"_undefined"'/'json:"_null"' sets literal string instead — never
      deletes/nulls, since resolved value is identical to bare form and only
      `ValueExpression` (still holding original quoted/unquoted text) can tell them
      apart.
    Fixtures testdata/request-body/sentinelUndefined.txt, sentinelNull.txt hold bare
    sentinel text, for 'file,json:' form.
    When a 'POST' request to AUT path '/my-body', [json] body '{"a":1,"b":2,"c":3,"d":4,"e":5,"f":6,"g":7,"h":8,"i":9,"j":10}';
      | JSON-Path | Value                                              |
      | $.a       | _undefined                                        |
      | $.b       | _null                                              |
      | $.c       | json:_undefined                                    |
      | $.d       | json:_null                                         |
      | $.e       | json:"_undefined"                                  |
      | $.f       | json:"_null"                                       |
      | $.g       | file,json:request-body/sentinelUndefined.txt       |
      | $.h       | file,json:request-body/sentinelNull.txt            |
      | $.i       | detokenise,json:<%setting;defaultValue: "_undefined"%> |
      | $.j       | detokenise,json:<%setting;defaultValue: "_null"%>  |

  Scenario Outline: literal <bodyKind> body + DataTable (<Logging Level>)
    Crosses logging level with one representative json and one representative xml
    case, not full combination above.
    Given Logging level is set to [<Logging Level>]
    When a 'POST' request to AUT path '/my-body', [<bodyKind>] body <bodyQuoted>;
      | <pathColumn> | Value   |
      | <path>       | updated |
    Examples:
      | Logging Level         | bodyKind | bodyQuoted | pathColumn | path |
      | Test Information      | json     | '{"a":1}'  | JSON-Path  | $.a  |
      | Test Information      | xml      | '<a>1</a>' | XPath      | /a   |
      | Test Debug            | json     | '{"a":1}'  | JSON-Path  | $.a  |
      | Test Debug            | xml      | '<a>1</a>' | XPath      | /a   |
      | Framework Information | json     | '{"a":1}'  | JSON-Path  | $.a  |
      | Framework Information | xml      | '<a>1</a>' | XPath      | /a   |
      | Framework Debug       | json     | '{"a":1}'  | JSON-Path  | $.a  |
      | Framework Debug       | xml      | '<a>1</a>' | XPath      | /a   |
