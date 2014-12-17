package NX::Cmd::echo;

use strict;
use warnings;
use 5.010;

sub main
{
  my $cmd = shift;
  say "@_";
}

1;
