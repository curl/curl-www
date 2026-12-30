#!/usr/bin/env perl
# ***************************************************************************
# *                                  _   _ ____  _
# *  Project                     ___| | | |  _ \| |
# *                             / __| | | | |_) | |
# *                            | (__| |_| |  _ <| |___
# *                             \___|\___/|_| \_\_____|
# *
# * Copyright (C) Daniel Stenberg, <daniel@haxx.se>, et al.
# *
# * This software is licensed as described in the file COPYING, which
# * you should have received as part of this distribution. The terms
# * are also available at https://curl.se/docs/copyright.html.
# *
# * You may opt to use, copy, modify, merge, publish, distribute and/or sell
# * copies of the Software, and permit persons to whom the Software is
# * furnished to do so, under the terms of the COPYING file.
# *
# * This software is distributed on an "AS IS" basis, WITHOUT WARRANTY OF ANY
# * KIND, either express or implied.
# *
# * SPDX-License-Identifier: curl
# *
# ***************************************************************************

use strict;
use warnings;

my $srcroot = "../../cvssource";
my $mandir  = "$srcroot/docs/libcurl";
my $optdir  = "$mandir/opts";
my $exdir   = "$srcroot/docs/examples";

my %desc_cache;

sub html_escape {
    my ($s) = @_;
    $s =~ s/&/&amp;/g;
    $s =~ s/</&lt;/g;
    $s =~ s/>/&gt;/g;
    $s =~ s/"/&quot;/g;
    $s =~ s/\*/&#x2a;/g;
    return $s;
}

sub example_desc {
    my ($file) = @_;
    return $desc_cache{$file} if exists $desc_cache{$file};

    my $get = 0;
    my @d;
    if(open(my $fh, "<:crlf", "$exdir/$file")) {
        while(<$fh>) {
            chomp;
            if(/^\/\* <DESC>/) {
                $get = 1;
            }
            elsif($get && /^ \* <\/DESC>/) {
                last;
            }
            elsif($get && /^ \* (.*)/) {
                push @d, $1;
            }
        }
        close($fh);
    }

    $desc_cache{$file} = join(" ", @d);
    return $desc_cache{$file};
}

sub parse_manpage_examples {
    my ($path) = @_;
    my $start = 0;
    my $in_example = 0;
    my @examples;

    open(my $fh, "<:crlf", $path) or die "cannot open $path: $!";
    while(<$fh>) {
        chomp;
        if(!$start) {
            if(/^---/) {
                $start = 1;
            }
            next;
        }
        if(/^---/) {
            last;
        }
        if(/^Example:/i) {
            $in_example = 1;
        }
        elsif(/^ +- (.*)/) {
            if($in_example) {
                my $ex = $1;
                $ex =~ s/\s+\z//;
                push @examples, $ex if length($ex);
            }
        }
        else {
            $in_example = 0;
        }
    }
    close($fh);

    return @examples;
}

sub write_symbol_examples {
    my ($symbol, $examples_ref) = @_;
    my @examples = @{$examples_ref};

    my $outfile = "$symbol-examples.gen";
    open(my $out, ">", $outfile) or die "cannot write $outfile: $!";

    if(@examples) {
        my $noun = @examples == 1 ? "example" : "examples";
        my $sym_esc = html_escape($symbol);
        print $out "<hr><a name=\"EXAMPLES\"></a><h2 class=\"nroffsh\">Stand-alone  examples using $sym_esc</h2>\n";
        print $out "<table>\n";

        my $i = 0;
        for my $ex (@examples) {
            my $base = $ex;
            $base =~ s/\.(c|cpp)\z//;
            my $html = html_escape("$base.html");
            my $label = html_escape($ex);
            my $desc = html_escape(example_desc($ex));
            print $out "<tr><td>&#8227;&nbsp;<a href=\"$html\">$label</a></td><td>$desc</td></tr>\n";
        }

        print $out "</table>\n";
        print $out "<p>See the full <a href=\"example.html\">list of all libcurl examples</a>.</p>\n";
    }

    close($out);
}

for my $dir ($mandir, $optdir) {
    opendir(my $dh, $dir) or die "cannot opendir $dir: $!";
    my @manpages = sort grep { /\.md\z/ && -f "$dir/$_" } readdir($dh);
    closedir($dh);

    for my $file (@manpages) {
        my @examples = parse_manpage_examples("$dir/$file");

        my $symbol = $file;
        $symbol =~ s/\.md\z//;
        write_symbol_examples($symbol, \@examples);
    }
}
