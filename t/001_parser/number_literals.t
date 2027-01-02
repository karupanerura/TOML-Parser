use strict;
use warnings;
use utf8;

use Test::More;

use TOML::Parser;

# TOML 0.5.0 added hexadecimal, octal and binary integers and the special
# float values inf and nan (#21).

my $inf = 9**9**9;

sub parse_ok {
    my ($parser, $src) = @_;
    my $data = eval { $parser->parse($src) };
    ok $data, 'parses' or diag $@;
    return $data || {};
}

for my $strict_mode (0, 1) {
    my $parser = TOML::Parser->new(strict_mode => $strict_mode);

    subtest "integer literals: strict_mode: $strict_mode" => sub {
        my $data = parse_ok($parser, <<'TOML');
bin1 = 0b11010110
bin2 = 0b1_0_1
oct1 = 0o01234567
oct2 = 0o755
oct3 = 0o7_6_5
hex1 = 0xDEADBEEF
hex2 = 0xdeadbeef
hex3 = 0xdead_beef
hex4 = 0x00987
h0 = 0x00
o0 = 0o00
b0 = 0b00
d0 = -0
TOML
        is_deeply $data => {
            bin1 => 214,
            bin2 => 5,
            oct1 => 342391,
            oct2 => 493,
            oct3 => 501,
            hex1 => 3735928559,
            hex2 => 3735928559,
            hex3 => 3735928559,
            hex4 => 2439,
            h0   => 0,
            o0   => 0,
            b0   => 0,
            d0   => 0,
        };
    };

    subtest "inf and nan: strict_mode: $strict_mode" => sub {
        my $data = parse_ok($parser, <<'TOML');
sf1 = inf  # positive infinity
sf2 = +inf # positive infinity
sf3 = -inf # negative infinity
sf4 = nan
sf5 = +nan
sf6 = -nan
TOML
        cmp_ok $data->{sf1}, '==', $inf,  'inf';
        cmp_ok $data->{sf2}, '==', $inf,  '+inf';
        cmp_ok $data->{sf3}, '==', -$inf, '-inf';
        for my $key (qw/sf4 sf5 sf6/) {
            ok defined $data->{$key} && $data->{$key} != $data->{$key}, "$key is NaN";
        }
    };

    subtest "value directly followed by a comment: strict_mode: $strict_mode" => sub {
        my $data = parse_ok($parser, <<'TOML');
inf=inf#infinity
nan=nan#not a number
true=true#true
false=false#false
TOML
        cmp_ok $data->{inf}, '==', $inf, 'inf';
        ok defined $data->{nan} && $data->{nan} != $data->{nan}, 'nan';
        ok $data->{true}, 'true';
        ok defined $data->{false} && !$data->{false}, 'false';
    };
}

done_testing;
