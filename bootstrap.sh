#!/bin/sh

# meant to be updated by mkdash.pl
touch dash.gen

mkdir -p dl/data
mkdir -p download/archeology
touch dl/data/databas.db

if test ! -d cvssource; then
  echo "specify full path to curl source code root dir"
  read -r code
  ln -sf "${code}" cvssource
fi

if test ! -d trurl/trurl-www; then
  git clone https://github.com/curl/trurl.git trurl/trurl-www
fi

if test ! -d wcurl/wcurl-repo; then
  git clone https://github.com/curl/wcurl.git wcurl/wcurl-repo
fi

touch ca/cacert.pem
touch ca/pemlist.gen

cd libcurl/c || exit 1
./mkopts.pl
./mkexam.pl
./mk-symbol-examples.pl

cd ../../dev || exit 1
touch summary.t
touch cvs.t
touch keywords.txt
touch table.t
