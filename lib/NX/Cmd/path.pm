package NX::Cmd::path;

use strict;
use warnings;
use v5.10;
use NX::Cmd;

sub main
{
  say join "\n", NX::Cmd->path;
}

1;
