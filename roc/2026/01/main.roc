import "./test.txt" as test_data : Str
import "./input.txt" as input_data : Str

test_parsed = parse_input(test_data)
input_parsed = parse_input(input_data)
	
main! = |_| {
  _ = step1(test_parsed)
  _ = step2(test_parsed)
  _ = step1(input_parsed)
  _ = step2(input_parsed)
	Ok({})
}

result_test = {
  part1: 186276.U128,
  part2: 193050.U128,
}

result_input = {
  part1: 129518750.U128,
  part2: 284756420.U128,
}

expect step1(test_parsed) == result_test.part1
expect step2(test_parsed) == result_test.part2

expect step1(input_parsed) == result_input.part1
expect step2(input_parsed) == result_input.part2

parse_input : Str -> List(U128)
parse_input = |s| s
	.trim()
	.split_on("\n")
	.keep_oks(U128.from_str)

count_ids : List(U128) -> Dict(U128, U128)
count_ids = |ids| {
	count = |result| match result {
				Err(Missing) => Ok(1)
				Ok(value) => Ok(value + 1)
			}
	ids.fold(
		Dict.with_capacity(ids.len()),
		|dict, item| dict.update(item, count)
	)
}

step1 = |ids| {
	result = count_ids(ids)
		.to_list()
		.sort_by(|(_, value)| value)
		.take_last(3)
		.map(|v| v.0)
		.fold(1, U128.times)
  dbg "Step1 result: ${Str.inspect(result)}"
  result
}

step2 = |ids| {
	result = count_ids(ids)
		.to_list()
		.sort_by(|(_, value)| value)
		.take_first(3)
		.map(|v| v.0)
		.fold(1, U128.times)
  dbg "Step2 result: ${Str.inspect(result)}"
  result
}
