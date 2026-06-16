# ivoatex Makefile.  See http://ivoa.net/documents/notes/IVOATexDoc
# for the targets available.

# short name of your document (edit $DOCNAME.tex; would be like RegTAP)
DOCNAME = UWS

# count up; you probably do not want to bother with versions <1.0
DOCVERSION = 1.1

# Publication date, ISO format; update manually for "releases"
DOCDATE = 2016-10-24

# What is it you're writing: NOTE, WD, PR, REC, PEN, or EN
DOCTYPE = REC

# An e-mail address of the person doing the submission to the document
# repository (can be empty until a make upload is being made)
AUTHOR_EMAIL=paul.harrison@manchester.ac.uk

# Source files for the TeX document (but the main file must always
# be called $(DOCNAME).tex)
SOURCES = $(DOCNAME).tex gitmeta.tex

# List of image files to be included in submitted package (anything that
# can be rendered directly by common web browsers)
FIGURES =

# List of PDF figures (figures that must be converted to pixel images to
# work in web browsers).
VECTORFIGURES =

# Additional files to distribute (e.g., CSS, schema files, examples...)
AUX_FILES =

$(DOCNAME).md: UWStmp.xml htmlTranslate.xslt
	xsltproc -o UWStmp.html htmlTranslate.xslt UWStmp.xml
	pandoc -f html -t markdown -o $@ UWStmp.html


-include ivoatex/Makefile

$(DOCNAME).tex: $(DOCNAME).md fullbib.json
	pandoc -s -f markdown+shortcut_reference_links -t latex -V colorlinks=true -N  --template=ivoatex/pandoc/latex.template --lua-filter=ivoatex/pandoc/include-code-files.lua --wrap=auto --columns=60 -o $@ UWS.yaml $<

# this does produce an HTML directly rather than going via the intermediate LaTeX file, but the LaTeX is still processed and there is a warning about the original target being ignored.
$(DOCNAME).html: $(DOCNAME).md fullbib.json
	pandoc -s --css=https://www.ivoa.net/misc/ivoa_wd.css --css=ivoatex/pandoc/page.css --template=ivoatex/pandoc/template.html \
	--lua-filter=ivoatex/pandoc/alt-bib-ids.lua --citeproc --metadata bibliography=fullbib.json --metadata link-citations=true  \
	--lua-filter=ivoatex/pandoc/include-code-files.lua  --lua-filter=ivoatex/pandoc/number-sections.lua --toc   -o $@ $<

# this step is needed to produce the csljson file that the lua filter alt-bib-ids.lua uses to rewrite the citations in the markdown file to use the correct bibtex keys.
fullbib.json: ivoatex/docrepo.bib ivoatex/ivoabib.bib
	pandoc -s -f biblatex -t csljson    \
	   -o $@ $^


ivoatex/Makefile:
	@echo "*** ivoatex submodule not found.  Initialising submodules."
	@echo
	git submodule update --init

test:
	@echo "No tests defined yet"
