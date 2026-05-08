#!/usr/bin/env perl
#
# Example cli.
#
# Copyright 2025 Robert Thompson <thomp@64bitrot.net>
# AGPL-3.0-or-later
use strict;
use warnings;
use English;
use File::Basename qw(basename);
use File::Spec::Functions qw(catfile);
use Getopt::Long qw(:config bundling);

our $VERSION = "1.20260313.0";
my $config_file = catfile( ($ENV{"HOME"}, ".config"), "cli.conf");
my $opt_foo = 0;
my $verbose = 0;


sub usage() {
  my $prog = basename($0);
  print <<EOL
  $prog

  --foo               Use option foo.
  --config            $prog config file.
                      Default: '$config_file'.

  --verbose|-v        Add verbosity to output.
  --version           Show version number $VERSION.
  --help|-h           Get help.
EOL
  ;
}


sub main() {
  # Args
  GetOptions (
    'foo|f' => \$opt_foo,
    'config=s' => \$config_file,
    'verbose|v+' => \$verbose,
    'version' => sub { Getopt::Long::VersionMessage() },
    'help|h|?' => sub { usage(); exit 0 },
  );
  debug(2, "Verbose level: $verbose");
  debug(4, "English OSNAME $OSNAME");

  if ($opt_foo) {
    print("Option foo\n");
  }

  print("End of line.\n");
}


sub get_config {
  my @config = ();
  debug("Parse config file '$config_file'");
  open(my $fh, "<", $config_file) or
    die "Cannot open config: '$config_file': $OS_ERROR\n";
  while (my $line = <$fh>) {
    chomp($line);
    # Skip comments.
    next if $line =~ /^\s*#/;
    push(@config, $line);
  }
  return @config;
}


sub debug {
  my ($level, $msg) = @_;
  if (not $msg) {
    $msg = $level;
    $level = 1;
  }
  if ($verbose >= $level) {
    print "Debug$level: $msg\n"
  }
}


main();
__END__
