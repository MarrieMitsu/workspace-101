#import "@preview/ilm:2.0.0": *
#import "@preview/cmarker:0.1.8"

#let version = read("./VERSION").trim()
#let parts = version.slice(1).split(".")
#let (year, month, day) = parts.slice(0, 3)

#set text(lang: "en")
#set raw(syntaxes: "assets/PowerShell.sublime-syntax/PowerShell.sublime-syntax")

#show: ilm.with(
  title: [Workspace-101],
  authors: "MarrieMitsu",
  abstract: [
    This document establishes an opinionated guiding framework for file organization and project management, designed to accommodate users of all technical backgrounds. It provides a simple, copy-and-paste system for creating new project workspaces, archiving completed work, and syncing cloud storage, ensuring a clean, accessible, and efficient environment.
  ],
  date: datetime(year: int(year), month: int(month), day: int(day)),
  raw-text: (
    font: "Iosevka",
    size: 9pt,
  ),
  figure-index: (enabled: true),
  table-index: (enabled: true),
  listing-index: (enabled: true),
)

#cmarker.render(read("./workspace-101.md"))
