import "./input.txt" as input_data : Str

input_parsed = parse_input(input_data)
	
main! = |_| {
  echo!("Result part1: ${step1(input_parsed).to_str()}\n")
  echo!("Result part2: ${step2(input_parsed).to_str()}\n")
	Ok({})
}

expect parse_input("#...#\n.....\n.....\n.....\n#...#") |> step1 == 1.U64
expect parse_input(".#..#\n.....\n.....\n.#..#\n.....") |> step1 == 1.U64
expect parse_input(".....\n.....\n.##..\n.##..\n.....") |> step1 == 1.U64
expect parse_input("#.###\n.##.#\n##.##\n.#.#.\n.##.#") |> step1 == 1.U64
expect parse_input("#..#\n.##.\n.##.\n#..#") |> step1 == 2.U64
expect parse_input("#...#\n.....\n..#.#\n.....\n#.#.#") |> step1 == 2.U64
expect parse_input("#...#..\n.......\n..#...#\n.......\n#...#..\n.......\n..#...#") |> step1 == 2.U64
expect parse_input(".##..\n.##.#\n.....\n#.##.\n..##.") |> step1 == 2.U64
expect parse_input("#.#.#\n.....\n#.#.#\n.....\n#.#.#") |> step1 == 5.U64
expect parse_input("#####\n#####\n#####\n#####\n#####") |> step1 == 30.U64

expect parse_input("#...#\n.....\n.....\n.....\n#...#") |> step2 == 1.U64
expect parse_input(".#...\n....#\n.....\n#....\n...#.") |> step2 == 1.U64
expect parse_input("..#..\n.....\n#...#\n.....\n..#..") |> step2 == 1.U64
expect parse_input("....#..\n.......\n#......\n.......\n......#\n.......\n..#....") |> step2 == 1.U64
expect parse_input("#..#..#\n.......\n.......\n#..#..#\n.......\n.......\n#..#..#") |> step2 == 6.U64
expect parse_input("..#....\n....#..\n.#....#\n...#...\n#....#.\n..#....\n....#..") |> step2 == 6.U64
expect parse_input("#.###\n.##.#\n##.##\n.#.#.\n.##.#") |> step2 == 5.U64
expect parse_input("#######\n#######\n#######\n#######\n#######\n#######\n#######") |> step2 == 196.U64

expect step1(input_parsed) == 359.U64
expect step2(input_parsed) == 1945.U64

parse_input : Str -> List(List(U8))
parse_input = |s| s
	.trim()
	.split_on("\n")
	.map(Str.to_utf8)

get_row : List(List(U8)), U64 -> List(U8)
get_row = |ls, row| ls.get(row) ?? []

get_pos : List(List(U8)), U64, U64, U8 -> U8
get_pos = |ls, x, y, def| get_row(ls, y).get(x) ?? def

step1 : List(List(U8)) -> U64
step1 = |data| {
	rows = data.len()
	cols = get_row(data, 0).len()

	is_square : U64, U64 -> Bool
	is_square = |x, y| get_pos(data, x, y, '.') == '#'
	
	count_square : U64, U64 -> U64
	count_square = |x, y| if is_square(x, y) {
		var $count = 0.U64
		for l in 1..<cols-x {
			if is_square(x + l, y)
				and is_square(x, y + l)
				and is_square(x + l, y + l)
		  {
				$count = $count + 1
			}
		}
		$count
	} else 0
	
	var $result = 0.U64
	
	for row in 0..<rows {
		for col in 0..<cols {
			$result = $result + count_square(col, row)
		}
	}

  dbg "Step1 result: ${Str.inspect($result)}"
  $result
}

step2 : List(List(U8)) -> U64
step2 = |data| {
	rows = data.len()
	cols = get_row(data, 0).len()

	is_square : U64, U64 -> Bool
	is_square = |x, y| get_pos(data, x, y, '.') == '#'
	
	count_square : U64, U64 -> U64
	count_square = |x, y| if is_square(x, y) {
		var $count = 0.U64
		for v in 0..<(x+1).min(rows-y) {
			for h in 1..<(cols-x).min(rows-y-v) {
				if is_square(x + h, y + v)
					and is_square(x - v, y + h)
					and is_square(x + h - v, y + v + h)
			  {
					$count = $count + 1
				}
			}
		}
		$count
	} else 0
	
	var $result = 0.U64
	
	for row in 0..<rows {
		for col in 0..<cols {
			$result = $result + count_square(col, row)
		}
	}

  dbg "Step2 result: ${Str.inspect($result)}"
  $result
}
