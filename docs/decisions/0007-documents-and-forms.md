# 0007. Documents and forms follow the profile

Status: Accepted · 2026-12-20

## Context

The association writes documents in Google Docs and takes new members
through a Google Form. The graphical profile ([0005](0005-graphical-profile.md))
covered the website and a type scale for documents, but not headers,
footers, links, white paper, or forms, and it allowed the arms below their
print minimum in a document header.

## Decision

A document template (`assets/profil/filer/amks-vanner-dokumentmall.docx`,
built by `tools/dokumentmall/`) sets the profile's styles: the horizontal
lockup 2.1 cm high in the header over a red line, a grey footer with name,
email address and page number, and red underlined links. The arms are at
least 16 mm in print and 32 px on screen in every use, alone or with the
name. Emphasis is bold or italic, never colour. White paper follows the same
contrast rules as the site's base colour.

The membership form uses a dark blue header with the lockup and the tagline
*Vänner till Arméns musikkår*, Libre Baskerville, and the theme colour
`#1A2238`. Its theme is set by hand, because the Google Forms API cannot set
one. The form and the documents live in the association's own Google
account, not a member's.
