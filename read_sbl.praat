form: "Choose file"
	infile: "Path", ""
	positive: "Sampling frequency", "22050"
endform

sound = Read Sound from raw 16-bit Little Endian file: path$
selectObject: sound
Override sampling frequency: sampling_frequency