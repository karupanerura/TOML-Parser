package TOML::Parser::Util;
use 5.008005;
use strict;
use warnings;

use Exporter 5.57 'import';
our @EXPORT_OK = qw/unescape_str/;

my %ESCAPE = (
    b    => "\x08", # backspace       (U+0008)
    t    => "\x09", # tab             (U+0009)
    n    => "\x0A", # linefeed        (U+000A)
    f    => "\x0C", # form feed       (U+000C)
    r    => "\x0D", # carriage return (U+000D)
    e    => "\x1B", # escape          (U+001B)
    '"'  => "\x22", # quote           (U+0022)
    '/'  => "\x2F", # slash           (U+002F)
    '\\' => "\x5C", # backslash       (U+005C)
);

# Decode all escapes in one pass, so that the result of one escape is never
# decoded again (e.g. "\\u0075" is a backslash followed by "u0075").
sub unescape_str {
    my $str = shift;

    $str =~ s{
        \\ (?:
            ([btnfre"/\\])                # simple escapes
          | x ([0-9A-Fa-f]{2})            # \xHH
          | u ([0-9A-Fa-f]{4})            # \uXXXX
          | U ([0-9A-Fa-f]{8})            # \UXXXXXXXX
          | [ \t]* \r?\n [ \t\r\n]*       # line ending backslash (multi-line strings)
        )
    }{
          defined $1 ? $ESCAPE{$1}
        : defined $2 ? chr hex $2
        : defined $3 ? chr hex $3
        : defined $4 ? chr hex $4
        : ''
    }xmge;

    return $str;
}

1;
__END__
