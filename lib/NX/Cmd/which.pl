use strict;
use warnings;
use 5.010;
use autodie;
use NX::Cmd;

my $cmd = shift;
unless(defined $cmd)
{
  say STDERR "usage: nx which cmd\n";
  say STDERR "PATH:";
  say join("\n", NX::Cmd::path());
  exit 1;
}

my($handler_name, $handler, $prog, @arg) = NX::Cmd::find($cmd, @ARGV);

unless(defined $handler_name)
{
  say STDERR "$cmd not found";
  exit 1;
}

say "handler: $handler_name";
say "program: $prog";
