#
# Example of a Perl module.
#
# Author: First LastName
# Date  : 1970-01-01
package HelloWorld;

use strict;
use base "Exporter";
our @EXPORT = qw/hello_world/;

sub hello_world {
  print "Hello, World!\n";
}

1;
