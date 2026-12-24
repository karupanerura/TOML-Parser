use strict;
use warnings;
use utf8;

use Test::More;

use TOML::Parser;

# Dotted keys (#24), using documents of the toml-test suite
# (https://github.com/toml-lang/toml-test, MIT License).

my @cases = (
    [
        "key/dotted-01",
        <<'TOML',
name.first = "Arthur"
"name".'last' = "Dent"

many.dots.dot.dot.dot = 42
TOML
        {
            "many" => {
                "dots" => {
                    "dot" => {
                        "dot" => {
                            "dot" => 42,
                        },
                    },
                },
            },
            "name" => {
                "first" => "Arthur",
                "last" => "Dent",
            },
        },
    ],
    [
        "key/dotted-02",
        <<'TOML',
# Note: this file contains literal tab characters.

# Space are ignored, and key parts can be quoted.
count.a       = 1
count . b     = 2
"count"."c"   = 3
"count" . "d" = 4
'count'.'e'   = 5
'count' . 'f' = 6
"count".'g'   = 7
"count" . 'h' = 8
count.'i'     = 9
count 	.	 'j'	   = 10
"count".k     = 11
"count" . l   = 12
TOML
        {
            "count" => {
                "a" => 1,
                "b" => 2,
                "c" => 3,
                "d" => 4,
                "e" => 5,
                "f" => 6,
                "g" => 7,
                "h" => 8,
                "i" => 9,
                "j" => 10,
                "k" => 11,
                "l" => 12,
            },
        },
    ],
    [
        "key/dotted-03",
        <<'TOML',
top.key = 1

[tbl]
a.b.c = 42.666

[a.few.dots]
polka.dot = "again?"
polka.dance-with = "Dot"

TOML
        {
            "a" => {
                "few" => {
                    "dots" => {
                        "polka" => {
                            "dance-with" => "Dot",
                            "dot" => "again?",
                        },
                    },
                },
            },
            "tbl" => {
                "a" => {
                    "b" => {
                        "c" => 42.666,
                    },
                },
            },
            "top" => {
                "key" => 1,
            },
        },
    ],
    [
        "key/dotted-04",
        <<'TOML',
top.key = 1

[[arr]]
a.b.c=1
a.b.d=2

[[arr]]
a.b.c=3
a.b.d=4

TOML
        {
            "arr" => [
                {
                    "a" => {
                        "b" => {
                            "c" => 1,
                            "d" => 2,
                        },
                    },
                },
                {
                    "a" => {
                        "b" => {
                            "c" => 3,
                            "d" => 4,
                        },
                    },
                },
            ],
            "top" => {
                "key" => 1,
            },
        },
    ],
    [
        "inline-table/key-dotted-01",
        <<'TOML',
a = {   a.b  =  1   }
b = {   "a"."b"  =  1   }
c = {   a   .   b  =  1   }
d = {   'a'   .   "b"  =  1   }
e = {a.b=1}
TOML
        {
            "a" => {
                "a" => {
                    "b" => 1,
                },
            },
            "b" => {
                "a" => {
                    "b" => 1,
                },
            },
            "c" => {
                "a" => {
                    "b" => 1,
                },
            },
            "d" => {
                "a" => {
                    "b" => 1,
                },
            },
            "e" => {
                "a" => {
                    "b" => 1,
                },
            },
        },
    ],
    [
        "inline-table/key-dotted-02",
        <<'TOML',
many.dots.here.dot.dot.dot = {a.b.c = 1, a.b.d = 2}
TOML
        {
            "many" => {
                "dots" => {
                    "here" => {
                        "dot" => {
                            "dot" => {
                                "dot" => {
                                    "a" => {
                                        "b" => {
                                            "c" => 1,
                                            "d" => 2,
                                        },
                                    },
                                },
                            },
                        },
                    },
                },
            },
        },
    ],
    [
        "inline-table/key-dotted-03",
        <<'TOML',
[tbl]
a.b.c = {d.e=1}

[tbl.x]
a.b.c = {d.e=1}
TOML
        {
            "tbl" => {
                "a" => {
                    "b" => {
                        "c" => {
                            "d" => {
                                "e" => 1,
                            },
                        },
                    },
                },
                "x" => {
                    "a" => {
                        "b" => {
                            "c" => {
                                "d" => {
                                    "e" => 1,
                                },
                            },
                        },
                    },
                },
            },
        },
    ],
    [
        "inline-table/key-dotted-04",
        <<'TOML',
[[arr]]
t = {a.b=1}
T = {a.b=1}

[[arr]]
t = {a.b=2}
T = {a.b=2}
TOML
        {
            "arr" => [
                {
                    "T" => {
                        "a" => {
                            "b" => 1,
                        },
                    },
                    "t" => {
                        "a" => {
                            "b" => 1,
                        },
                    },
                },
                {
                    "T" => {
                        "a" => {
                            "b" => 2,
                        },
                    },
                    "t" => {
                        "a" => {
                            "b" => 2,
                        },
                    },
                },
            ],
        },
    ],
    [
        "inline-table/key-dotted-05",
        <<'TOML',
arr-1 = [{a.b = 1}]
arr-2 = ["str", {a.b = 1}]

arr-3 = [{a.b = 1}, {a.b = 2}]
arr-4 = ["str", {a.b = 1}, {a.b = 2}]
TOML
        {
            "arr-1" => [
                {
                    "a" => {
                        "b" => 1,
                    },
                },
            ],
            "arr-2" => [
                "str",
                {
                    "a" => {
                        "b" => 1,
                    },
                },
            ],
            "arr-3" => [
                {
                    "a" => {
                        "b" => 1,
                    },
                },
                {
                    "a" => {
                        "b" => 2,
                    },
                },
            ],
            "arr-4" => [
                "str",
                {
                    "a" => {
                        "b" => 1,
                    },
                },
                {
                    "a" => {
                        "b" => 2,
                    },
                },
            ],
        },
    ],
    [
        "inline-table/key-dotted-06",
        <<'TOML',
top.dot.dot = [
	{dot.dot.dot = 1},
	{dot.dot.dot = 2},
]
TOML
        {
            "top" => {
                "dot" => {
                    "dot" => [
                        {
                            "dot" => {
                                "dot" => {
                                    "dot" => 1,
                                },
                            },
                        },
                        {
                            "dot" => {
                                "dot" => {
                                    "dot" => 2,
                                },
                            },
                        },
                    ],
                },
            },
        },
    ],
    [
        "inline-table/key-dotted-07",
        <<'TOML',
arr = [
	{a.b = [{c.d = 1}]}
]
TOML
        {
            "arr" => [
                {
                    "a" => {
                        "b" => [
                            {
                                "c" => {
                                    "d" => 1,
                                },
                            },
                        ],
                    },
                },
            ],
        },
    ],
    [
        "table/array-within-dotted",
        <<'TOML',
[fruit]
apple.color = "red"

[[fruit.apple.seeds]]
size = 2
TOML
        {
            "fruit" => {
                "apple" => {
                    "color" => "red",
                    "seeds" => [
                        {
                            "size" => 2,
                        },
                    ],
                },
            },
        },
    ],
    [
        "spec-1.1.0/common-6",
        <<'TOML',
name = "Orange"
physical.color = "orange"
physical.shape = "round"
site."google.com" = true
TOML
        {
            "name" => "Orange",
            "physical" => {
                "color" => "orange",
                "shape" => "round",
            },
            "site" => {
                "google.com" => 1,
            },
        },
    ],
    [
        "spec-1.1.0/common-7",
        <<'TOML',
fruit.name = "banana"       # this is best practice
fruit. color = "yellow"     # same as fruit.color
fruit . flavor = "banana"   # same as fruit.flavor
TOML
        {
            "fruit" => {
                "color" => "yellow",
                "flavor" => "banana",
                "name" => "banana",
            },
        },
    ],
    [
        "spec-1.1.0/common-8",
        <<'TOML',
# This makes the key "fruit" into a table.
fruit.apple.smooth = true

# So then you can add to the table "fruit" like so:
fruit.orange = 2
TOML
        {
            "fruit" => {
                "apple" => {
                    "smooth" => 1,
                },
                "orange" => 2,
            },
        },
    ],
    [
        "spec-1.1.0/common-9",
        <<'TOML',
# VALID BUT DISCOURAGED

apple.type = "fruit"
orange.type = "fruit"

apple.skin = "thin"
orange.skin = "thick"

apple.color = "red"
orange.color = "orange"
TOML
        {
            "apple" => {
                "color" => "red",
                "skin" => "thin",
                "type" => "fruit",
            },
            "orange" => {
                "color" => "orange",
                "skin" => "thick",
                "type" => "fruit",
            },
        },
    ],
    [
        "spec-1.1.0/common-10",
        <<'TOML',
# RECOMMENDED

apple.type = "fruit"
apple.skin = "thin"
apple.color = "red"

orange.type = "fruit"
orange.skin = "thick"
orange.color = "orange"
TOML
        {
            "apple" => {
                "color" => "red",
                "skin" => "thin",
                "type" => "fruit",
            },
            "orange" => {
                "color" => "orange",
                "skin" => "thick",
                "type" => "fruit",
            },
        },
    ],
    [
        "spec-1.1.0/common-39",
        <<'TOML',
[dog."tater.man"]
type.name = "pug"
TOML
        {
            "dog" => {
                "tater.man" => {
                    "type" => {
                        "name" => "pug",
                    },
                },
            },
        },
    ],
    [
        "spec-1.1.0/common-45",
        <<'TOML',
fruit.apple.color = "red"
# Defines a table named fruit
# Defines a table named fruit.apple

fruit.apple.taste.sweet = true
# Defines a table named fruit.apple.taste
# fruit and fruit.apple were already created
TOML
        {
            "fruit" => {
                "apple" => {
                    "color" => "red",
                    "taste" => {
                        "sweet" => 1,
                    },
                },
            },
        },
    ],
    [
        "spec-1.1.0/common-46",
        <<'TOML',
[fruit]
apple.color = "red"
apple.taste.sweet = true

# [fruit.apple]  # INVALID
# [fruit.apple.taste]  # INVALID

[fruit.apple.texture]  # you can add sub-tables
smooth = true
TOML
        {
            "fruit" => {
                "apple" => {
                    "color" => "red",
                    "taste" => {
                        "sweet" => 1,
                    },
                    "texture" => {
                        "smooth" => 1,
                    },
                },
            },
        },
    ],
    [
        "spec-1.1.0/common-47",
        <<'TOML',
name = { first = "Tom", last = "Preston-Werner" }
point = {x=1, y=2}
animal = { type.name = "pug" }
contact = {
    personal = {
        name = "Donald Duck",
        email = "donald@duckburg.com",
    },
    work = {
        name = "Coin cleaner",
        email = "donald@ScroogeCorp.com",
    },
}
TOML
        {
            "animal" => {
                "type" => {
                    "name" => "pug",
                },
            },
            "contact" => {
                "personal" => {
                    "email" => "donald\@duckburg.com",
                    "name" => "Donald Duck",
                },
                "work" => {
                    "email" => "donald\@ScroogeCorp.com",
                    "name" => "Coin cleaner",
                },
            },
            "name" => {
                "first" => "Tom",
                "last" => "Preston-Werner",
            },
            "point" => {
                "x" => 1,
                "y" => 2,
            },
        },
    ],
    [
        "spec-1.1.0/common-48",
        <<'TOML',
[name]
first = "Tom"
last = "Preston-Werner"

[point]
x = 1
y = 2

[animal]
type.name = "pug"

[contact.personal]
name = "Donald Duck"
email = "donald@duckburg.com"

[contact.work]
name = "Coin cleaner"
email = "donald@ScroogeCorp.com"
TOML
        {
            "animal" => {
                "type" => {
                    "name" => "pug",
                },
            },
            "contact" => {
                "personal" => {
                    "email" => "donald\@duckburg.com",
                    "name" => "Donald Duck",
                },
                "work" => {
                    "email" => "donald\@ScroogeCorp.com",
                    "name" => "Coin cleaner",
                },
            },
            "name" => {
                "first" => "Tom",
                "last" => "Preston-Werner",
            },
            "point" => {
                "x" => 1,
                "y" => 2,
            },
        },
    ],
    [
        "spec-1.1.0/common-50",
        <<'TOML',
[product]
type.name = "Nail"
# type = { edible = false }  # INVALID
TOML
        {
            "product" => {
                "type" => {
                    "name" => "Nail",
                },
            },
        },
    ],
);

my $parser = TOML::Parser->new(inflate_boolean => sub { $_[0] eq 'true' ? 1 : 0 });
for my $case (@cases) {
    my ($name, $toml, $expected) = @$case;
    my $data = eval { $parser->parse($toml) };
    is_deeply $data, $expected, $name or diag $@;
}

subtest 'strict_mode' => sub {
    my $data = eval { TOML::Parser->new(strict_mode => 1)->parse(<<'TOML') };
physical.color = "orange"
site."google.com" = true
fruit . flavor = "banana"
inline = { a.b = 1 }
TOML
    is_deeply $data, {
        physical => { color => 'orange' },
        site     => { 'google.com' => Types::Serialiser::true },
        fruit    => { flavor => 'banana' },
        inline   => { a => { b => 1 } },
    } or diag $@;
};

subtest 'deprecated workaround: keep a bare key with dots as one key' => sub {
    my $split_key = \&TOML::Parser::Tokenizer::_split_key;
    no warnings 'redefine';
    local *TOML::Parser::Tokenizer::_split_key = sub {
        my ($class, $key) = @_;
        return $key =~ /\A[^"']+\z/ ? ($key) : $split_key->(@_);
    };
    my $data = eval { TOML::Parser->new->parse(<<'TOML') };
Foo.Bar = 1
"a.b".c = 2
TOML
    is_deeply $data, { 'Foo.Bar' => 1, 'a.b' => { c => 2 } } or diag $@;
};

done_testing;
