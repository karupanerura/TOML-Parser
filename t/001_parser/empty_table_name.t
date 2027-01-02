use strict;
use warnings;
use utf8;

use Test::More;

use TOML::Parser;

# Empty and false-looking table names (#25). The documents of empty-name and
# array-empty-name are from the toml-test suite
# (https://github.com/toml-lang/toml-test, MIT License).

sub parse_ok {
    my ($parser, $src) = @_;
    my @warnings;
    local $SIG{__WARN__} = sub { push @warnings => @_ };
    my $data = eval { $parser->parse($src) };
    ok $data, 'parses' or diag $@;
    is_deeply \@warnings, [], 'without warnings';
    return $data || {};
}

subtest 'table/empty-name' => sub {
    my $data = parse_ok(TOML::Parser->new, <<'TOML');
['']
x = 1

["".a]
x = 2

[a.'']
x = 3
TOML
    is_deeply $data, {
        ''  => { x => 1, a => { x => 2 } },
        'a' => { '' => { x => 3 } },
    };
};

subtest 'table/array-empty-name' => sub {
    my $data = parse_ok(TOML::Parser->new, <<'TOML');
# Silly thing to do, but valid.

[['']]
a = 1
[['']]
a = 2
TOML
    is_deeply $data, { '' => [{ a => 1 }, { a => 2 }] };
};

for my $strict_mode (0, 1) {
    subtest "the table names \"\" and \"0\": strict_mode: $strict_mode" => sub {
        my $data = parse_ok(TOML::Parser->new(strict_mode => $strict_mode), <<'TOML');
[""]
x = 1
["0"]
x = 2
[0]
y = 3
[[""."0"]]
z = 4
TOML
        is_deeply $data, {
            ''  => { x => 1, '0' => [{ z => 4 }] },
            '0' => { x => 2, y => 3 },
        };
    };
}

done_testing;
