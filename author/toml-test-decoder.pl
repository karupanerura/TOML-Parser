#!/usr/bin/env perl
# Decoder for toml-test (https://github.com/toml-lang/toml-test).
# Reads TOML on stdin and prints the JSON that toml-test expects, where every
# value is tagged with its TOML type. Exits with 1 when TOML::Parser dies.
use strict;
use warnings;
use utf8;

use Encode ();
use JSON::PP ();
use TOML::Parser;

{
    package TOML::Parser::TomlTest;
    use parent -norequire, 'TOML::Parser';
    use TOML::Parser::Tokenizer qw/:constant/;

    our $IN_MULTI_LINE_STRING = 0;

    sub _parse_value_token {
        my ($self, $token) = @_;
        my ($type, $raw) = @$token;

        if ($type eq TOKEN_MULTI_LINE_STRING_BEGIN) {
            local $IN_MULTI_LINE_STRING = 1;
            return _tagged(string => $self->SUPER::_parse_value_token($token));
        }

        my $value = $self->SUPER::_parse_value_token($token);
        return $value if $IN_MULTI_LINE_STRING;
        return _tagged(integer => $value)               if $type eq TOKEN_INTEGER;
        return _tagged(float   => _float($raw))         if $type eq TOKEN_FLOAT;
        return _tagged(bool    => $raw)                 if $type eq TOKEN_BOOLEAN;
        return _tagged(_datetime_type($raw) => _datetime($raw)) if $type eq TOKEN_DATETIME;
        return _tagged(string  => $value)               if $type eq TOKEN_STRING;
        return $value;
    }

    sub _tagged {
        my ($type, $value) = @_;
        return bless { type => $type, value => "$value" }, 'TOML::Parser::TomlTest::Value';
    }

    sub _float {
        (my $value = shift) =~ tr/_//d;
        return $value;
    }

    # toml-test wants RFC 3339 values, so add the seconds that TOML 1.1
    # allows to omit.
    sub _datetime {
        (my $value = shift) =~ s/(\A|[Tt ])([0-9]{2}:[0-9]{2})(?!:)/$1$2:00/;
        return $value;
    }

    sub _datetime_type {
        my $value = shift;
        my $date   = $value =~ /^[0-9]{4}-[0-9]{2}-[0-9]{2}/;
        my $time   = $value =~ /[0-9]{2}:[0-9]{2}/;
        my $offset = $value =~ /(?:[zZ]|[-+][0-9]{2}:[0-9]{2})\z/;
        return $date && $time && $offset ? 'datetime'
             : $date && $time            ? 'datetime-local'
             : $date                     ? 'date-local'
             :                             'time-local';
    }
}

sub to_json_data {
    my $data = shift;
    my $ref  = ref $data;
    return { %$data }                            if $ref eq 'TOML::Parser::TomlTest::Value';
    return [ map { to_json_data($_) } @$data ]   if $ref eq 'ARRAY';
    return { map { $_ => to_json_data($data->{$_}) } keys %$data } if $ref eq 'HASH';
    die 'Unexpected value: ' . (defined $data ? $data : 'undef') . "\n";
}

my $src  = Encode::decode('utf8', do { local $/; <STDIN> });
my $json = eval { to_json_data(TOML::Parser::TomlTest->new->parse($src)) };
if (my $e = $@) {
    print STDERR $e;
    exit 1;
}
print JSON::PP->new->utf8->canonical->encode($json);
