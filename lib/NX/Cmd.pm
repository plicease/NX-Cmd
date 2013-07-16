package NX::Cmd;

use strict;
use warnings;
use 5.010;
use File::HomeDir;
use Path::Class qw( file dir );

# ABSTRACT: NX command engine
# VERSION

my $sep = ':'; $sep = ';' if $^O eq 'MSWin32'; 

sub path 
{
  state $path;
  
  unless(defined $path)
  {
    $path = [];
    
    foreach my $try (
      map { $_->absolute } 
      dir(File::HomeDir->my_home, qw( .nx script )), 
      dir(File::HomeDir->my_home, qw( web script )), 
      dir('', qw( web script)),
      map { dir($_, qw( NX Cmd )) } @INC,
    )
    {
      push @$path, $try if -d $try;
    }
  }
  
  return @$path; 
}

sub cmd_list
{
  use autodie;
  map {
    my $dir = $_;
    opendir(my $dh, $dir);
    my @all = grep !/^\./, readdir $dh;
    closedir $dh;
    my @dirs = grep { -d "$dir/$_" } @all;
    my @files = map { s/\.(pl|sh|php|pm)$//; $_ } grep /\.(pl|sh|php|pm)$/, @all;
    (@dirs, @files);
  } path();
}

sub find 
{
  my $cmd = shift;
  
  die "you must provide a command\n" unless defined $cmd;
  
  foreach my $path (path()) 
  {
    if(-r "$path/$cmd.pl") 
    { return ("Perl", \&perl_handler, "$path/$cmd.pl", @_) }
    elsif(-r "$path/$cmd.sh") 
    { return ("sh", \&sh_handler, "$path/$cmd.sh", @_) }
    elsif(-r "$path/$cmd.php") 
    { return ("PHP", \&php_handler, "$path/$cmd.php", @_) }
    elsif(-r "$path/$cmd.pm")
    { return ("PerlModule", \&perl_module_handler, "$cmd.pm", @_) }
    elsif(-r "$path/$cmd.rb")
    { return ("Ruby", \&ruby_handler, "$path/$cmd.rb", @_) }
    elsif(-d "$path/$cmd") 
    {
      my $subcmd = shift; if(-r "$path/$cmd/$subcmd.pl") 
      { return ("Perl", \&perl_handler, "$path/$cmd/$subcmd.pl", @_) }
      elsif(-r "$path/$cmd/$subcmd.sh") 
      { return ("sh", \&sh_handler, "$path/$cmd/$subcmd.sh", @_) }
      elsif(-r "$path/$cmd/$subcmd.php") 
      { return ("PHP", \&php_handler, "$path/$cmd/$subcmd.php", @_) }
      elsif(-r "$path/$cmd/$subcmd.pm")
      { return ("PerlModule", \&perl_module_handler, "$cmd/$subcmd.pm", @_) }
      elsif(-r "$path/$cmd/$subcmd.rb")
      { return ("Ruby", \&ruby_handler, "$path/$cmd/$subcmd.rb", @_) }
      else 
      { return undef }
    }
  }
  
  return undef;
}

sub run {
  my ($handler_name, $handler, $prog, @arg) = find(@_); 
  unless(defined $handler_name) 
  {
    print STDERR "unknown command: $_[0]\n"; 
    return 0;
  }
  return $handler->($prog, @arg);
}

sub perl_handler 
{
  state $unique = 1;
  my $script = shift; 
  open(PL, $script) || do { print STDERR "unable to read $script"; return 0 }; 
  my $package = sprintf("package NX::Cmd::Unique%05d;\n", $unique++);
  my $pl = $package . do { local $/; <PL> }; 
  close PL; 
  local @ARGV = @_; 
  eval $pl; 
  if($@) 
  { print STDERR $@; return 0 }
  else
  { return 1 }
}

sub perl_module_handler
{
  my $mod = shift;
  $mod =~ s!/!::!g;
  $mod =~ s/\.pm$//;
  $mod = "NX::Cmd::$mod";
  eval "use $mod";
  die $@ if $@;
  return $mod->main(@_) // 0;
}

sub sh_handler {
  system("sh", @_);
}

sub ruby_handler {
  system("/web/bin/ruby", @_);
}

sub php_handler
{
  system("/usr/bin/php", @_);
}

1;
