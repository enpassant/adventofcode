import "./test.txt" as test_data : List(U8)
import "./input.txt" as input_data : List(U8)

test_parsed = parse_input(test_data)
input_parsed = parse_input(input_data)
	
main! = |_| {
  echo!("Test part1: ${step1(test_parsed).to_str()}\n")
  echo!("Test part2: ${step2(test_parsed).to_str()}\n")
  echo!("Result part1: ${step1(input_parsed).to_str()}\n")
  echo!("Result part2: ${step2(input_parsed).to_str()}\n")
	Ok({})
}

result_test = {
  part1: 16.U128,
  part2: 32.U128,
}

result_input = {
  part1: 3865.U128,
  part2: 6271.U128,
}

expect step1(test_parsed) == result_test.part1
expect step1(input_parsed) == result_input.part1

expect step2(test_parsed) == result_test.part2
expect step2(input_parsed) == result_input.part2

parse_colors : U8 -> Try(U128, U8)
parse_colors = |c| match c {
	'r' => Ok(0.U128)
	'o' => Ok(1.U128)
	'y' => Ok(2.U128)
	'g' => Ok(3.U128)
	'b' => Ok(4.U128)
	'v' => Ok(5.U128)
	ch => Err(ch)
}

parse_input : List(U8) -> List(U128)
parse_input = |ls| ls.keep_oks(parse_colors)

calc_distance : U128, U128 -> U128
calc_distance = |c1, c2| {
	# dbg "${Str.inspect(c1)}, ${Str.inspect(c2)}"
	if c2 > c1 c2 - c1
	else (6 + c2 - 1 - (c1 % 6)) % 6 + 1
}

step1 : List(U128) -> U128
step1 = |data| {
	result = data.fold(
		0.U128,
		|sum, c| sum + calc_distance(sum % 6, c)
	)
  dbg "Step1 result: ${Str.inspect(result)}"
  result
}

count : Try(U128, _) -> Try(U128, _)
count = |result| match result {
	Err(Missing) => Ok(1)
	Ok(value) => Ok(value + 1)
}

parse_input2 : List(U128) -> Dict(U128, U128)
parse_input2 = |ls| ls
	.fold(
		Dict.with_capacity(6),
		|d, item| d.update(item, count) 
	)

step2 : List(U128) -> U128
step2 = |data| {
	calc_next : Dict(U128, U128), U128 -> U128
	calc_next = |dict, sum| {
		var $max_distance = 0.U128
		var $max_color = 0.U128
		color = sum % 6
		for c in 0..=5 {
		  if dict.contains(c) {
				distance = calc_distance(color, c)
				if (distance > $max_distance) {
					$max_distance = distance
					$max_color = c
				}
			}
		}
		if ($max_distance > 0) {
			updated_dict = dict.update(
				$max_color,
				|v| match v {
					Ok(1.U128) => Err(Missing)
					Ok(n) => Ok(n - 1)
					_ => Err(Missing)
				}
			)
			calc_next(updated_dict, sum + $max_distance)
		} else {
			sum
		}
	}
	dict = parse_input2(data)
	result = calc_next(dict, 0.U128)
  dbg "Step2 result: ${Str.inspect(result)}"
  result
}
