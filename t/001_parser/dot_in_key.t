use strict;
use warnings;
use utf8;

use Test::More tests => 2;

use TOML::Parser;

# A bare key with a dot is a dotted key (#24): Foo.Bar is the key Bar in the
# table Foo. Earlier versions read it as the single key "Foo.Bar".

my $toml = do { local $/; <DATA> };

my $expected = {
    FooBar => 'FooBar',
    Foo    => { Bar => 'Foo.Bar' },
};

for my $strict_mode (0, 1) {
    my $data = eval { TOML::Parser->new(strict_mode => $strict_mode)->parse($toml) };
    is_deeply $data => $expected, "t/toml/dot_in_key.toml: strict_mode: $strict_mode" or diag $@;
}

__DATA__
FooBar="FooBar"
Foo.Bar="Foo.Bar"
