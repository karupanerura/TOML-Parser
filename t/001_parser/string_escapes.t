use strict;
use warnings;
use utf8;

use Test::More;

use TOML::Parser;

# Strings and escapes from TOML 1.1 (#22), using the documents of the
# toml-test suite (https://github.com/toml-lang/toml-test, MIT License).

my @cases = (
    [
        "string/escapes",
        <<'TOML',
backspace     = "|\b."
tab           = "|\t."
newline       = "|\n."
formfeed      = "|\f."
carriage      = "|\r."
quote         = "|\"."
backslash     = "|\\."
delete        = "|\u007F."
unitseparator = "|\u001F."

# \u is escaped, so should NOT be interperted as a \u escape.
notunicode1   = "|\\u."
notunicode2   = "|\u005Cu."
notunicode3   = "|\\u0075."
notunicode4   = "|\\\u0075."
TOML
        {
        "backslash" => "|\\.",
        "backspace" => "|\x{8}.",
        "carriage" => "|\x{d}.",
        "delete" => "|\x{7f}.",
        "formfeed" => "|\x{c}.",
        "newline" => "|\x{a}.",
        "notunicode1" => "|\\u.",
        "notunicode2" => "|\\u.",
        "notunicode3" => "|\\u0075.",
        "notunicode4" => "|\\u.",
        "quote" => "|\".",
        "tab" => "|\x{9}.",
        "unitseparator" => "|\x{1f}.",
        },
    ],
    [
        "string/escape-tricky",
        <<'TOML',
end_esc = "String does not end here\" but ends here\\"
lit_end_esc = 'String ends here\'

multiline_unicode = """
\u00a0"""

multiline_not_unicode = """
\\u0041"""

multiline_end_esc = """When will it end? \"""...""\" should be here\""""

lit_multiline_not_unicode = '''
\u007f'''

lit_multiline_end = '''There is no escape\'''
TOML
        {
        "end_esc" => "String does not end here\" but ends here\\",
        "lit_end_esc" => "String ends here\\",
        "lit_multiline_end" => "There is no escape\\",
        "lit_multiline_not_unicode" => "\\u007f",
        "multiline_end_esc" => "When will it end? \"\"\"...\"\"\" should be here\"",
        "multiline_not_unicode" => "\\u0041",
        "multiline_unicode" => "\x{a0}",
        },
    ],
    [
        "string/multiline",
        <<'TOML',
# NOTE: this file includes some literal tab characters.

equivalent_one = "The quick brown fox jumps over the lazy dog."
equivalent_two = """
The quick brown \


  fox jumps over \
    the lazy dog."""

equivalent_three = """\
       The quick brown \
       fox jumps over \
       the lazy dog.\
       """

whitespace-after-bs = """\
       The quick brown \
       fox jumps over \   
       the lazy dog.\	
       """

no-space = """a\
    b"""

# Has tab character.
keep-ws-before = """a   	\
   b"""

escape-bs-1 = """a \\
b"""

escape-bs-2 = """a \\\
b"""

escape-bs-3 = """a \\\\
  b"""
TOML
        {
        "equivalent_one" => "The quick brown fox jumps over the lazy dog.",
        "equivalent_three" => "The quick brown fox jumps over the lazy dog.",
        "equivalent_two" => "The quick brown fox jumps over the lazy dog.",
        "escape-bs-1" => "a \\\x{a}b",
        "escape-bs-2" => "a \\b",
        "escape-bs-3" => "a \\\\\x{a}  b",
        "keep-ws-before" => "a   \x{9}b",
        "no-space" => "ab",
        "whitespace-after-bs" => "The quick brown fox jumps over the lazy dog.",
        },
    ],
    [
        "string/multiline-quotes",
        <<'TOML',
# Make sure that quotes inside multiline strings are allowed, including right
# after the opening '''/""" and before the closing '''/"""

lit_one = ''''one quote''''
lit_two = '''''two quotes'''''
lit_one_space = ''' 'one quote' '''
lit_two_space = ''' ''two quotes'' '''

one = """"one quote""""
two = """""two quotes"""""
one_space = """ "one quote" """
two_space = """ ""two quotes"" """

mismatch1 = """aaa'''bbb"""
mismatch2 = '''aaa"""bbb'''

# Three opening """, then one escaped ", then two "" (allowed), and then three
# closing """
escaped = """lol\""""""

five-quotes = """
Closing with five quotes
"""""
four-quotes = """
Closing with four quotes
""""
TOML
        {
        "escaped" => "lol\"\"\"",
        "five-quotes" => "Closing with five quotes\x{a}\"\"",
        "four-quotes" => "Closing with four quotes\x{a}\"",
        "lit_one" => "'one quote'",
        "lit_one_space" => " 'one quote' ",
        "lit_two" => "''two quotes''",
        "lit_two_space" => " ''two quotes'' ",
        "mismatch1" => "aaa'''bbb",
        "mismatch2" => "aaa\"\"\"bbb",
        "one" => "\"one quote\"",
        "one_space" => " \"one quote\" ",
        "two" => "\"\"two quotes\"\"",
        "two_space" => " \"\"two quotes\"\" ",
        },
    ],
    [
        "string/raw-multiline",
        <<'TOML',
# Single ' should be allowed.
oneline = '''This string has a ' quote character.'''

# A newline immediately following the opening delimiter will be trimmed.
firstnl = '''
This string has a ' quote character.'''

# All other whitespace and newline characters remain intact.
multiline = '''
This string
has ' a quote character
and more than
one newline
in it.'''

# Tab character in literal string does not need to be escaped
multiline_with_tab = '''First line
	 Followed by a tab'''

this-str-has-apostrophes='''' there's one already
'' two more
'''''
TOML
        {
        "firstnl" => "This string has a ' quote character.",
        "multiline" => "This string\x{a}has ' a quote character\x{a}and more than\x{a}one newline\x{a}in it.",
        "multiline_with_tab" => "First line\x{a}\x{9} Followed by a tab",
        "oneline" => "This string has a ' quote character.",
        "this-str-has-apostrophes" => "' there's one already\x{a}'' two more\x{a}''",
        },
    ],
    [
        "string/multiline-empty",
        <<'TOML',
empty-1 = """"""

# A newline immediately following the opening delimiter will be trimmed.
empty-2 = """
"""

# \ at the end of line trims newlines as well; note that last \ is followed by
# two spaces, which are ignored.
empty-3 = """\
    """
empty-4 = """\
   \
   \  
   """

TOML
        {
        "empty-1" => "",
        "empty-2" => "",
        "empty-3" => "",
        "empty-4" => "",
        },
    ],
    [
        "string/hex-escape",
        <<'TOML',
# \x for the first 255 codepoints

whitespace      = "\x20 \x09 \x1b \x0d\x0a"
bs              = "\x7f"
nul             = "\x00"
hello           = "\x68\x65\x6c\x6c\x6f\x0a"
higher-than-127 = "S\xf8rmirb\xe6ren"

multiline = """
\x20 \x09 \x1b \x0d\x0a
\x7f
\x00
\x68\x65\x6c\x6c\x6f\x0a
\x53\xF8\x72\x6D\x69\x72\x62\xE6\x72\x65\x6E
"""

# Not inside literals.
literal = '\x20 \x09 \x0d\x0a'
multiline-literal = '''
\x20 \x09 \x0d\x0a
'''
TOML
        {
        "bs" => "\x{7f}",
        "hello" => "hello\x{a}",
        "higher-than-127" => "S\x{f8}rmirb\x{e6}ren",
        "literal" => "\\x20 \\x09 \\x0d\\x0a",
        "multiline" => "  \x{9} \x{1b} \x{d}\x{a}\x{a}\x{7f}\x{a}\x{0}\x{a}hello\x{a}\x{a}S\x{f8}rmirb\x{e6}ren\x{a}",
        "multiline-literal" => "\\x20 \\x09 \\x0d\\x0a\x{a}",
        "nul" => "\x{0}",
        "whitespace" => "  \x{9} \x{1b} \x{d}\x{a}",
        },
    ],
    [
        "string/escape-esc",
        <<'TOML',
esc = "\e There is no escape! \e"
TOML
        {
        "esc" => "\x{1b} There is no escape! \x{1b}",
        },
    ],
    [
        "string/basic-escape-02",
        <<'TOML',
# Escape \ and then "
test = "\\\"one"
TOML
        {
        "test" => "\\\"one",
        },
    ],
    [
        "string/basic-escape-03",
        <<'TOML',
# Escape \ four times and then "
test = "\\\\\\\\\"one"
TOML
        {
        "test" => "\\\\\\\\\"one",
        },
    ],
    [
        'escaped backslash before an escaped quote (#17)',
        <<'TOML',
foo="bar=\\\"baz\\\""
TOML
        { foo => 'bar=\\"baz\\"' },
    ],
    [
        'key/escapes',
        <<'TOML',
"\n" = "newline"
"\b" = "bell"
"\u00c0" = "latin capital letter A with grave"
"\"" = "just a quote"

["backsp\b\b"]

["\"quoted\""]
quote = true

["a.b"."\u00c0"]
TOML
        {
            "\n"       => 'newline',
            "\b"       => 'bell',
            "\x{c0}"   => 'latin capital letter A with grave',
            '"'        => 'just a quote',
            "backsp\b\b" => {},
            '"quoted"' => { quote => 1 },
            'a.b'      => { "\x{c0}" => {} },
        },
    ],
);

for my $case (@cases) {
    my ($name, $toml, $expected) = @$case;
    my $data = eval { TOML::Parser->new(inflate_boolean => sub { $_[0] eq 'true' ? 1 : 0 })->parse($toml) };
    is_deeply $data, $expected, $name or diag $@;
}

done_testing;
