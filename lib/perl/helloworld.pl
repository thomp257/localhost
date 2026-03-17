#!/usr/bin/env perl
#
# Run code that uses a custom module.
#
# Options:
#   $ perl -I. helloworld.pl
#
#   $ export PERL5LIB=/path/to/your/modules:$PERL5LIB
#   $ perl helloworld.pl
#
# Copyright 2025 Robert Thompson <thomp@64bitrot.net>
# AGPL-3.0-or-later
use strict;
use warnings;

# Add relative dir to @INC.
use lib ".";

# Add qualified dir to @INC.
use FindBin;
use File::Spec;
use lib File::Spec->catdir($FindBin::Bin, '.');

use HelloWorld;

hello_world()
