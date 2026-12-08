import "./input.txt" as input_data : Str

input_parsed = parse_input(input_data)

main! = |_| {
	echo!("Result part1: ${step1(input_parsed).to_str()}\n")
	echo!("Result part2: ${step2(2026)(input_parsed).to_str()}\n")
	Ok({})
}

expect parse_input("7-8\n6-9,8\n1-4,6\n5-7,6,2\n9-2,4\n3-1\n8-3") |> step1 == 6.U64
expect parse_input("7-8\n6-9,8\n1-4,6\n5-7,6,2\n9-2,4\n3-1\n8-3") |> step2(7)() == "12,22"

# expect step1(input_parsed) == 1492.U64
expect step2(2026)(input_parsed) == ""

Edge : (U64, U64)

debug = |value| {
	dbg value
	value
}

d = |s| |value| {
	dbg "${s}: ${Str.inspect(value)}"
	value
}

debug_list = |value| {
	dbg value.len()
	value
}

parse_input : Str -> List(Edge)
parse_input = |s| s
	.trim()
	.split_on("\n")
	.keep_oks(|str| str.split_first("-"))
	.join_map(parse_edge)

parse_edge = |{before, after}| {
	before_num = U64.from_str(before) ?? 0
	after.split_on(",")
		.keep_oks(U64.from_str)
		.map(|after_num| (before_num, after_num))
}

inc = |value| match value {
	Err(Missing) => Ok(1)
	Ok(num) => Ok(num + 1)
}

append = |node| |value| match value {
	Err(Missing) => Ok([node])
	Ok(ls) => Ok(ls.append(node))
}

drop_outers : List(Edge) -> (List(Edge), List(U64))
drop_outers = |edges| {
	inner_nodes = edges.fold(Dict.empty(), |dict, edge| {
		dict.update(edge.0, inc).update(edge.1, inc)
	}).to_list()
		.keep_if(|(_, count)| count == 4)
		.map(|(node, _)| node)
	(edges.keep_if(|edge|
		inner_nodes.contains(edge.0) and inner_nodes.contains(edge.1)),
		inner_nodes
	)
}

search_center = |edges, max| {
	(new_edges, inner_nodes) = drop_outers(edges)
	if max == 0 or new_edges.is_empty() inner_nodes |> debug .first() ?? 0
	else search_center(new_edges, max - 1)
}

Coord : (U64, U64)
Nodes : Dict(U64, Coord)
Neighbors : Dict(U64, List(U64))

search_coords : Neighbors -> Nodes
search_coords = |neighbors| {
	filter_outers : Set(U64) -> (Set(U64) -> Try(U64, _))
	filter_outers = |visited_keys| |set| {
		neighbor = set.difference(visited_keys)
		# dbg neighbor
		if neighbor.len() == 1 neighbor.to_list().first()# |> d("last")()
		# else neighbor.keep_if(|id| {
		# 	n = neighbors.get(id) ?? []
		# 	Set.from_list(n).difference(visited_keys).len() < 2
		# }).to_list() |> d("res")() .first()
		else neighbor.to_list().sort_by(|id| {
			n = neighbors.get(id) ?? []
			Set.from_list(n).difference(visited_keys).len()
		}).first()
	}
	
	search_loop : Nodes, U64, Coord -> Nodes
	search_loop = |visited, base, step| {
		visited_keys = Set.from_list(visited.keys())
		# dbg visited_keys
		neighbor = neighbors.get(base)
			.map_ok(Set.from_list)
			.map_ok(filter_outers(visited_keys))
		match neighbor {
			Ok(Ok(id)) => {
				new_visited = visited.insert(id, step)
				search_loop(new_visited, id, (step.0 + 1, step.1))
			}
			_ => visited
		}

		# neighbor_nodes = queue
		# next_numbers = queue.to_list().join_map(
		# 	|num| {
		# 		buttons.map(|button| applicate_max(num, button))
		# 	},
		# )
		# next_queue = Set.from_list(next_numbers).difference(visited)

		# next(next_queue, visited.union(next_queue), step - 1)

		# search_loop(queue, visited, coord_count + 1)
	}

	match neighbors.to_list()
		.keep_if(|(_, ls)| ls.len() <= 2) |> debug
		# .map(|(node, _)| node)
		.first() {
		Ok(corner_node) => match corner_node.1 {
			[first, second, ..] => {
				dbg corner_node
				dbg first
				dict = Dict.single(corner_node.0, (0, 0))
					.insert(first, (1, 0))
					# .insert(second, (0, 1))
				search_loop(dict, first, (1, 0)) |> debug
			}
			_ => Dict.empty()
		}
	  _ => Dict.empty()
	}
}

step1 : List(Edge) -> U64
step1 = |data| {
	result = search_center(data, 50)
	dbg "Step1 result: ${Str.inspect(result)}"
	result
}

step2 : U64 -> (List(Edge) -> Str)
step2 = |node_id| |data| {
	neighbors = data.fold(Dict.empty(), |dict, edge| {
		dict.update(edge.0, append(edge.1)).update(edge.1, append(edge.0))
	})
	coords = search_coords(neighbors)
	coord = coords.get(node_id) ?? (0,0)
	result = "${coord.0.to_str()},${coord.1.to_str()}"
	dbg "Step2 result: ${result}"
	result
}
