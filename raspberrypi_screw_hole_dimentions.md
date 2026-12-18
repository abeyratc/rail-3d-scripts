The Raspberry Pi 4 Model B uses four **M2.5** mounting holes (about **2.7 mm** nominal diameter) arranged in a **58 × 49 mm** center-to-center rectangle on an 85 × 56 mm board.

### Key Specs
* **Hole spacing (center-to-center):** 58 mm along the long side × 49 mm along the short side
* **Hole diameter:** ~2.7 mm nominal
* **Recommended hardware:** M2.5 screws and standoffs
* **Board thickness around holes:** ~1.6 mm
* **Coordinates (relative to corner datum):** (3.5, 3.5), (61.5, 3.5), (3.5, 52.5), and (61.5, 52.5) mm

### CAD & Enclosure Notes
* **Not centered:** The 58 × 49 mm pattern sits **3.5 mm** from the GPIO/power edge and **23.5 mm** from the USB/Ethernet edge.
* **Tight tolerance:** With a ~2.7 mm hole and M2.5 hardware, standoff alignment leaves very little margin—dimension from a single datum rather than adding extra hole-to-hole slop.
* **Reference drawings:** Check the [KapyCAD Raspberry Pi mounting hole guide](https://kapycad.com) for a quick cross-board comparison, or pull the [Raspberry Pi mechanical drawing (RP-008343-DS)](https://raspberrypi.com) if you're verifying clearances.