#!/bin/bash


mkdir dump

for file in *.pdf; do
    markitdown "$file" > "${file%%.*}.md"
    mv "$file" dump
    echo "finished converting $file to markdown"
done


