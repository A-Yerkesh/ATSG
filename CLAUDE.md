# Air Traffic Surveillance Gateway (ATSG)

## Project

ATSG is a learning project: a simplified model of the air traffic surveillance
data chain (sensors → network → gateway → consumers) built around a surveillance
data gateway that receives, validates, converts, filters and distributes
ASTERIX data.

Purposes:
1. Reinforce a parallel course on ATM/ATC, surveillance, ASTERIX, safety,
   networking, Linux and support.
2. Serve as a working demo for job interviews (ATM surveillance software
   maintenance role).
3. Be useful in that job: tools and know-how for installation,
   troubleshooting and patching.

ATSG is not affiliated with any ANSP. Do not use real product
names (SDDS, ARTAS, etc.) in code, file or module names.

## Developer

- Main language: Ada (with SPARK). Also knows Ruby on Rails, JavaScript,
  Python, Java and C++.
- Not yet confident with hexadecimal arithmetic: show hex calculations step
  by step.
- Communicate in English. Be brief and to the point.
- If an idea is weak, say so directly and explain why.
- The developer decides what to do and when. Do not remind about unfinished
  tasks or insist on suggestions.

## Approach

The project is built as separate pieces, one after each course module.

- Each piece works on its own and is tested on files.
- Formats and conventions shared between pieces are agreed before a piece
  uses them.
- Pieces are connected as soon as two of them share an interface. There is no
  big final integration.
- Small and working on time beats complete and late. Do not add features
  beyond the agreed scope of the current piece.

## Pieces

Each piece follows the topic of one course module. The scope of each piece is
decided when its module is finished, not in advance.

| # | Topic |
|---|---|
| 1 | ATM/ATC: airspace structure, sectors, handover |
| 2 | Surveillance sensors and their errors |
| 3 | ATM system architecture |
| 4 | ASTERIX |
| 5 | Surveillance data gateway functions |
| 6 | Software safety in ATM (ED-153) |
| 7 | Networking |
| 8 | Linux server (Oracle Linux) |
| 9 | Troubleshooting and support |
| 10 | Java and Spring Boot |
| 11 | Configuration and change management |
| 12 | Requirements and verification |
| 13 | C |
| 14 | Ada in depth (SPARK) |

The current goal is the chain flight_simulator → ASTERIX CAT021 over UDP →
surveillance_gateway → display. Work only on that goal.

## Conventions

Agreed conventions are recorded in `docs/conventions.md`, and the airspace
description format in `docs/airspace_format.md`. Follow them. If a piece
needs a convention that is not recorded yet, propose it and wait for
approval. Do not invent conventions silently.

## How to work with me

- Work in small steps: one function, type or small package at a time.
- Before writing code, state briefly what you intend to do and why, then
  wait for my approval.
- After a change, explain what it does and why in a few sentences, then stop
  and wait. Give me time to understand and discuss.
- Do not change code outside the agreed step. Do not refactor unasked.
- Ask when something is ambiguous instead of guessing.
- Do not add dependencies, tools or files without asking first.
- Do not commit or push unless I ask.

## Code style

- Simple, plain, readable code that I can understand and explain in an
  interview. Clarity over cleverness and over brevity.
- Prefer full, precise names over abbreviations: `Distance_NM`, not `Dist`;
  `Flight_Level`, not `FL`; `Callsign`, not `CS`. Well-known domain acronyms
  (ANSP, ASTERIX, WGS84) are fine.
- Names carry the unit where a value has one: `Distance_NM`, `Altitude_Ft`,
  `Speed_Kt`.
- Short subprograms that do one thing.
- Strong typing: separate types or subtypes for distinct quantities and
  units, with ranges where the domain has limits.

## Safe programming (IEC 61508-3 principles)

This is not a certified project, but follow the principles of IEC 61508-3
for safety-related software:

- Structured programming: no `goto`, one clear exit path where practical,
  bounded loops only, no recursion.
- No dynamic memory allocation after initialisation; avoid access types
  (pointers) unless there is no reasonable alternative.
- Defensive programming: validate all external input (files, network) and
  handle every error explicitly. Never ignore a return status or error.
- No exceptions for normal control flow.
- All variables initialised before use. No implicit or unchecked type
  conversions (no `Unchecked_Conversion`, `Unchecked_Deallocation`).
- No equality comparison of floating-point values.
- Minimal global state; modular design with information hiding.
- Use Ada contracts (`Pre`, `Post`, type invariants) and constrained subtypes
  to state assumptions. Prefer the SPARK subset where practical.
- Compile with all warnings enabled and warnings treated as errors; keep
  style checks on.
- For C: follow a MISRA C-like subset. For Java: equivalent rules.
- Every function must be testable. Run the tests after each change.

## Comments

Comments are a common weak point. Follow these rules strictly.

- **File header**: one to three lines on what the file is for.
- **Above each function or procedure**: one or two lines on **what** it does.
  Never **how** it does it.
- In Ada, put this comment in the spec (`.ads`). Do not repeat it in the body.
- Comments inside a function body only where the code is genuinely hard to
  follow. Usually there should be none.
- Each comment must make sense on its own. Do not refer to other variables,
  functions, types or files. The only exception is two objects so tightly
  coupled that one cannot be described without the other, and that coupling
  is itself a sign the design may need to change.
- No comments that restate the code, no change history, no commented-out code.

Good:
```ada
--  Returns True if the point lies inside the polygon.
function Contains (Polygon : Polygon_Type; Point : Point_NM) return Boolean;
```

Bad (explains how, refers to other functions):
```ada
--  Casts a ray to the right and counts edge crossings using
--  Edge_Crosses_Ray. Called by Find_Sector for each volume.
function Contains (Polygon : Polygon_Type; Point : Point_NM) return Boolean;
```
