form: "Choose file"
	infile: "Path", ""
	text: "Point tiers", ""
	text: "Point processes", "G1"
	text: "Skip", "G3"
endform


i = 0
letters$# = {"G", "B", "Y", "R"}
digits$# = {"1", "2", "3", "4", "5"}

num_levels = 20

for d from 1 to 5
	for a from 1 to 4
		ind = 2 ^ i
		codes$[ind] = letters$#[a] + digits$#[d]
		num_interval[ind] = 1
		tier_type$[codes$[ind]] = "IT"
		i = i + 1
	endfor
endfor

point_tiers$# = splitByWhitespace$#(point_tiers$)
for p from 1 to size(point_tiers$#)
	tier_type$[point_tiers$#[p]] = "PT"
endfor
point_processes$# = splitByWhitespace$#(point_processes$)
for p from 1 to size(point_processes$#)
	tier_type$[point_processes$#[p]] = "PP"
endfor
skip$# = splitByWhitespace$#(skip$)
for p from 1 to size(skip$#)
	tier_type$[skip$#[p]] = "Skip"
endfor


num_tiers = 1

if endsWith(path$, ".wav")
	sound = Read from file: path$
	fs_req = 0
elif endsWith(path$, ".sbl")
	sound = Read Sound from raw 16-bit Little Endian file: path$
	fs_req = 1
else
	exitScript("Only .wav and .sbl sounds are supported!")
endif

selectObject: sound
sound_name$ = selected$()
sound_name$ = extractLine$(sound_name$, " ")

if fs_req = 0
	seg_path$ = replace$(path$, ".wav", ".seg", 0)
	endtime = Get end time
	grid = Create TextGrid: 0, endtime, sound_name$, ""
	for p from 1 to size(point_processes$#)
		pp[point_processes$#[p]] = Create empty PointProcess: sound_name$ + "_" + point_processes$#[p], 0, endtime
	endfor
else
	seg_path$ = replace$(path$, ".sbl", ".seg", 0)
endif

procedure readSeg: .path$
	.text$# = readLinesFromFile$# (.path$)
	.labels_start = index(.text$#, "[LABELS]")
	for .i from 2 to .labels_start - 1
		.param$ = left$(.text$# [.i], index(.text$# [.i], "=") - 1)
		.value = extractNumber(.text$# [.i], "=")
		params [.param$] = .value
	endfor
	if not variableExists("grid")
		selectObject: sound
		if params["N_CHANNEL"] != 1 or params["BYTE_PER_SAMPLE"] != 2 or params["CODE"] != 0
			removeObject: sound
			exitScript: "Only 16-bit mono .sbl sounds are supported!"
		endif
		Override sampling frequency: params["SAMPLING_FREQ"]
		endtime = Get end time
		grid = Create TextGrid: 0, endtime, sound_name$, ""
		for p from 1 to size(point_processes$#)
			pp[point_processes$#[p]] = Create empty PointProcess: sound_name$ + "_" + point_processes$#[p], 0, endtime
		endfor
	endif
	.offset = 1
	for .i from .labels_start + 1 to size(.text$#)
		first = index(.text$# [.i], ",")
		byte = number(left$(.text$# [.i], first - 1))
		lvlname$ = right$(.text$# [.i], length(.text$# [.i]) - first)
            	second = index(lvlname$, ",")
            	level = number(left$(lvlname$, second - 1))
		
            	.name$ = right$(lvlname$, length(lvlname$) - second)
            	.time = byte / params["SAMPLING_FREQ"] / params["N_CHANNEL"] / params["BYTE_PER_SAMPLE"]
            	if variableExists("tiers[" + fixed$(level, 0) + "]")
			.tier_num = tiers[level]
		else
			selectObject: grid
			if tier_type$[codes$[level]] = "IT"
				num_tiers = num_tiers + 1
				.tier_num = num_tiers
				tiers[level] = .tier_num
				Insert interval tier: num_tiers, codes$[level]
			elif tier_type$[codes$[level]] = "PT"
				num_tiers = num_tiers + 1
				.tier_num = num_tiers
				tiers[level] = .tier_num
				Insert point tier: num_tiers, codes$[level]
			endif		
		endif
		if tier_type$[codes$[level]] = "IT"
			if .time != 0 and .time != endtime
				Insert boundary: .tier_num, .time
				num_interval[level] = num_interval[level] + 1
			endif
			Set interval text: .tier_num, num_interval[level], .name$
		elif tier_type$[codes$[level]] = "PT"
			Insert point: .tier_num, .time, .name$
			num_interval[level] = num_interval[level] + 1
		elif tier_type$[codes$[level]] = "PP"
			selectObject: pp[codes$[level]]
			Add point: .time
		endif
	endfor
endproc

if fileReadable(seg_path$)
	appendInfoLine("Reading .seg file")
	@readSeg: seg_path$
else
	appendInfoLine("No .seg file found, looking for individual .seg_* files")
	for i from 0 to num_levels - 1
		if tier_type$[codes$[2 ^ i]] != "Skip" and fileReadable(seg_path$ + "_" + codes$[2 ^ i])
			appendInfoLine("Found file .seg_" + codes$[2 ^ i])
			@readSeg: seg_path$ + "_" + codes$[2 ^ i]
		endif
	endfor
endif

selectObject: grid
if num_tiers > 1
	Remove tier: 1
else
	appendInfoLine("Warning: no tiers were created!")
endif
