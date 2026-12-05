input_parsed = parse_input("[9] [bksp] [oct] [1->9] [4] [/3] [*7] [*9] [0->7]")

main! = |_| {
	echo!("Result part1: ${step1(input_parsed).to_str()}\n")
	echo!("Result part2: ${step2(input_parsed).to_str()}\n")
	Ok({})
}

expect parse_input("[9] [*9] [/2] [1->9] [oct] [bksp]") |> step1 == 4268.U64
expect parse_input("[9] [*9] [/2] [1->9] [oct] [bksp]") |> step2 == 35332647.U64

expect step1(input_parsed) == 24359.U64
expect step2(input_parsed) == 37891524.U64

Button : [Unknown, Number(U8), Multiply(U8), Divide(U8), Replace(U8, U8), Oct, Bksp]

parse_button : Str -> Button
parse_button = |str| match str
	.to_utf8() {
	[ '[', 'o', 'c', 't', ']'] => Oct
	[ '[', 'b', 'k', 's', 'p', ']'] => Bksp
	[ '[', n, ']'] => Number(n - '0')
	[ '[', '*', n, ']'] => Multiply(n - '0')
	[ '[', '/', n, ']'] => Divide(n - '0')
	[ '[', from, '-', '>', to, ']'] => Replace(from - '0', to - '0')
	_ => Unknown
}

to_octal : U64, U64, U64 -> U64
to_octal = |num, result, power| match num {
	0 => result
	_ => to_octal(num // 8, result + (num % 8) * power, power * 10)
}

parse_input : Str -> List(Button)
parse_input = |s| s
	.trim()
	.split_on(" ")
	.map(parse_button)

applicate : U64, Button -> U64
applicate = |num, button| match button {
	Oct => to_octal(num, 0, 1)
	Bksp => num.div_floor_by(10)
	Number(n) => U64.from_str(num.to_str().concat(U8.to_str(n))) ?? 0
	Multiply(n) => num * n.to_u64()
	Divide(n) => num.div_floor_by(n.to_u64())
	Replace(from, to) => U64.from_str(
		num.to_str().replace_each(U8.to_str(from), U8.to_str(to))) ?? 0
	_ => num
}

applicate_max : U64, Button -> U64
applicate_max = |num, button| {
	result = applicate(num, button)
	if result > 9999 num else result
}

search : List(Button), U64 -> U64
search = |buttons, max| {
	next: Set(U64), Set(U64), U64 -> U64
	next = |queue, visited, step| {
		if (step == 0 or queue.is_empty()) return visited.iter().sum()

		next_numbers = queue.to_list().join_map(
			|num| {
				buttons.map(|button| applicate_max(num, button))
			},
		)
		next_queue = Set.from_list(next_numbers).difference(visited)

		next(next_queue, visited.union(next_queue), step - 1)
	}
	next(Set.single(0), Set.single(0), max)
}

step1 : List(Button) -> U64
step1 = |data| {
	dbg data
	# result = 1.U64.to(999.U64).fold(0, search(data, 3))
	result = search(data, 3)
	dbg "Step1 result: ${Str.inspect(result)}"
	result
}

step2 : List(Button) -> U64
step2 = |data| {
	result = search(data, 1000)
	dbg "Step2 result: ${Str.inspect(result)}"
	result
}
