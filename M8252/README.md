---
type: "product"
code: "M8252"
title: "Equalizing/clamping video DA"
category: "8200 Distribution Series"
year: 1997
tags: ["product", "simulation", "8200-distribution-series"]
made_by: "sim_pages"
---

# M8252 — Equalizing/clamping video DA

**▶ [Open the M8252 simulation](https://wardbecksystems.github.io/WBSps.ca/Github.WardBeckSystems/PRODUCTS/PRODUCTS.MF8200/SIMULATION/?plugin=m8252)** — front panel, operator tutorial, one second in slow motion, block diagram, schematics and how each control drives the firmware

|  |  |
|---|---|
| Type | product (simulated) |
| Family | 8200 Distribution Series |
| Year | [1997\|30](https://wardbecksystems.github.io/WBSps.ca/PAGES/Year-1997.html) |
| Depth | Hardware model |
| Simulation tabs | [Simulator](https://wardbecksystems.github.io/WBSps.ca/Github.WardBeckSystems/PRODUCTS/PRODUCTS.MF8200/SIMULATION/?plugin=m8252#sim) · [Tutorial](https://wardbecksystems.github.io/WBSps.ca/Github.WardBeckSystems/PRODUCTS/PRODUCTS.MF8200/SIMULATION/?plugin=m8252#tutorial) · [One second](https://wardbecksystems.github.io/WBSps.ca/Github.WardBeckSystems/PRODUCTS/PRODUCTS.MF8200/SIMULATION/?plugin=m8252#second) · [Block diagram](https://wardbecksystems.github.io/WBSps.ca/Github.WardBeckSystems/PRODUCTS/PRODUCTS.MF8200/SIMULATION/?plugin=m8252#block) · [Schematics](https://wardbecksystems.github.io/WBSps.ca/Github.WardBeckSystems/PRODUCTS/PRODUCTS.MF8200/SIMULATION/?plugin=m8252#schematic) · [Signal path](https://wardbecksystems.github.io/WBSps.ca/Github.WardBeckSystems/PRODUCTS/PRODUCTS.MF8200/SIMULATION/?plugin=m8252#software) · [Findings](https://wardbecksystems.github.io/WBSps.ca/Github.WardBeckSystems/PRODUCTS/PRODUCTS.MF8200/SIMULATION/?plugin=m8252#findings) |
| Archive folder | `#MF8200 #SERIES/M8252 - #Master  #MF82` |

## What it is

The cable-equalizing, hum-clamping version of the M8251 video DA. It keeps the M8251’s EL2099 output stage and eight 75 Ω outputs and adds an OPA650 equaliser and an LM1881-keyed back-porch clamp. Laid out in Tango in Nov 1997|30; the OrCAD sheet titled “ANALOG VIDEO DA — EQULIZING/CLAMPING” was revised in 2001|34.

## In the simulation

- Board drawn from the real M8252.PCB Tango layout
- Cable EQ: dial out up to 300 m of loss at 3.58 MHz
- LM1881 back-porch clamp kills 60 Hz hum, line by line
- BNC1 / BNC3 rear modules and the looping input
- Findings: M8251 title block and 12 stray frame connectors left in the files

This page was made from the device simulation because the archive database has no device page for M8252. See the [simulation index](https://wardbecksystems.github.io/WBSps.ca/siumulation-index.html) for every simulated product.
