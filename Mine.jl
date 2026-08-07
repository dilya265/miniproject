module ImportanceHeuristicModule

using Statistics

export run_importance_heuristic, total_wirelength, TreeEdge

struct TreeEdge
    p1::Tuple{Float64, Float64}
    p2::Tuple{Float64, Float64}
end

function total_wirelength(edges::Vector{TreeEdge})
    len = 0.0
    for e in edges
        len += abs(e.p1[1] - e.p2[1]) + abs(e.p1[2] - e.p2[2])
    end
    return len
end

function importance_score(p::Tuple{Float64, Float64}, unconnected::Vector{Tuple{Float64, Float64}}, R::Float64)
    return count(other -> other != p && (abs(other[1] - p[1]) + abs(other[2] - p[2])) <= R, unconnected)
end

function build_tree_for_trunk(points::Vector{Tuple{Float64, Float64}}, ymid::Float64, R::Float64)
    xs_all = [p[1] for p in points]
    if isempty(xs_all)
        return TreeEdge[], 0.0
    end
    xmin, xmax = minimum(xs_all), maximum(xs_all)
    
    edges = TreeEdge[]
    push!(edges, TreeEdge((xmin, ymid), (xmax, ymid)))
    
    U = [p for p in points if p[2] > ymid]
    L = [p for p in points if p[2] < ymid]
    
    function process_group!(group)
        if isempty(group) return end
        
        unconnected = copy(group)
        stems = Tuple{Tuple{Float64, Float64}, Tuple{Float64, Float64}}[]
        
        while !isempty(unconnected)
            scores = Int[]
            costs = Float64[]
            
            for p in unconnected
                push!(scores, importance_score(p, unconnected, R))
                
                proj_trunk = (p[1], ymid)
                min_cost = abs(p[2] - ymid)
                
                for (s_top, s_bottom) in stems
                    stem_x = s_top[1]
                    cand_cost = abs(p[1] - stem_x) + abs(p[2] - s_top[2])
                    if cand_cost < min_cost + abs(p[1] - proj_trunk[1])
                        min_cost = cand_cost
                    end
                end
                push!(costs, min_cost)
            end
            
            best_idx = 1
            best_score = scores[1]
            best_cost = costs[1]
            
            for i in 2:length(unconnected)
                if scores[i] > best_score || (scores[i] == best_score && costs[i] < best_cost)
                    best_score = scores[i]
                    best_cost = costs[i]
                    best_idx = i
                end
            end
            
            p = popat!(unconnected, best_idx)
            
            proj_trunk = (p[1], ymid)
            min_dist = abs(p[2] - ymid)
            best_target = proj_trunk
            
 proj_trunk = (p[1], ymid)

best_target = proj_trunk
best_stem = nothing
best_cost = abs(p[2] - ymid)

for (s_top, s_bottom) in stems

    stem_x = s_top[1]

   

    connection = (stem_x, p[2])
   cand_cost = abs(p[1] - stem_x)

    if cand_cost < best_cost
        best_cost = cand_cost
        best_stem = (s_top, s_bottom)
    end

end

if best_stem === nothing

    push!(edges, TreeEdge(p, proj_trunk))
    push!(stems, (p, proj_trunk))

else

    stem_x = best_stem[1][1]

    connection = (stem_x, p[2])

   

    push!(edges, TreeEdge(p, connection))
    push!(stems, (p, proj_trunk))

   

end
        end
    end
    
    process_group!(U)
    process_group!(L)
    
    return edges, total_wirelength(edges)
end

function run_importance_heuristic(points::Vector{Tuple{Float64, Float64}}; R::Float64 = 10.0)
    ys = [p[2] for p in points]
    if isempty(ys)
        return TreeEdge[]
    end
    
    ymin_val = minimum(ys)
    ymax_val = maximum(ys)
    p25 = quantile(ys, 0.25)
    ymid = median(ys)
    p75 = quantile(ys, 0.75)
    
    Y_candidates = unique([ymin_val, p25, ymid, p75, ymax_val])
    
    best_edges = TreeEdge[]
    best_len = Inf
    best_ymid = ymid
    
    for y_cand in Y_candidates
        edges, length_val = build_tree_for_trunk(points, y_cand, R)
        if length_val < best_len
            best_len = length_val
            best_edges = edges
            best_ymid = y_cand
        end
    end
    
    improved = true
    while improved
        improved = false
        for delta in [-1.0, 1.0]
            new_ymid = best_ymid + delta
            edges_cand, length_cand = build_tree_for_trunk(points, new_ymid, R)
            if length_cand < best_len
                best_len = length_cand
                best_edges = edges_cand
                best_ymid = new_ymid
                improved = true
                break
            end
        end
    end
    
    return best_edges
end

end
