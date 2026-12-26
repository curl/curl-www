#!/usr/bin/env perl

$root="../../cvssource";
$dir="$root/docs/examples";

opendir(DIR, $dir) || die "cannot opendir $dir: $!";
my @samps = grep { /\.(c|cpp)\z/ && -f "$dir/$_" } readdir(DIR);
closedir DIR;

sub scanexample {
    my ($dir, $file)=@_;

    open(F, "<$dir/$file");
    while(<F>) {
        my $l = $_;
        chomp $l;
        if($l =~ /^(.*)(CURLOPT_[A-Z_0-9]*)(.*)/) {
            my $n = $usedinexample{$2}++;
            if($n < 5) {
                $optinexample{$2}.="$file ";
            }
        }
    }
    close(F);
}

sub scancurlh {
    open(F, "<$root/include/curl/curl.h");
    while(<F>) {
        my $l = $_;
        chomp $l;
        if($l =~ /^  CURLOPT\(([A-Z_0-9]*)(.*)/) {
            if($1 !~ /OBSOLETE/) {
                $usedinheader{"$1"}++;
            }
        }
    }
    close(F);

}

for(@samps) {
    scanexample($dir, $_);
}
scancurlh();

my $lacks = 0;
print "<table><tr><th>Option</th><th>Examples</th></tr>\n";
for(sort keys %usedinheader) {
    my $ex;
    my $opt = $_;
    my @s = split (/ /, $optinexample{$opt});
    my $l=0;
    my %used;
    for(@s) {
        my $html= $_;
        $html =~ s/\.c/\.html/;
        if(!$used{$_}) {
            $ex .= sprintf("<a href=\"%s\">%s</a> ", $html, $_);
            $used{$_}++;
        }
    }
    if(!$ex) {
        $ex = "&nbsp;";
        $lacks++;
    }

    $anchor = $opt;
    $docs = "https://curl.se/libcurl/c/$anchor.html";
    printf("<a name=\"%s\"></a><tr><td><a href=\"%s\">%s</a></td><td>%s</td></tr>\n",
           $_, $docs, $_, $ex);
    $total++;
}
print "</table>";
printf "<p> Out of the $total options, %u are used by at least one example\n",
    $total - $lacks;
