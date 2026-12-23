use strict;
use warnings;
use utf8;

use Test::More;

use TOML::Parser;

# Local date-time, local date, local time, a space between date and time,
# and times without seconds (#23).

my $toml = <<'TOML';
odt1 = 1979-05-27T07:32:00Z
odt2 = 1979-05-27 07:32:00-07:00
odt3 = 1987-07-05t17:45:00z
odt4 = 1979-05-27 07:32Z
ldt1 = 1979-05-27T07:32:00
ldt2 = 1979-05-27 00:32:00.999
ldt3 = 1979-05-27T07:32
ld1  = 1979-05-27
lt1  = 07:32:00
lt2  = 00:32:00.5
lt3  = 07:32
arr  = [1979-05-27, 07:32:00] # comment
TOML

sub parse_ok {
    my ($parser, $src) = @_;
    my $data = eval { $parser->parse($src) };
    ok $data, 'parses' or diag $@;
    return $data || {};
}

subtest 'default: the string as written' => sub {
    my $data = parse_ok(TOML::Parser->new, $toml);
    is_deeply $data, {
        odt1 => '1979-05-27T07:32:00Z',
        odt2 => '1979-05-27 07:32:00-07:00',
        odt3 => '1987-07-05t17:45:00z',
        odt4 => '1979-05-27 07:32Z',
        ldt1 => '1979-05-27T07:32:00',
        ldt2 => '1979-05-27 00:32:00.999',
        ldt3 => '1979-05-27T07:32',
        ld1  => '1979-05-27',
        lt1  => '07:32:00',
        lt2  => '00:32:00.5',
        lt3  => '07:32',
        arr  => ['1979-05-27', '07:32:00'],
    };
};

subtest 'each type has its own inflater' => sub {
    my $parser = TOML::Parser->new(
        inflate_datetime       => sub { "datetime($_[0])" },
        inflate_local_datetime => sub { "local_datetime($_[0])" },
        inflate_local_date     => sub { "local_date($_[0])" },
        inflate_local_time     => sub { "local_time($_[0])" },
    );
    my $data = parse_ok($parser, $toml);
    is $data->{odt1}, 'datetime(1979-05-27T07:32:00Z)';
    is $data->{odt2}, 'datetime(1979-05-27 07:32:00-07:00)';
    is $data->{odt3}, 'datetime(1987-07-05t17:45:00z)';
    is $data->{odt4}, 'datetime(1979-05-27 07:32Z)';
    is $data->{ldt1}, 'local_datetime(1979-05-27T07:32:00)';
    is $data->{ldt2}, 'local_datetime(1979-05-27 00:32:00.999)';
    is $data->{ldt3}, 'local_datetime(1979-05-27T07:32)';
    is $data->{ld1},  'local_date(1979-05-27)';
    is $data->{lt1},  'local_time(07:32:00)';
    is $data->{lt2},  'local_time(00:32:00.5)';
    is $data->{lt3},  'local_time(07:32)';
    is_deeply $data->{arr}, ['local_date(1979-05-27)', 'local_time(07:32:00)'];
};

subtest 'strict_mode' => sub {
    my $data = parse_ok(TOML::Parser->new(strict_mode => 1), "ld1 = 1979-05-27\nlt1 = 07:32:00\n");
    is_deeply $data, { ld1 => '1979-05-27', lt1 => '07:32:00' };
};

done_testing;
