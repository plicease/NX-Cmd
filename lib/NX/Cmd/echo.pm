package NX::Cmd::echo;

use strict;
use warnings;
use v5.10;

sub main
{
  my $cmd = shift;
  say "@_";
}

1;
