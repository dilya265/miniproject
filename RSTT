module RSTTModule

using Statistics

export run_rstt, total_wirelength, TreeEdge

struct TreeEdge
    p1::Tuple{Int, Int}
    p2::Tuple{Int, Int}
end

function total_wirelength(edges::Vector{TreeEdge})
    len = 0.0
    for e in edges
        len += abs(e.p1[1] - e.p2[1]) + abs(e.p1[2] - e.p2[2])
    end
    return len
end

function build_horizontal_rstt(points::Vector{Tuple{Int, Int}})
    ys = [p[2] for p in points]
    ymid = Int(round(median(ys)))
    
    trunk_points = [p for p in points if p[2] == ymid]
    if isempty(trunk_points)
        ymid = points[argmin(abs.(ys .- ymid))][2]
        trunk_points = [p for p in points if p[2] == ymid]
    end
    
    xs_trunk = [p[1] for p in trunk_points]
    xmin, xmax = minimum(xs_trunk), maximum(xs_trunk)
    
    edges = TreeEdge[]
    push!(edges, TreeEdge((xmin, ymid), (xmax, ymid)))
    
    U = [p for p in points if p[2] > ymid]
    L = [p for p in points if p[2] < ymid]
    
    function process_group!(group)
        if isempty(group) return end
        
        sort!(group, by = p -> p[1], rev = true)
        
        x_center = div(xmin + xmax, 2)
        costs = [abs(p[1] - x_center) for p in group]
        P_ini = group[argmin(costs)]
        
        push!(edges, TreeEdge(P_ini, (P_ini[1], ymid)))
        
        stems = [(P_ini, (P_ini[1], ymid))]
        
        left_group = sort([p for p in group if p[1] < P_ini[1]], by = p -> p[1], rev = true)
        right_group = sort([p for p in group if p[1] > P_ini[1]], by = p -> p[1])
        
        ordered_points = vcat(left_group, right_group)
        
        for p in ordered_points
            proj_trunk = (p[1], ymid)
            min_dist = abs(p[2] - ymid)
            best_target = proj_trunk
            
            for (s_top, s_bottom) in stems
                stem_x = s_top[1]
                cand_dist = abs(p[1] - stem_x) + abs(p[2] - s_top[2])
                if cand_dist < min_dist + abs(p[1] - proj_trunk[1])
                    min_dist = cand_dist
                    best_target = (stem_x, p[2])
                end
            end
            
            if best_target == proj_trunk
                push!(edges, TreeEdge(p, (p[1], ymid)))
            else
                push!(edges, TreeEdge(p, best_target))
                push!(edges, TreeEdge(best_target, (best_target[1], ymid)))
            end
            
            push!(stems, (p, (p[1], ymid)))
        end
    end
    
    process_group!(U)
    process_group!(L)
    
    return edges
end

function run_rstt(points::Vector{Tuple{Int, Int}})
    edges_h = build_horizontal_rstt(points)
    
    rotated_points = [(p[2], p[1]) for p in points]
    edges_v_rot = build_horizontal_rstt(rotated_points)
    edges_v = [TreeEdge((e.p1[2], e.p1[1]), (e.p2[2], e.p2[1])) for e in edges_v_rot]
    
    if total_wirelength(edges_h) <= total_wirelength(edges_v)
        return edges_h
    else
        return edges_v
    end
end

end
