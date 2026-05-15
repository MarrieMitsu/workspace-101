#import "@preview/cmarker:0.1.8"

#let version = read("./VERSION").trim()
#let author = "MarrieMitsu"
#let authorsite = "https://marriemitsu.pages.dev/"
#let source = "https://github.com/MarrieMitsu/workspace-101"
#let tree = source + "/tree/" + version
#let release = source + "/releases/download/" + version
#let pdf = "workspace-101.pdf"
#let pdfurl = release + "/" + pdf

#set document(
  title: [Workspace-101],
  author: author,
  description: [An opinionated guiding framework for file organization and project management, designed to accommodate users of all technical backgrounds],
)
#set text(lang: "en")
#set raw(syntaxes: "assets/PowerShell.sublime-syntax/PowerShell.sublime-syntax")
#set par(justify: true)

*Author*: #link(authorsite)[#author] \
*Source*: #link(source) \
*PDF*: #link(pdfurl)[#pdf] \
*Version*: #link(tree)[#version] \

{{banner}}

This document establishes an opinionated guiding framework for file organization and project management, designed to accommodate users of all technical backgrounds. It provides a simple, copy-and-paste system for creating new project workspaces, archiving completed work, and syncing cloud storage, ensuring a clean, accessible, and efficient environment.

#outline()

#cmarker.render(read("./workspace-101.md"))


*Copyright (c) #datetime.today().year() #author*
