import "./test.txt" as test_data : Str
import "./input.txt" as input_data : Str

input_parsed = parse_input(input_data)

main! = |_| {
	echo!("Result part1: ${step1(input_parsed).to_str()}\n")
	echo!("Result part2: ${step2(input_parsed).to_str()}\n")
	Ok({})
}

expect parse_input(test_data) |> step1 == "10185,13797"
expect step1(input_parsed) == "13156,13841"

# expect parse_input(test_data) |> step2 == "0,0"
expect step2(input_parsed) == "13156,13841"

Coord : (I64, I64)

Location : [
	At(I64, I64),
	From(Str, I64, I64),
	Between(Str, Str),
	Unknown
]

parse_input : Str -> Dict(Str, Location)
parse_input = |s| s
	.trim()
	.split_on("\n")
	.map(parse_location)
	|> Dict.from_list()

to_num = |str| I64.from_str(str) ?? 0.I64

parse_location : Str -> (Str, Location)
parse_location = |str| match str {
	"${name} is at ${x},${y}" => (name, At(to_num(x), to_num(y)))
	"${name} is ${x},${y} from ${from}" => (name, From(from, to_num(x), to_num(y)))
	"${name} is between ${from} and ${to}" => (name, Between(from, to))
	_ => ("Unknown", Unknown)
}

solve : Dict(Str, Location), Str -> Str
solve = |locations, goal| {
	solve_loop : Dict(Str, Coord), Str -> Try((Dict(Str, Coord), Coord), _)
	solve_loop = |values, name| {
		match values.get(name) {
			Ok(value) => Ok((values, value))
			_ => match locations.get(name) {
				Ok(At(x, y)) => Ok((values.insert(name, (x, y)), (x, y)))
				Ok(From(from, x, y)) => {
					(values2, c2) = solve_loop(values, from)?
						Ok((values2, add_coords(c2, (x, y))))
				}
				Ok(Between(from, to)) => {
					(values2, c2) = solve_loop(values, from)?
					(values3, c3) = solve_loop(values2, to)?
					Ok((values3, add_coords(c2, c3) |> half_coord()))
				}
				_ => {
					dbg "Crashed: ${name}"
					Err("Crashed: ${name}")
				}
			}
		}
	}
	match solve_loop(Dict.empty(), goal) {
		Ok((_, coord)) => {
			"${coord.0.to_str()},${coord.1.to_str()}"
		}
		err => Str.inspect(err)
	}
}

add_coords : Coord, Coord -> Coord
add_coords = |coord1, coord2| (coord1.0 + coord2.0, coord1.1 + coord2.1)

minus_coords : Coord, Coord -> Coord
minus_coords = |coord1, coord2| (coord1.0 - coord2.0, coord1.1 - coord2.1)

half_coord : Coord -> Coord
half_coord = |coord| (coord.0 // 2, coord.1 // 2)

step1 : Dict(Str, Location) -> Str
step1 = |data| {
	result = solve(data, "SHOVEL")
	result
}

step2 : Dict(Str, Location) -> Str
step2 = |data| {
	result = solve(data, "X")
	dbg "Step2 result: ${result}"
	result
}
