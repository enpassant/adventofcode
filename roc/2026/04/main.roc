import "./input.txt" as input_data : Str

input_parsed = parse_input(input_data)

input_parsed_2 = parse_input_2(input_data)

main! = |_| {
	echo!("Result part1: ${step1(input_parsed).to_str()}\n")
	echo!("Result part2: ${step2(input_parsed_2).to_str()}\n")
	Ok({})
}

Color := [Red, Orange, Yellow, Green, Blue, Violet].{
	is_eq : _
	to_hash : _

	from = |ch| match ch {
		'r' => Ok(Red)
		'o' => Ok(Orange)
		'y' => Ok(Yellow)
		'g' => Ok(Green)
		'b' => Ok(Blue)
		'v' => Ok(Violet)
		_ => Err(Illegible)
	}
}

TryColor : Try(Color, [Illegible])

expect parse_input("rgbrgbrgbr\n?rv\no??v???y\n??bg?v??\n??b?????\n???") |> step1 == 16.U64
expect parse_input_2("rro??\n?g\n?g???\n??r?????\n??g?\n??\nyy?v?o\n???v\nb?g??\n?y??v?or\n????r?o\n??\n?????\n?r??v?r") |> step2 == 16.U64

expect step1(input_parsed) == 7897.U64
expect step2(input_parsed_2) == 1589.U64

parse_input : Str -> List(List(TryColor))
parse_input = |s| s
	.trim()
	.split_on("\n")
	.map(|str| str.to_utf8().map(|ch| Color.from(ch)))

parse_input_2 : Str -> List(TryColor)
parse_input_2 = |s| s
	.trim()
	.to_utf8()
	.drop_if(|ch| ch == '\n')
	.map(|ch| Color.from(ch))

get_used_colors : List(TryColor) -> Set(Color)
get_used_colors = |ls| Set.from_list(ls.keep_oks(|v| v))

check_list : List(TryColor), U64 -> Bool
check_list = |ls, count| {
	result_dict = ls.fold_with_index_until(
		Dict.with_capacity(count),
		|dict, try_color, i|
			match try_color {
				Err(Illegible) => Continue(dict)
				Ok(color) => match dict.get(i % count) {
					Err(_) => Continue(dict.insert(i % count, color))
					Ok(c) => if (c == color) Continue(dict) else Break(Dict.empty())
				}
			},
	)

	!result_dict.is_empty()
}

calc_min : List(TryColor) -> U64
calc_min = |ls| {
	used_colors = get_used_colors(ls)
	len = used_colors.len()
	if len <= 1 {
		1
	} else {
		for count in (len.max(1))..=ls.len() {
			if check_list(ls, count) {
				return count
			}
		}
		len
	}
}

step1 : List(List(TryColor)) -> U64
step1 = |data| {
	result = data.map(|ls| calc_min(ls)).sum()
	dbg "Step1 result: ${Str.inspect(result)}"
	result
}

step2 : List(TryColor) -> U64
step2 = |data| {
	result = calc_min(data)
	dbg "Step2 result: ${Str.inspect(result)}"
	result
}
