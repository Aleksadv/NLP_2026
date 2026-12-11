function trajectory(h, v)
    dt = 0.01
    heights = [h]
    for _ in 1:100
        a = -9.81 - 0.4*v
        h += dt*v
        v += dt*a
        push!(heights,h)
    end
    return heights
end
starts = [(12.,0.), (15.,2.), (18.,-1.), (20.,1.)]
paths = Vector{Vector{Float64}}(undef,length(starts))
Threads.@threads for i in eachindex(starts)
    paths[i] = trajectory(starts[i]...)
end
reference = [trajectory(h,v) for (h,v) in starts]
@assert paths == reference
println("threads=", Threads.nthreads(), " match=", paths == reference)
for (i,p) in enumerate(paths)
    println(i, ": ", round.(p[[1,51,101]], digits=3))
end
