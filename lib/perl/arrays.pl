#!/usr/bin/env perl
#
# Perl arrays.
#
# Perl arrays, think Python lists.
#
# Copyright 2025 Robert Thompson <thomp@64bitrot.net>
# AGPL-3.0-or-later
use strict;
use warnings;

#
# Init arrays and access items
# ----------------------------------------
#
my @empty_array;
my @init_array = ();
my @array = (1, 2, 3, "four", "five", 6.0, 7.0, 8);

# Use qw//
my @weekdays = qw(Mon Tue Wed Thu Fri Sat Sun);
print("The first weekday is $weekdays[0]. " .
      "And the second is $weekdays[1].\n");

# Use repeat to populate an array.
my @ten_zeroes = (0) x 10;

# Array reference.
# A scalar variable that stores the memory address of an array.
# This allows you to create complex data structures (like
# arrays of arrays) and pass arrays to subroutines efficiently.
my $array_ref = \@array;
# Print @array.
print("Array ref: @$array_ref \n");


#
# Array length
# ----------------------------------------
#
print("\n");

# Array length. Cast it as a scalar.
my $array_len = @array;
print("Array \@array is length: $array_len\n");

# Last item of an array.
my $last_item = $array[@array - 1];

# Random element.
my $rand_item = $array[rand(@array)];
print("Random item from \@array: $rand_item\n");

# Check a null array. Its length is zero.
if (@empty_array) {
  print("Empty array is not empty! Its length is not zero.\n");
} else {
  print("Emmpty array is indeed empty.\n");
}

#
# Looping over an array
# ----------------------------------------
#
print("\n");
print("Loop over array.\n");
# Foreach loop.
foreach my $item (@array) {
  print("$item ");
}
print("\n");

# Loop join.
print(join(" ", @array));
print("\n");


#
# Array slices
# ----------------------------------------
#
print("\n");

# Slice an array.
foreach my $A (@array[2..5]) {
  print("Array mid slice: $A\n");
}

# Assign to slice.
@array[4..6] = (10, 20, 30);

# 
print("\n");
foreach my $A (@array[3..$#array]) {
  print("Array mid to end slice: $A\n");
}
print("\n");


#
# Adding to an array
# ----------------------------------------
#
print("\n");
print("Add to a new array.\n");
my @new_array = ();
foreach my $item (qw(One Two Three)) {
  push(@new_array, $item);
}
print("Array is @new_array\n");

# Replace an element.
$new_array[1] = "New";
print("Array is @new_array\n");


#
# Matrix... matrixes?.. matrixi?
# ----------------------------------------
#
print("\n");
my @neo = ([1,2,3,4], [5,6,7,8], [9,10,11,12]);
print("Matrix 1: $neo[0][1]\n");
print("Matrix 2: " . $neo[1]->[1] . "\n");

my @row0 = (0, 0, 0, 0);
my @row1 = (1, 1, 1, 1);
my @row2 = (2, 2, 2, 2);
my @agent_smith = (\@row0, \@row1, \@row2);
print("Matrix 3: " . $agent_smith[1]->[1] . "\n");
