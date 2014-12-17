package NX::Cmd::path;

use strict;
use warnings;
use 5.010;
use NX::Cmd;

sub main
{
  say join "\n", NX::Cmd->path;
}

1;
