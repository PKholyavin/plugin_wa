## Plugin for Praat to read Wave Assistant annotation files (SEG, SEG_**) and sound files (SBL)

### Installation

See [here](https://www.fon.hum.uva.nl/praat/manual/plug-ins.html).

### Features

Adds two new commands:

**Read Sound with adjacent annotation files (WA)...**: Open -> Read Sound with adjacent annotation files...

Parameters:
* path to SBL/WAV file;
* list of SEG levels to keep as point tiers, separated by spaces, e.g. "B1 B2";
* list of SEG levels to convert to point processes, separated by spaces, e.g. "G1 G3";
* list of SEG levels to skip entirely, separated by spaces, e.g. "Y3 R3".

Levels not specified in the fields will be converted to interval tiers.

Limitations:
* Only Praat encodings are supported. In particular, Windows-1251-encoded SEGs will be displayed as mojibake;
* When reading a SEG file with all levels, the tiers created from these levels will be displayed in the order in which
the labels first appeared in the file.

**Read from SBL file**: Open -> Read from special sound file

Parameters:
* path to SBL file;
* sampling frequency.

