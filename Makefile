PANDOC ?= pandoc
PYTHON ?= python3
BUILD := build
PDF := $(BUILD)/article.pdf
SOURCES := $(sort $(wildcard docs/*.md))
ASSETS := $(wildcard assets/*.png)
SUPPORT := filters/table_labels.lua tex/preamble.tex bib.bib gost-r-7.0.100-2018.csl Makefile

.DEFAULT_GOAL := pdf
.PHONY: all pdf check clean rebuild

all: pdf
pdf: $(PDF)

$(PDF): $(SOURCES) $(ASSETS) $(SUPPORT)
	mkdir -p $(BUILD)
	$(PANDOC) $(SOURCES) --from=markdown+raw_tex+fenced_divs \
	  --standalone --pdf-engine=xelatex --resource-path=. \
	  --variable=mainfont:'DejaVu Serif' --variable=fontsize:11pt \
	  --variable=papersize:a4 --variable=geometry:margin=2.2cm \
	  --variable=colorlinks:true --variable=linkcolor:blue \
	  --number-sections --include-in-header=tex/preamble.tex \
	  --citeproc --bibliography=bib.bib --csl=gost-r-7.0.100-2018.csl \
	  --lua-filter=filters/table_labels.lua --output=$@

check: pdf
	$(PYTHON) scripts/check_pdf.py $(PDF)

clean:
	rm -rf $(BUILD)

rebuild:
	$(MAKE) clean
	$(MAKE) check
