import "./test.txt" as test_data : Str
import "./input.txt" as input_data : Str

test_parsed = parse_input(test_data) ?? crash("")
input_parsed = parse_input(input_data) ?? crash("")

main! = |_| {
	echo!("Result part1: ${step1(input_parsed).to_str()}\n")
	echo!("Result part2: ${step2(input_parsed).to_str()}\n")
	Ok({})
}

expect step1(test_parsed) == "dceacbed"
expect step2(test_parsed) == "edebcaac"

Parameters : {
	seed: Str,
	start: U64,
	length: U64,
}

parse_input : Str -> Try(Parameters, _)
parse_input = |s| match s {
	"Seed: ${seed}\nPassword start: ${start}\nPassword length: ${length}" => {
		Ok({
			seed: seed,
			start: U64.from_str(start.trim())?,
			length: U64.from_str(length.trim())?},
		)
	}
	_ => Err(WrongInput)
}

calc_pos : U64 -> U64
calc_pos = |n| n * (n - 1) / 2

calc_step : U64 -> U64
calc_step = |x| ((1 + Dec.sqrt(8 * x.to_dec() - 7)) // 2).to_u64_wrap()

search = |parameters| {
	seed_len = parameters.seed.count_utf8_bytes()
	seed_utf8 : List(U8)
	seed_utf8 = parameters.seed.to_utf8()
	
	loop = |idx, c| {
		if c == 0 return idx
		if idx <= seed_len idx else {
			step = calc_step(idx - seed_len)
			pos = calc_pos(step) + seed_len + 1
			loop(step + pos + step - idx - 1, c - 1)
		}
	}

	result = (0.U64..<parameters.length).iter().map(|i| {
		idx = loop(parameters.start + i, 10)
		seed_utf8.get(idx - 1).ok_or('?')
	})

	Str.from_utf8(List.from_iter(result)) ?? ""
}

step1 = |data| {
	result = search(data)
	dbg "Step1 result: ${result}"
	result
}

step2 = |data| {
	start = {..data, start: 100000000000000 + data.start}
	result = search(start)
	dbg "Step2 result: ${result}"
	result
}
